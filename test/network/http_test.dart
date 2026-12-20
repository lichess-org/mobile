import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/auth/bearer.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/preloaded_data.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:logging/logging.dart';

import '../test_container.dart';
import 'fake_http_client_factory.dart';

void main() {
  setUp(() {
    FakeClient.reset();
  });

  group('shouldRetryOn429', () {
    http.Response response(int status, {String method = 'GET', String path = '/api/test'}) {
      return http.Response(
        '',
        status,
        request: http.Request(method, Uri.parse('https://lichess.org$path')),
      );
    }

    test('retries a generic 429', () {
      expect(shouldRetryOn429(response(429)), isTrue);
      expect(shouldRetryOn429(response(429, method: 'POST')), isTrue);
    });

    test('does not retry non-429 responses', () {
      expect(shouldRetryOn429(response(200)), isFalse);
      expect(shouldRetryOn429(response(503)), isFalse);
    });

    test('does not retry a puzzle solve submission (POST /api/puzzle/batch)', () {
      // solveBatch handles 429 with a back-off, so the retry only wastes a call
      expect(
        shouldRetryOn429(response(429, method: 'POST', path: '/api/puzzle/batch/mix')),
        isFalse,
      );
    });

    test('does not retry a puzzle batch download (GET /api/puzzle/batch)', () {
      // Batch downloads are issued once per angle, so retrying doubles a burst the server has just
      // refused.
      expect(
        shouldRetryOn429(response(429, method: 'GET', path: '/api/puzzle/batch/mix')),
        isFalse,
      );
      expect(
        shouldRetryOn429(response(429, method: 'GET', path: '/api/puzzle/batch/advancedPawn')),
        isFalse,
      );
    });

    test('does not retry an account close (POST /account/close)', () {
      // The password check is rate-limited, so a retry counts as another attempt.
      expect(shouldRetryOn429(response(429, method: 'POST', path: '/account/close')), isFalse);
    });

    test('does not retry an account deletion (POST /account/delete)', () {
      expect(shouldRetryOn429(response(429, method: 'POST', path: '/account/delete')), isFalse);
    });
  });

  group('isCachedResponse', () {
    final now = DateTime.utc(2026, 10, 23, 12);

    http.Response response(int status, {DateTime? date}) =>
        http.Response('', status, headers: {if (date != null) 'date': HttpDate.format(date)});

    test('a response dated now comes from the network', () {
      expect(isCachedResponse(response(200, date: now), now: now), isFalse);
    });

    test('a response with an old date comes from the cache', () {
      final date = now.subtract(const Duration(days: 3));
      expect(isCachedResponse(response(200, date: date), now: now), isTrue);
    });

    test('a few seconds of clock skew is not taken for a cached response', () {
      final date = now.subtract(const Duration(seconds: 30));
      expect(isCachedResponse(response(200, date: date), now: now), isFalse);
    });

    test('a response without a valid date comes from the network', () {
      expect(isCachedResponse(response(200), now: now), isFalse);
      expect(
        isCachedResponse(http.Response('', 200, headers: {'date': 'garbage'}), now: now),
        isFalse,
      );
    });

    test('only 200 responses can come from the cache', () {
      final date = now.subtract(const Duration(days: 3));
      expect(isCachedResponse(response(404, date: date), now: now), isFalse);
    });
  });

  group('LichessClient', () {
    test('sends requests to lichess host when only path is provided', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
      );
      final client = container.read(lichessClientProvider);
      final response = await client.get(Uri(path: '/test'));
      expect(response.statusCode, 200);
      final requests = FakeClient.verifyRequests();
      expect(
        requests.first,
        isA<http.BaseRequest>()
            .having((r) => r.url.path, 'path', '/test')
            .having((r) => r.url.host, 'host', 'lichess.dev')
            .having((r) => r.url.scheme, 'scheme', 'https'),
      );
    });

    test('uses full URL as-is when host is provided', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
      );
      final client = container.read(lichessClientProvider);
      final response = await client.get(Uri.https('explorer.lichess.org', '/test'));
      expect(response.statusCode, 200);
      final requests = FakeClient.verifyRequests();
      expect(
        requests.first,
        isA<http.BaseRequest>()
            .having((r) => r.url.path, 'path', '/test')
            .having((r) => r.url.host, 'host', 'explorer.lichess.org')
            .having((r) => r.url.scheme, 'scheme', 'https'),
      );
    });

    test('uses full URL as-is with query parameters when host is provided', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
      );
      final client = container.read(lichessClientProvider);
      final response = await client.get(Uri.https('explorer.lichess.org', '/test', {'foo': 'bar'}));
      expect(response.statusCode, 200);
      final requests = FakeClient.verifyRequests();
      expect(
        requests.first,
        isA<http.BaseRequest>()
            .having((r) => r.url.host, 'host', 'explorer.lichess.org')
            .having((r) => r.url.queryParameters['foo'], 'query param', 'bar'),
      );
    });

    test('sets user agent (no authUser)', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
      );
      final client = container.read(lichessClientProvider);
      await client.get(Uri(path: '/test'));
      final requests = FakeClient.verifyRequests();
      expect(
        requests.first,
        isA<http.BaseRequest>().having(
          (r) => r.headers['User-Agent'],
          'User-Agent',
          'Lichess Mobile/0.0.0 as:anon sri:test-sri',
        ),
      );
    });

    test('sets user agent (with authUser)', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
        authUser: const AuthUser(
          token: 'test-token',
          user: LightUser(id: UserId('test-user-id'), name: 'test-username'),
        ),
      );
      final client = container.read(lichessClientProvider);
      await client.get(Uri(path: '/test'));
      final requests = FakeClient.verifyRequests();
      expect(
        requests.first,
        isA<http.BaseRequest>().having(
          (r) => r.headers['User-Agent'],
          'User-Agent',
          'Lichess Mobile/0.0.0 as:test-user-id sri:test-sri',
        ),
      );
    });

    test('read methods throw ServerException on status code >= 400', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
      );
      final client = container.read(lichessClientProvider);
      for (final method in [
        client.read,
        client.readBytes,
        (Uri url) => client.readJson(url, mapper: (json) => json),
        (Uri url) => client.readJsonList(url, mapper: (json) => json),
        (Uri url) => client.readNdJsonList(url, mapper: (json) => json),
        (Uri url) => client.readNdJsonStream(url, mapper: (json) => json),
      ]) {
        expect(
          () => method(Uri(path: '/will/return/500')),
          throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 500)),
        );
        expect(
          () => method(Uri(path: '/will/return/503')),
          throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 503)),
        );
        expect(
          () => method(Uri(path: '/will/return/400')),
          throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 400)),
        );
        expect(
          () => method(Uri(path: '/will/return/404')),
          throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 404)),
        );
        expect(
          () => method(Uri(path: '/will/return/401')),
          throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 401)),
        );
        expect(
          () => method(Uri(path: '/will/return/403')),
          throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 403)),
        );
      }
    });

    test('readNdJsonStream handles split lines and multiple lines per chunk', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
      );
      final client = container.read(lichessClientProvider);

      final splitStream = await client.readNdJsonStream(
        Uri(path: '/will/return/split/ndjson'),
        mapper: (json) => json['id'] as String,
      );
      expect(await splitStream.toList(), ['a', 'b']);

      final coalescedStream = await client.readNdJsonStream(
        Uri(path: '/will/return/coalesced/ndjson'),
        mapper: (json) => json['id'] as String,
      );
      expect(await coalescedStream.toList(), ['a', 'b']);
    });

    test('other methods do not throw on status code >= 400', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
      );
      final client = container.read(lichessClientProvider);
      for (final method in [client.get, client.post, client.put, client.patch, client.delete]) {
        expect(() => method(Uri(path: '/will/return/500')), returnsNormally);
        expect(() => method(Uri(path: '/will/return/503')), returnsNormally);
        expect(() => method(Uri(path: '/will/return/400')), returnsNormally);
        expect(() => method(Uri(path: '/will/return/404')), returnsNormally);
        expect(() => method(Uri(path: '/will/return/401')), returnsNormally);
        expect(() => method(Uri(path: '/will/return/403')), returnsNormally);
      }
    });

    test('socket and tls errors do not throw ClientException', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
      );
      final client = container.read(lichessClientProvider);
      expect(
        () => client.get(Uri(path: '/will/throw/socket/exception')),
        throwsA(isA<SocketException>().having((e) => e.message, 'message', 'no internet')),
      );
      expect(
        () => client.get(Uri(path: '/will/throw/tls/exception')),
        throwsA(isA<TlsException>().having((e) => e.message, 'message', 'tls error')),
      );
    });

    test('failed JSON parsing will throw ClientException', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
      );
      final client = container.read(lichessClientProvider);
      expect(
        () => client.readJson(
          Uri(path: '/will/return/204'),
          mapper: (json) {
            return json;
          },
        ),
        throwsA(
          isA<http.ClientException>().having(
            (e) => e.message,
            'message',
            'Could not read JSON object as Map<String, dynamic>: expected an object.',
          ),
        ),
      );
    });

    test('adds a signed bearer token when a authUser is available the request', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
        authUser: const AuthUser(
          token: 'test-token',
          user: LightUser(id: UserId('test-user-id'), name: 'test-username'),
        ),
      );

      final authUser = container.read(authControllerProvider);
      expect(authUser, isNotNull);

      final client = container.read(lichessClientProvider);
      await client.get(Uri(path: '/test'));

      final requests = FakeClient.verifyRequests();
      expect(requests.length, 1);
      expect(
        requests.first,
        isA<http.BaseRequest>().having(
          (r) => r.headers['Authorization'],
          'Authorization',
          'Bearer ${signBearerToken('test-token')}',
        ),
      );
    });

    test(
      'when receiving a 401, will test authUser token and delete authUser if not valid anymore',
      () async {
        int nbTokenTestRequests = 0;
        final container = await makeContainer(
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
              return FakeHttpClientFactory(() => FakeClient());
            }),
            sessionlessClientProvider: sessionlessClientProvider.overrideWith((ref) {
              return SessionlessClient(
                MockClient((request) async {
                  if (request.url.path == '/api/token/test') {
                    nbTokenTestRequests++;
                    final token = request.body.split(',')[0];
                    final response = '{"$token": null}';
                    return http.Response(response, 200);
                  }
                  return http.Response('', 404);
                }),
                packageInfo: ref.read(preloadedDataProvider).requireValue.packageInfo,
                deviceInfo: ref.read(preloadedDataProvider).requireValue.deviceInfo,
                sri: ref.read(preloadedDataProvider).requireValue.sri,
              );
            }),
          },
          authUser: const AuthUser(
            token: 'test-token',
            user: LightUser(id: UserId('test-user-id'), name: 'test-username'),
          ),
        );

        fakeAsync((async) {
          final authUser = container.read(authControllerProvider);
          expect(authUser, isNotNull);

          final client = container.read(lichessClientProvider);
          try {
            client.get(Uri(path: '/will/return/401'));
          } on ServerException catch (_) {}

          async.flushMicrotasks();

          final requests = FakeClient.verifyRequests();
          expect(requests.length, 1);
          expect(
            requests.first,
            isA<http.BaseRequest>().having(
              (r) => r.headers['Authorization'],
              'Authorization',
              'Bearer ${signBearerToken('test-token')}',
            ),
          );

          expect(nbTokenTestRequests, 1);

          expect(container.read(authControllerProvider), isNull);
        });
      },
    );

    test('when receiving a 401, will test authUser token and keep authUser if still valid', () async {
      int nbTokenTestRequests = 0;
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
          sessionlessClientProvider: sessionlessClientProvider.overrideWith((ref) {
            return SessionlessClient(
              MockClient((request) async {
                if (request.url.path == '/api/token/test') {
                  nbTokenTestRequests++;
                  final token = request.body.split(',')[0];
                  final response =
                      '{"$token": {"userId": "test-user-id","scope": "web:mobile", "expires":1760704968038}}';
                  return http.Response(response, 200);
                }
                return http.Response('', 404);
              }),
              packageInfo: ref.read(preloadedDataProvider).requireValue.packageInfo,
              deviceInfo: ref.read(preloadedDataProvider).requireValue.deviceInfo,
              sri: ref.read(preloadedDataProvider).requireValue.sri,
            );
          }),
        },
        authUser: const AuthUser(
          token: 'test-token',
          user: LightUser(id: UserId('test-user-id'), name: 'test-username'),
        ),
      );

      fakeAsync((async) {
        final authUser = container.read(authControllerProvider);
        expect(authUser, isNotNull);

        final client = container.read(lichessClientProvider);
        try {
          client.get(Uri(path: '/will/return/401'));
        } on ServerException catch (_) {}

        async.flushMicrotasks();

        final requests = FakeClient.verifyRequests();
        expect(requests.length, 1);
        expect(
          requests.first,
          isA<http.BaseRequest>().having(
            (r) => r.headers['Authorization'],
            'Authorization',
            'Bearer ${signBearerToken('test-token')}',
          ),
        );

        expect(nbTokenTestRequests, 1);

        expect(container.read(authControllerProvider), equals(authUser));
      });
    });
  });

  group('SessionlessClient user agent', () {
    for (final (name, provider) in [
      ('sessionlessClientProvider', sessionlessClientProvider),
      ('imageClientProvider', imageClientProvider),
    ]) {
      Future<String?> sentUserAgent(Uri url) async {
        final container = await makeContainer(
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
              return FakeHttpClientFactory(() => FakeClient());
            }),
          },
          authUser: const AuthUser(
            token: 'test-token',
            user: LightUser(id: UserId('test-user-id'), name: 'test-username'),
          ),
        );
        await container.read(provider).get(url);
        return FakeClient.verifyRequests().single.headers['User-Agent'];
      }

      test('$name sends the full user agent to the main lichess server', () async {
        expect(
          await sentUserAgent(lichessUri('/test')),
          'Lichess Mobile/0.0.0 as:anon sri:test-sri',
        );
      });

      test('$name sends only the app version to another host', () async {
        expect(
          await sentUserAgent(Uri.https('www.youtube.com', '/oembed')),
          'Lichess Mobile/0.0.0',
        );
      });
    }
  });

  group('SessionlessClient logging', () {
    Future<List<LogRecord>> warningsWhenThrowing(Exception exception) async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => MockClient((_) => Future.error(exception)));
          }),
        },
      );
      final records = <LogRecord>[];
      final subscription = Logger.root.onRecord.listen(records.add);
      addTearDown(subscription.cancel);

      await expectLater(
        container
            .read(sessionlessClientProvider)
            .get(Uri.https('explorer.lichess.org', '/masters')),
        throwsA(same(exception)),
      );
      return records.where((record) => record.level >= Level.WARNING).toList();
    }

    test('does not log an aborted request as a failure', () async {
      expect(await warningsWhenThrowing(http.RequestAbortedException()), isEmpty);
    });

    test('logs a failed request as a warning', () async {
      expect(await warningsWhenThrowing(const SocketException('no network')), hasLength(1));
    });
  });

  group('kQuietRequestHeader', () {
    test('is stripped before the request is sent', () async {
      final container = await makeContainer(
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => FakeClient());
          }),
        },
      );
      final client = container.read(sessionlessClientProvider);
      await client.head(
        Uri.https('www.gstatic.com', '/generate_204'),
        headers: const {kQuietRequestHeader: '1'},
      );
      final requests = FakeClient.verifyRequests();
      expect(requests.first.headers.containsKey(kQuietRequestHeader), isFalse);
    });
  });

  group('downloadFile', () {
    Future<File> targetFile() async {
      final tempDir = await Directory.systemTemp.createTemp('download_test_');
      addTearDown(() => tempDir.delete(recursive: true));
      return File('${tempDir.path}/file.bin');
    }

    test('saves the file when the whole body arrives', () async {
      final file = await targetFile();
      final client = MockClient((request) async => http.Response('hello', 200));

      final result = await downloadFile(client, Uri.parse('https://example.org/file'), file);

      expect(result, isTrue);
      expect(await file.readAsString(), 'hello');
    });

    test('deletes the partial file when the body is truncated', () async {
      final file = await targetFile();
      final client = MockClient.streaming((request, bodyStream) async {
        return http.StreamedResponse(
          Stream<List<int>>.fromIterable([utf8.encode('hel')]),
          200,
          contentLength: 5,
        );
      });

      final result = await downloadFile(client, Uri.parse('https://example.org/file'), file);

      expect(result, isFalse);
      expect(await file.exists(), isFalse);
    });

    test('deletes the partial file when the stream fails', () async {
      final file = await targetFile();
      final client = MockClient.streaming((request, bodyStream) async {
        final controller = StreamController<List<int>>();
        controller.add(utf8.encode('hel'));
        controller.addError(const SocketException('connection reset'));
        unawaited(controller.close());
        return http.StreamedResponse(controller.stream, 200);
      });

      final result = await downloadFile(client, Uri.parse('https://example.org/file'), file);

      expect(result, isFalse);
      expect(await file.exists(), isFalse);
    });

    test('writes nothing when the server answers with an error', () async {
      final file = await targetFile();
      final client = MockClient((request) async => http.Response('nope', 404));

      final result = await downloadFile(client, Uri.parse('https://example.org/file'), file);

      expect(result, isFalse);
      expect(await file.exists(), isFalse);
    });

    test('returns false when the request throws', () async {
      final file = await targetFile();
      final client = MockClient((request) async => throw const SocketException('no route'));

      final result = await downloadFile(client, Uri.parse('https://example.org/file'), file);

      expect(result, isFalse);
      expect(await file.exists(), isFalse);
    });
  });
}

