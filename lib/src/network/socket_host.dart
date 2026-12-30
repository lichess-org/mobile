import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/common/preloaded_data.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:logging/logging.dart';

final _logger = Logger('SocketHost');

/// How long a request for the socket domains may take.
const _kFetchTimeout = Duration(seconds: 5);

/// How long a connection waits for the socket domains, before it falls back to the stale ones, or
/// to [kLichessWSHost]. The request carries on after that, and the next connections get its
/// domains.
const _kFetchWait = Duration(seconds: 2);

/// How long the domains are not asked for again after a request for them failed, so that a socket
/// reconnecting during an outage doesn't ask for them on every attempt.
const _kFetchFailureBackoff = Duration(seconds: 30);

/// Where the host a failure moved the sockets to is stored, with the time of the failure.
const _kFailoverStorageKey = 'socket.failoverHost';

/// How long the sockets stay on the host a failure moved them to, as on the website: after that
/// they go back to the host the SRI picks, so that a short outage doesn't move its users for good.
const _kFailoverDuration = Duration(minutes: 30);

/// Resolves the host of each new websocket connection.
final socketHostResolverProvider = Provider<SocketHostResolver>(
  SocketHostResolver.new,
  name: 'SocketHostResolverProvider',
);

/// The websocket domains given by the server, for each [SocketRouting].
@immutable
class const SocketDomains({
  /// The domains of [SocketRouting.direct].
  required final IList<String> main,

  /// The domains of [SocketRouting.cdn], which go through the Content Delivery Network.
  required final IList<String> alt,
}) {
  factory fromJson(Map<String, dynamic> json) => SocketDomains(
    main: pick(json, 'main').asListOrEmpty((p) => p.asStringOrThrow()).lock,
    alt: pick(json, 'alt').asListOrEmpty((p) => p.asStringOrThrow()).lock,
  );
}

/// Resolves the host each new websocket connection goes to, from the domains served by
/// `/api/mobile/sockets`.
///
/// The server may change the domains at any moment, so they are resolved again for each
/// connection. The response is kept for as long as its `Cache-Control` header allows, so that the
/// connections opened in the meantime don't ask the server again.
///
/// The request goes to the main lichess host, which is behind the CDN, so it works on a network
/// that blocks the direct websocket route. It is anonymous: it goes through
/// [sessionlessClientProvider], which sends no Authorization header.
class SocketHostResolver(final Ref _ref) {
  SocketDomains? _domains;
  DateTime? _expiresAt;
  Future<SocketDomains?>? _pendingFetch;
  Future<bool>? _pendingOnlineCheck;
  Future<void>? _pendingSwitch;

  /// The host of a new websocket connection, following the [SocketRouting] preference.
  ///
  /// Completes synchronously while the domains are fresh. Otherwise it waits for them to be
  /// fetched, but no more than [_kFetchWait]. When they could not be fetched in time, it falls
  /// back to the last domains known, and to [kLichessWSHost] when there are none. After a failed
  /// request, it doesn't ask again for [_kFetchFailureBackoff].
  ///
  /// While a failure reported by [reportFailure] is being checked, it waits for the check, but no
  /// more than [_kFetchWait], so that a socket reconnecting at once after a failure doesn't go
  /// back to the host that just failed.
  ///
  /// A host set with `--dart-define=LICHESS_WS_HOST` is always used as is, so that a development
  /// server can be reached through whatever address the device knows it by.
  FutureOr<String> resolve() {
    if (const bool.hasEnvironment('LICHESS_WS_HOST')) return kLichessWSHost;

    final pendingSwitch = _pendingSwitch;
    if (pendingSwitch != null) {
      return pendingSwitch.timeout(_kFetchWait, onTimeout: () {}).then((_) => _resolveNow());
    }
    return _resolveNow();
  }

  FutureOr<String> _resolveNow() {
    final expiresAt = _expiresAt;
    if (expiresAt != null && clock.now().isBefore(expiresAt)) return _pickHost(_domains);
    final fetch = _pendingFetch ??= _fetch().whenComplete(() => _pendingFetch = null);
    return fetch.timeout(_kFetchWait, onTimeout: () => _domains).then(_pickHost);
  }

  /// Call when a connection to [host] failed, so that the next connections try the next domain of
  /// the list, as the website does.
  ///
  /// The domain switched to is stored, so that it is kept across restarts, for
  /// [_kFailoverDuration] after the failure.
  ///
  /// Only a failure of the host currently picked moves to the next domain: several sockets that
  /// fail on the same host at once move it only once.
  ///
  /// A failure while the device is offline says nothing about the host, and is ignored: otherwise
  /// each reconnect attempt would move the sockets to the next domain. The connectivity status lags
  /// behind a network that just went away, under a socket that fails at once, so the device is
  /// checked again before switching. The check probes other hosts than the socket domains, so a
  /// domain blocked on the user's network still fails over.
  ///
  /// Never throws: the sockets call it without awaiting it.
  Future<void> reportFailure(String host) {
    // Checked here too, so that a failure of another host doesn't hide the switch in progress.
    if (!_isCurrentHost(host)) return Future.value();
    final pendingSwitch = _switchFrom(host);
    _pendingSwitch = pendingSwitch;
    return pendingSwitch.whenComplete(() {
      if (identical(_pendingSwitch, pendingSwitch)) _pendingSwitch = null;
    });
  }

