import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/common/preloaded_data.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:logging/logging.dart';

final _logger = Logger('SocketHost');

/// How long a connection waits for the socket domains before it falls back to the last ones known.
const _kFetchTimeout = Duration(seconds: 5);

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
/// that blocks the direct websocket route. It is anonymous: it goes through [defaultClientProvider],
/// which sends no Authorization header.
class SocketHostResolver(final Ref _ref) {
  SocketDomains? _domains;
  DateTime? _expiresAt;
  Future<SocketDomains?>? _pendingFetch;

  /// How many domains to move past the one the SRI picks, bumped by [reportFailure].
  int _failoverOffset = 0;

  /// The host of a new websocket connection, following the [SocketRouting] preference.
  ///
  /// Completes synchronously while the domains are fresh. When they could not be fetched, it falls
  /// back to the last domains known, and to [kLichessWSHost] when there are none.
  ///
  /// A host set with `--dart-define=LICHESS_WS_HOST` is always used as is, so that a development
  /// server can be reached through whatever address the device knows it by.
  FutureOr<String> resolve() {
    if (const bool.hasEnvironment('LICHESS_WS_HOST')) return kLichessWSHost;

    final expiresAt = _expiresAt;
    if (_domains != null && expiresAt != null && clock.now().isBefore(expiresAt)) {
      return _pickHost(_domains);
    }
    return (_pendingFetch ??= _fetch().whenComplete(() => _pendingFetch = null)).then(_pickHost);
  }

  /// Call when a connection to [host] failed, so that the next connections try the next domain of
  /// the list, as the website does.
  ///
  /// Only a failure of the host currently picked moves to the next domain: several sockets that
  /// fail on the same host at once move it only once.
  void reportFailure(String host) {
    final domains = _domains;
    if (domains == null) return;
    final list = _domainsFor(domains);
    if (list.length < 2 || _pickHost(domains) != host) return;
    _failoverOffset++;
    _logger.info('Socket host $host failed, switching to ${_pickHost(domains)}.');
  }

  Future<SocketDomains?> _fetch() async {
    try {
      final response = await _ref
          .read(defaultClientProvider)
          .get(lichessUri('/api/mobile/sockets'))
          .timeout(_kFetchTimeout);
      if (response.statusCode != 200) throw Exception('status ${response.statusCode}');
      final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      _domains = SocketDomains.fromJson(json);
      final maxAge = cacheMaxAge(response.headers);
      _expiresAt = maxAge != null ? clock.now().add(maxAge) : null;
    } catch (e) {
      _logger.warning('Could not fetch the socket domains: $e');
    }
    return _domains;
  }

  String _pickHost(SocketDomains? domains) {
    if (domains == null) return kLichessWSHost;
    final list = _domainsFor(domains);
    if (list.isEmpty) return kLichessWSHost;
    // Picked from the SRI, which is stable for the installation: installations are spread over the
    // domains like the website spreads its visitors, and a refresh that brings the same domains
    // does not move the socket to another one. Each failure reported moves it to the next domain.
    final sri = _ref.read(preloadedDataProvider).requireValue.sri;
    final hash = sri.codeUnits.fold(0, (h, c) => (h * 31 + c) & 0x7fffffff);
    return list[(hash + _failoverOffset) % list.length];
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