class FakeClient() extends http.BaseClient {
  static List<http.BaseRequest> _requests = [];

  static List<http.BaseRequest> verifyRequests() {
    final result = _requests;
    _requests = [];
    return result;
  }

  static void reset() {
    _requests = [];
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    _requests.add(request);

    return _responseBasedOnPath(request, request.finalize());
  }

  Future<http.StreamedResponse> _responseBasedOnPath(
    http.BaseRequest request,
    http.ByteStream bodyStream,
  ) async {
    switch (request.url.path) {
      case '/will/throw/socket/exception':
        throw const SocketException('no internet');
      case '/will/throw/tls/exception':
        throw const TlsException('tls error');
      case '/will/return/500':
        return http.StreamedResponse(_streamBody('500'), 500);
      case '/will/return/503':
        return http.StreamedResponse(_streamBody('503'), 503);
      case '/will/return/400':
        return http.StreamedResponse(_streamBody('400'), 400);
      case '/will/return/404':
        return http.StreamedResponse(_streamBody('404'), 404);
      case '/will/return/401':
        return http.StreamedResponse(_streamBody('401'), 401);
      case '/will/return/403':
        return http.StreamedResponse(_streamBody('403'), 403);
      case '/will/return/204':
        return http.StreamedResponse(_streamBody('204'), 204);
      case '/will/return/split/ndjson':
        final body = utf8.encode('{"id":"a"}\n{"id":"b"}\n');
        return http.StreamedResponse(
          Stream<List<int>>.fromIterable([
            body.sublist(0, 6),
            body.sublist(6, 12),
            body.sublist(12),
          ]),
          200,
        );
      case '/will/return/coalesced/ndjson':
        return http.StreamedResponse(_streamBody('{"id":"a"}\n{"id":"b"}\n'), 200);
      case '/will/return/301':
        return http.StreamedResponse(_streamBody('301'), 301);
      default:
        return http.StreamedResponse(_streamBody('''{"result": "ok"}'''), 200);
    }
  }
}

Stream<List<int>> _streamBody(String body) => Stream.value(utf8.encode(body));
