import 'dart:async';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/socket_host.dart';

import '../test_container.dart';

const _main = ['socket1.example.org', 'socket2.example.org'];
const _alt = ['cdn1.example.org', 'cdn2.example.org'];

String _json({List<String> main = _main, List<String> alt = _alt}) {
  String list(List<String> l) => l.map((d) => '"$d"').join(',');
  return '{"main":[${list(main)}],"alt":[${list(alt)}]}';
}

/// A client serving the socket domains, which counts the requests made for them.
class _SocketsServer() {
  int requests = 0;
  String body = _json();
  int status = 200;
  Map<String, String> headers = {'cache-control': 'public, max-age=60'};

  /// Whether the online check fails, as it does on a device with no network.
  bool offline = false;

  /// Holds the responses for the socket domains back until it completes.
  Completer<void>? hold;

  /// How many requests the online check made.
  int probes = 0;

  late final client = MockClient((request) async {
    if (internetCheckUris.contains(request.url)) {
      probes++;
      if (offline) throw const SocketException('No internet');
    }
    if (request.url.path != '/api/mobile/sockets') return http.Response('', 404);
    requests++;
    await hold?.future;
    return http.Response(body, status, headers: headers);
  });
}

Future<String> _resolve(SocketHostResolver resolver) async => await resolver.resolve();

