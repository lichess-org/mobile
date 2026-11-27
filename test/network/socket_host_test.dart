import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/network/socket_host.dart';

import '../test_container.dart';

const _cdnDomains = ['cdn1.example.org', 'cdn2.example.org'];

MockClient _mockClient({List<String> cdn = _cdnDomains}) => MockClient((request) async {
  if (request.url.path == '/api/mobile/socket-domains') {
    final list = cdn.map((d) => '"$d"').join(',');
    return http.Response('{"direct":["socket.example.org"],"cdn":[$list]}', 200);
  }
  return http.Response('', 404);
});

void main() {
  test('uses the direct host by default, without asking the server for the CDN domains', () async {
    var requests = 0;
    final container = await lichessClientContainer(
      MockClient((request) async {
        requests++;
        return http.Response('', 404);
      }),
    );

    expect(container.read(socketHostProvider), kLichessWSHost);
    await pumpEventQueue();
    expect(requests, 0);
  });

  test('moves to a CDN domain once the server gave them, and remembers them', () async {
    final container = await lichessClientContainer(_mockClient());
    await container.read(generalPreferencesProvider.notifier).setSocketRouting(.cdn);
    final hosts = <String>[];
    container.listen(socketHostProvider, (_, host) => hosts.add(host), fireImmediately: true);

    await pumpEventQueue();

    expect(hosts.first, kLichessWSHost);
    expect(_cdnDomains, contains(hosts.last));

    // The next start connects through the CDN right away, before the list is refreshed.
    final next = await lichessClientContainer(
      MockClient((request) async => http.Response('', 500)),
    );
    expect(next.read(socketHostProvider), hosts.last);
  });

  test('stays on the direct host when the server has no CDN domain', () async {
    final container = await lichessClientContainer(_mockClient(cdn: []));
    await container.read(generalPreferencesProvider.notifier).setSocketRouting(.cdn);
    container.listen(socketHostProvider, (_, _) {});

    await pumpEventQueue();

    expect(container.read(socketHostProvider), kLichessWSHost);
  });

  test('switching back to direct routing goes back to the direct host', () async {
    final container = await lichessClientContainer(_mockClient());
    final prefs = container.read(generalPreferencesProvider.notifier);
    await prefs.setSocketRouting(.cdn);
    container.listen(socketHostProvider, (_, _) {});
    await pumpEventQueue();
    expect(_cdnDomains, contains(container.read(socketHostProvider)));

    await prefs.setSocketRouting(.direct);

    expect(container.read(socketHostProvider), kLichessWSHost);
  });
}