  Future<void> _switchFrom(String host) async {
    try {
      if (!_isCurrentHost(host)) return;
      if (!isDeviceOnlineIn(_ref.read(connectivityChangesProvider))) return;
      // Shared by the sockets that fail together, so that the device is probed once.
      final onlineCheck = _pendingOnlineCheck ??= isOnline(_ref.read(sessionlessClientProvider))
          .whenComplete(() => _pendingOnlineCheck = null);
      if (!await onlineCheck) return;
      // Another socket may have reported the same failure during the check.
      if (!_isCurrentHost(host)) return;
      final list = _domainsFor(_domains!);
      final next = list[(list.indexOf(host) + 1) % list.length];
      _logger.info('Socket host $host failed, switching to $next.');
      await LichessBinding.instance.sharedPreferences.setStringList(_kFailoverStorageKey, [
        next,
        clock.now().millisecondsSinceEpoch.toString(),
      ]);
    } catch (e, st) {
      _logger.warning('Could not switch from the failed socket host $host', e, st);
    }
  }

  /// Whether [host] is the one picked now, out of a list a failure can move away from.
  bool _isCurrentHost(String host) {
    final domains = _domains;
    return domains != null && _domainsFor(domains).length > 1 && _pickHost(domains) == host;
  }

  /// The host a failure moved the sockets to, unless it was more than [_kFailoverDuration] ago.
  String? _failoverHost() {
    final prefs = LichessBinding.instance.sharedPreferences;
    final stored = prefs.getStringList(_kFailoverStorageKey);
    if (stored == null) return null;
    String? clearAndReturnNull() {
      prefs.remove(_kFailoverStorageKey);
      return null;
    }

    if (stored.length != 2 || stored[0].trim().isEmpty) {
      return clearAndReturnNull();
    }
    final failedAt = int.tryParse(stored[1]);
    if (failedAt == null) {
      return clearAndReturnNull();
    }
    final elapsed = clock.now().difference(DateTime.fromMillisecondsSinceEpoch(failedAt));
    if (elapsed.isNegative || elapsed >= _kFailoverDuration) {
      return clearAndReturnNull();
    }
    return stored[0];
  }

  Future<SocketDomains?> _fetch() async {
    try {
      final response = await _ref
          .read(sessionlessClientProvider)
          .get(lichessUri('/api/mobile/sockets'))
          .timeout(_kFetchTimeout);
      if (response.statusCode != 200) throw Exception('status ${response.statusCode}');
      final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      _domains = SocketDomains.fromJson(json);
      final maxAge = cacheMaxAge(response.headers);
      _expiresAt = maxAge != null ? clock.now().add(maxAge) : null;
    } catch (e) {
      _logger.warning('Could not fetch the socket domains: $e');
      _expiresAt = clock.now().add(_kFetchFailureBackoff);
    }
    return _domains;
  }

  String _pickHost(SocketDomains? domains) {
    if (domains == null) return kLichessWSHost;
    final list = _domainsFor(domains);
    if (list.isEmpty) return kLichessWSHost;
    // The host a recent failure moved the sockets to, while the server still lists it.
    final failoverHost = _failoverHost();
    if (failoverHost != null && list.contains(failoverHost)) return failoverHost;
    // Otherwise picked from the SRI, which is stable for the installation: installations are
    // spread over the domains like the website spreads its visitors, and a refresh that brings the
    // same domains does not move the socket to another one.
    final sri = _ref.read(preloadedDataProvider).requireValue.sri;
    final hash = sri.codeUnits.fold(0, (h, c) => (h * 31 + c) & 0x7fffffff);
    return list[hash % list.length];
  }

  IList<String> _domainsFor(SocketDomains domains) =>
      switch (_ref.read(generalPreferencesProvider).socketRouting) {
        .direct => domains.main,
        .cdn => domains.alt.isNotEmpty ? domains.alt : domains.main,
      };
}

/// How long a response with these [headers] may be reused, following its `Cache-Control` and `Age`
/// headers, or null when it may not be reused at all.
@visibleForTesting
Duration? cacheMaxAge(Map<String, String> headers) {
  final directives = (headers['cache-control'] ?? '')
      .split(',')
      .map((d) => d.trim().toLowerCase())
      .toList();
  if (directives.contains('no-store') || directives.contains('no-cache')) return null;
  final maxAge = directives
      .where((d) => d.startsWith('max-age='))
      .map((d) => int.tryParse(d.substring('max-age='.length)))
      .firstOrNull;
  if (maxAge == null) return null;
  // A response served by the cache of the native http client says how long it has been there.
  final age = int.tryParse(headers['age'] ?? '') ?? 0;
  final remaining = maxAge - age;
  return remaining > 0 ? Duration(seconds: remaining) : null;
}