void main() {
  test('picks one of the main domains with the direct routing', () async {
    final server = _SocketsServer();
    final container = await lichessClientContainer(server.client);

    final host = await _resolve(container.read(socketHostResolverProvider));

    expect(_main, contains(host));
    expect(server.requests, 1);
  });

  test('picks one of the alt domains with the CDN routing', () async {
    final server = _SocketsServer();
    final container = await lichessClientContainer(server.client);
    await container.read(generalPreferencesProvider.notifier).setSocketRouting(.cdn);

    expect(_alt, contains(await _resolve(container.read(socketHostResolverProvider))));
  });

  test('the CDN routing falls back to the main domains when there is no alt domain', () async {
    final server = _SocketsServer()..body = _json(alt: []);
    final container = await lichessClientContainer(server.client);
    await container.read(generalPreferencesProvider.notifier).setSocketRouting(.cdn);

    expect(_main, contains(await _resolve(container.read(socketHostResolverProvider))));
  });

  test('falls back to the default host when the server has no domain', () async {
    final server = _SocketsServer()..body = _json(main: [], alt: []);
    final container = await lichessClientContainer(server.client);

    expect(await _resolve(container.read(socketHostResolverProvider)), kLichessWSHost);
  });

  test('reuses the domains for as long as the Cache-Control header allows', () async {
    var now = DateTime(2026, 12, 1);
    await withClock(Clock(() => now), () async {
      final server = _SocketsServer();
      final container = await lichessClientContainer(server.client);
      final resolver = container.read(socketHostResolverProvider);

      final first = await _resolve(resolver);
      expect(server.requests, 1);

      now = now.add(const Duration(seconds: 59));
      // Fresh domains resolve synchronously, without a request.
      expect(resolver.resolve(), first);
      expect(server.requests, 1);

      now = now.add(const Duration(seconds: 1));
      server.body = _json(main: ['moved.example.org']);
      expect(await _resolve(resolver), 'moved.example.org');
      expect(server.requests, 2);
    });
  });

  test('waits no more than 2 seconds for stale domains to be refreshed', () async {
    var now = DateTime(2026, 12, 1);
    final server = _SocketsServer();
    final container = await lichessClientContainer(server.client);
    final resolver = container.read(socketHostResolverProvider);
    final first = await withClock(Clock(() => now), () => _resolve(resolver));

    now = now.add(const Duration(seconds: 60));
    server.body = _json(main: ['moved.example.org']);

    fakeAsync((async) {
      // Created in the fake zone, for its completion to run on the fake microtask queue.
      server.hold = Completer<void>();
      withClock(Clock(() => now), () {
        String? host;
        _resolve(resolver).then((h) => host = h);
        async.elapse(const Duration(milliseconds: 1999));
        expect(host, isNull);
        async.elapse(const Duration(milliseconds: 1));
        expect(host, first);

        // The request carries on, and the next connections get its domains.
        server.hold!.complete();
        async.flushMicrotasks();
        expect(resolver.resolve(), 'moved.example.org');
        expect(server.requests, 2);
      });
    });
  });

  test('waits no more than 2 seconds for the domains when none are known', () async {
    final server = _SocketsServer();
    final container = await lichessClientContainer(server.client);
    final resolver = container.read(socketHostResolverProvider);

    fakeAsync((async) {
      // Created in the fake zone, for its completion to run on the fake microtask queue.
      server.hold = Completer<void>();
      String? host;
      _resolve(resolver).then((h) => host = h);
      async.elapse(const Duration(milliseconds: 1999));
      expect(host, isNull);
      async.elapse(const Duration(milliseconds: 1));
      expect(host, kLichessWSHost);

      // The request carries on, and the next connections get its domains.
      server.hold!.complete();
      async.flushMicrotasks();
      expect(_main, contains(resolver.resolve()));
    });
  });

  test('asks the server for each connection when the response may not be cached', () async {
    final server = _SocketsServer()..headers = {};
    final container = await lichessClientContainer(server.client);
    final resolver = container.read(socketHostResolverProvider);

    await _resolve(resolver);
    await _resolve(resolver);

    expect(server.requests, 2);
  });

  test('connections opened at the same time share one request', () async {
    final server = _SocketsServer();
    final container = await lichessClientContainer(server.client);
    final resolver = container.read(socketHostResolverProvider);

    final hosts = await Future.wait([_resolve(resolver), _resolve(resolver), _resolve(resolver)]);

    expect(hosts.toSet(), hasLength(1));
    expect(server.requests, 1);
  });

  test('keeps the last domains known when the server cannot be reached', () async {
    final server = _SocketsServer()..headers = {};
    final container = await lichessClientContainer(server.client);
    final resolver = container.read(socketHostResolverProvider);

    final first = await _resolve(resolver);
    server.status = 500;

    expect(await _resolve(resolver), first);
    expect(server.requests, 2);
  });

  test('does not ask again for 30 seconds after a request failed', () async {
    var now = DateTime(2026, 12, 1);
    await withClock(Clock(() => now), () async {
      final server = _SocketsServer()..status = 500;
      final container = await lichessClientContainer(server.client);
      final resolver = container.read(socketHostResolverProvider);

      expect(await _resolve(resolver), kLichessWSHost);
      now = now.add(const Duration(seconds: 29));
      expect(await _resolve(resolver), kLichessWSHost);
      expect(server.requests, 1);

      now = now.add(const Duration(seconds: 1));
      server.status = 200;
      expect(_main, contains(await _resolve(resolver)));
      expect(server.requests, 2);
    });
  });

  test('falls back to the default host when the domains were never fetched', () async {
    final server = _SocketsServer()..status = 500;
    final container = await lichessClientContainer(server.client);

    expect(await _resolve(container.read(socketHostResolverProvider)), kLichessWSHost);
  });

  group('failover', () {
    test('a failure moves the next connections to the next domain, and around the list', () async {
      final server = _SocketsServer();
      final container = await lichessClientContainer(server.client);
      final resolver = container.read(socketHostResolverProvider);

      final first = await _resolve(resolver);
      await resolver.reportFailure(first);
      final second = await _resolve(resolver);
      expect(second, isNot(first));
      expect(_main, contains(second));

      await resolver.reportFailure(second);
      expect(await _resolve(resolver), first);
    });

    test('sockets failing on the same host at once move it only once', () async {
      final server = _SocketsServer()..body = _json(main: ['a.test', 'b.test', 'c.test']);
      final container = await lichessClientContainer(server.client);
      final resolver = container.read(socketHostResolverProvider);

      final first = await _resolve(resolver);
      await resolver.reportFailure(first);
      final second = await _resolve(resolver);
      // A socket still connected to the first host fails after the switch.
      await resolver.reportFailure(first);

      expect(await _resolve(resolver), second);
    });

    test('the switch is kept across restarts, for 30 minutes', () async {
      var now = DateTime(2026, 12, 1);
      await withClock(Clock(() => now), () async {
        final server = _SocketsServer();
        final container = await lichessClientContainer(server.client);
        final resolver = container.read(socketHostResolverProvider);
        final first = await _resolve(resolver);
        await resolver.reportFailure(first);
        final second = await _resolve(resolver);
        expect(second, isNot(first));

        // A new resolver, as after a restart, reads the switch from the shared preferences.
        final restarted = await lichessClientContainer(server.client);
        now = now.add(const Duration(minutes: 29));
        expect(await _resolve(restarted.read(socketHostResolverProvider)), second);

        now = now.add(const Duration(minutes: 1));
        expect(await _resolve(restarted.read(socketHostResolverProvider)), first);
      });
    });

    test('the switch is dropped once the server no longer lists its host', () async {
      final server = _SocketsServer()
        ..headers = {}
        ..body = _json(main: ['a.test', 'b.test', 'c.test']);
      final container = await lichessClientContainer(server.client);
      final resolver = container.read(socketHostResolverProvider);
      final first = await _resolve(resolver);
      await resolver.reportFailure(first);
      final second = await _resolve(resolver);

      server.body = _json(main: ['a.test', 'b.test', 'c.test'].where((d) => d != second).toList());

      expect(await _resolve(resolver), isNot(second));
    });

    test('a connection opened while a failure is being checked waits for the switch', () async {
      final server = _SocketsServer();
      final container = await lichessClientContainer(server.client);
      await container.read(connectivityChangesProvider.future);
      final resolver = container.read(socketHostResolverProvider);
      final first = await _resolve(resolver);

      // The socket reconnects at once, without waiting for its report to be checked.
      unawaited(resolver.reportFailure(first));
      final next = await _resolve(resolver);

      expect(next, isNot(first));
      expect(_main, contains(next));
    });

    test('a failure is ignored when the device turns out to be offline', () async {
      final server = _SocketsServer();
      final container = await lichessClientContainer(server.client);
      // The connectivity status still says online: the network has just gone away.
      await container.read(connectivityChangesProvider.future);
      final resolver = container.read(socketHostResolverProvider);
      final first = await _resolve(resolver);

      server.offline = true;
      await resolver.reportFailure(first);

      expect(await _resolve(resolver), first);
    });

    test('sockets failing together share one online check', () async {
      final server = _SocketsServer();
      final container = await lichessClientContainer(server.client);
      await container.read(connectivityChangesProvider.future);
      final resolver = container.read(socketHostResolverProvider);
      final first = await _resolve(resolver);
      server.probes = 0;

      await Future.wait([resolver.reportFailure(first), resolver.reportFailure(first)]);

      expect(server.probes, internetCheckUris.length);
      expect(await _resolve(resolver), isNot(first));
    });

    test('a failure while the device is offline changes nothing', () async {
      final server = _SocketsServer()..offline = true;
      final container = await lichessClientContainer(server.client);
      await container.read(connectivityChangesProvider.future);
      final resolver = container.read(socketHostResolverProvider);

      final first = await _resolve(resolver);
      await resolver.reportFailure(first);

      expect(await _resolve(resolver), first);
    });

    test('a failure with a single domain changes nothing', () async {
      final server = _SocketsServer()..body = _json(main: ['only.test']);
      final container = await lichessClientContainer(server.client);
      final resolver = container.read(socketHostResolverProvider);

      await resolver.reportFailure(await _resolve(resolver));

      expect(await _resolve(resolver), 'only.test');
    });
  });

  group('cacheMaxAge', () {
    test('reads max-age', () {
      expect(cacheMaxAge({'cache-control': 'public, max-age=60'}), const Duration(seconds: 60));
    });

    test('takes the time spent in a cache off', () {
      expect(
        cacheMaxAge({'cache-control': 'public, max-age=60', 'age': '45'}),
        const Duration(seconds: 15),
      );
      expect(cacheMaxAge({'cache-control': 'public, max-age=60', 'age': '60'}), isNull);
    });

    test('is null without max-age, or when the response may not be reused', () {
      expect(cacheMaxAge({}), isNull);
      expect(cacheMaxAge({'cache-control': 'public'}), isNull);
      expect(cacheMaxAge({'cache-control': 'no-cache, max-age=60'}), isNull);
      expect(cacheMaxAge({'cache-control': 'no-store'}), isNull);
    });
  });
}
