import 'dart:async' show unawaited;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/lobby/game_seek.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/service/create_game_service.dart';

import '../model/auth/fake_auth_storage.dart';
import '../network/fake_http_client_factory.dart';
import '../network/fake_websocket_channel.dart';
import '../test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const seek = GameSeek(clock: (Duration(minutes: 5), Duration.zero), rated: false);

  group('cancelSeek', () {
    test('is a no-op when there is no active lobby seek', () async {
      final deleteRequests = <http.Request>[];
      final mockClient = MockClient((request) async {
        if (request.method == 'DELETE') deleteRequests.add(request);
        return http.Response('', 200);
      });

      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
        },
      );

      await container.read(createGameServiceProvider).cancelSeek();

      expect(deleteRequests, isEmpty);
    });

    Future<(CreateGameService, SocketPool, List<http.Request>)> makeService({
      Duration connectionDelay = Duration.zero,
    }) async {
      final requests = <http.Request>[];
      final container = await makeContainer(
        authUser: fakeAuthUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(
              () => MockClient((request) async {
                if (request.url.path != '/api/board/seek') return http.Response('', 404);
                requests.add(request);
                return http.Response('', 200);
              }),
            );
          }),
          webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWithValue(
            DelayedFakeWebSocketChannelFactory(connectionDelay, createDefaultFakeWebSocketChannel),
          ),
        },
      );
      // The service is watched as long as the game screen is shown.
      final service = container.listen(createGameServiceProvider, (_, _) {}).read();
      return (service, container.read(socketPoolProvider), requests);
    }

    test('cancels the seek on the server once it has been sent', () async {
      final (service, _, requests) = await makeService();

      final response = service.newLobbyGame(seek);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(requests.map((request) => request.method), ['POST']);

      await service.cancelSeek();

      expect(await response, isA<GameSeekCancelled>());
      expect(requests.map((request) => request.method), ['POST', 'DELETE']);
    });

    test('does not send the seek if it is cancelled before the socket connects', () async {
      final (service, pool, requests) = await makeService(
        connectionDelay: const Duration(milliseconds: 100),
      );

      final response = service.newLobbyGame(seek);
      await service.cancelSeek();
      expect(pool.currentClient.nbConnectionSuccess, 0);

      await pool.currentClient.firstConnection;
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(await response, isA<GameSeekCancelled>());
      expect(requests, isEmpty);
    });

    test('does not wait for a socket that never connects', () async {
      final (service, _, requests) = await makeService(connectionDelay: const Duration(hours: 1));

      final response = service.newLobbyGame(seek);
      await service.cancelSeek();

      expect(await response.timeout(const Duration(milliseconds: 500)), isA<GameSeekCancelled>());
      expect(requests, isEmpty);
    });

    test('does not cancel the next seek', () async {
      final (service, _, requests) = await makeService(
        connectionDelay: const Duration(milliseconds: 100),
      );

      final firstResponse = service.newLobbyGame(seek);
      await service.cancelSeek();
      expect(await firstResponse, isA<GameSeekCancelled>());

      var isCompleted = false;
      unawaited(service.newLobbyGame(seek).whenComplete(() => isCompleted = true));
      await Future<void>.delayed(const Duration(milliseconds: 300));

      expect(isCompleted, isFalse);
      expect(requests.map((request) => request.method), ['POST']);
    });
  });
}
