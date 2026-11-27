import 'dart:async';

import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/common/preloaded_data.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:logging/logging.dart';

final _logger = Logger('SocketHost');

const _kCdnDomainsStorageKey = 'socket.cdnDomains';

/// The host the websockets connect to, following the [SocketRouting] preference.
///
/// With [SocketRouting.cdn], it stays on the direct host until a CDN domain is known.
final socketHostProvider = Provider<String>((Ref ref) {
  final routing = ref.watch(generalPreferencesProvider.select((prefs) => prefs.socketRouting));
  switch (routing) {
    case .direct:
      return kLichessWSHost;
    case .cdn:
      final domains = ref.watch(cdnSocketDomainsProvider);
      if (domains.isEmpty) return kLichessWSHost;
      // Picked from the SRI, which is stable for the installation: installations are spread over
      // the domains like the website spreads its visitors, and a refresh of the list that brings
      // the same domains does not move the socket to another one.
      final sri = ref.read(preloadedDataProvider).requireValue.sri;
      final hash = sri.codeUnits.fold(0, (h, c) => (h * 31 + c) & 0x7fffffff);
      return domains[hash % domains.length];
  }
}, name: 'SocketHostProvider');

/// The websocket domains served through the CDN, as given by the server.
///
/// They are not known to the app at build time: an admin setting on the server decides them. The
/// last list received is stored, so that the socket can connect through the CDN right away on the
/// next start, and refreshed in the background each time the provider is built.
///
/// The request goes to the main lichess host, which is already behind the CDN, so it works on a
/// network that blocks the direct websocket route.
final cdnSocketDomainsProvider = NotifierProvider<CdnSocketDomainsNotifier, IList<String>>(
  CdnSocketDomainsNotifier.new,
  name: 'CdnSocketDomainsProvider',
);

class CdnSocketDomainsNotifier() extends Notifier<IList<String>> {
  @override
  IList<String> build() {
    unawaited(_refresh());
    final stored = LichessBinding.instance.sharedPreferences.getStringList(_kCdnDomainsStorageKey);
    return stored?.lock ?? const IList.empty();
  }

  Future<void> _refresh() async {
    try {
      final domains = await ref.withClient(
        (client) => client.readJson(
          Uri(path: '/api/mobile/socket-domains'),
          mapper: (json) => pick(json, 'cdn').asListOrEmpty((p) => p.asStringOrThrow()).lock,
        ),
      );
      if (!ref.mounted) return;
      state = domains;
      await LichessBinding.instance.sharedPreferences.setStringList(
        _kCdnDomainsStorageKey,
        domains.unlock,
      );
    } catch (e) {
      _logger.warning('Could not fetch the CDN socket domains: $e');
    }
  }
}
