import 'dart:async';
import 'dart:collection';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/db/secure_storage.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_storage.dart';
import 'package:lichess_mobile/src/model/auth/bearer.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/aggregator.dart';
import 'package:lichess_mobile/src/network/http.dart';

import '../../network/fake_http_client_factory.dart';
import '../../test_container.dart';
import '../../test_helpers.dart';
import 'fake_auth_storage.dart';

const _accountResponse =
    '{"id":"newuser","username":"newUser","createdAt":1290415680000,"seenAt":1290415680000,"perfs":{}}';

final _testUserProfile = User.fromServerJson({
  'id': 'testuser',
  'username': 'testUser',
  'createdAt': 1290415680000,
  'seenAt': 1290415680000,
  'perfs': <String, dynamic>{},
  'flair': 'nature.tree',
  'profile': {'realName': 'Test User'},
});

const _otherAuthUser = AuthUser(
  token: 'otherToken',
  user: LightUser(id: UserId('otheruser'), name: 'otherUser'),
);

const _anotherAuthUser = AuthUser(
  token: 'anotherToken',
  user: LightUser(id: UserId('anotheruser'), name: 'anotherUser'),
);

/// Makes a container signed in to [authUser], also signed in to the [others] accounts.
///
/// The tokens in [validTokens] are the ones `/api/token/test` reports as valid. The requests made
/// are added to [requests].
Future<ProviderContainer> _makeContainer({
  AuthUser? authUser = fakeAuthUser,
  IList<AuthUser> others = const IListConst([]),
  Set<String> validTokens = const {},
  List<http.Request>? requests,
  String Function(String token)? homeResponse,
  Future<void>? closeResponseSent,
}) async {
  final container = await makeContainer(
    authUser: authUser,
    overrides: {
      httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
        return FakeHttpClientFactory(
          () => MockClient((request) {
            requests?.add(request);
            switch (request.url.path) {
              case '/auth/mobile-code/bearer':
                return mockResponse('newToken', 200);
              case '/api/account':
                return mockResponse(_accountResponse, 200);
              case '/api/mobile/home' when homeResponse != null:
                final authorization = request.headers['Authorization']!;
                return mockResponse(homeResponse(authorization.substring('Bearer '.length)), 200);
              case '/api/token/test':
                final token = request.body;
                return mockResponse(
                  validTokens.contains(token) ? '{"$token":{"userId":"x"}}' : '{"$token":null}',
                  200,
                );
              case '/api/token':
                return mockResponse('', 204);
              case '/account/close' when closeResponseSent != null:
                return closeResponseSent.then((_) => http.Response('', 200));
              default:
                return Future.value(http.Response('', 200));
            }
          }),
        );
      }),
    },
  );

  const storage = AuthStorage();
  if (authUser != null) await storage.write(authUser);
  await storage.writeOthers(others);

  // The auth controller is auto disposed: keep it alive for the duration of the test.
  container.listen(authControllerProvider, (_, _) {});

  return container;
}

Future<void> _signInWithEmailCode(ProviderContainer container) {
  return container
      .read(authControllerProvider.notifier)
      .signInWithEmailCode(username: 'newUser', email: 'new@lichess.org', code: 'xxxxxx');
}

void main() {
  group('AuthController', () {
    test('signing in while signed in keeps the previous account', () async {
      final container = await _makeContainer(others: IList(const [_otherAuthUser]));

      await _signInWithEmailCode(container);

      expect(container.read(authControllerProvider)?.user.id, const UserId('newuser'));
      expect(await const AuthStorage().read(), container.read(authControllerProvider));
      expect(await const AuthStorage().readOthers(), IList(const [fakeAuthUser, _otherAuthUser]));
    });

    test('signing in again to an account replaces its session', () async {
      final container = await _makeContainer(
        authUser: null,
        others: IList(const [
          AuthUser(
            token: 'oldToken',
            user: LightUser(id: UserId('newuser'), name: 'newUser'),
          ),
        ]),
      );

      await _signInWithEmailCode(container);

      expect(container.read(authControllerProvider)?.token, 'newToken');
      expect(await const AuthStorage().readOthers(), isEmpty);
    });

    test('signing in again to an account revokes the token of its replaced session', () async {
      final requests = <http.Request>[];
      final container = await _makeContainer(
        authUser: null,
        others: IList(const [
          AuthUser(
            token: 'oldToken',
            user: LightUser(id: UserId('newuser'), name: 'newUser'),
          ),
        ]),
        requests: requests,
      );

      await _signInWithEmailCode(container);
      await pumpEventQueue();

      expect(
        requests.where(
          (r) =>
              r.method == 'DELETE' &&
              r.url.path == '/api/token' &&
              r.headers['Authorization'] == 'Bearer ${signBearerToken('oldToken')}',
        ),
        hasLength(1),
      );
    });

    test('switchAccount makes the other account active', () async {
      final container = await _makeContainer(
        others: IList(const [_otherAuthUser, _anotherAuthUser]),
        validTokens: {_anotherAuthUser.token},
      );

      await container.read(authControllerProvider.notifier).switchAccount(_anotherAuthUser);

      expect(container.read(authControllerProvider), _anotherAuthUser);
      expect(await const AuthStorage().read(), _anotherAuthUser);
      expect(await const AuthStorage().readOthers(), IList(const [fakeAuthUser, _otherAuthUser]));
    });

    test('rememberProfile stores the profile with the active session, not in the state', () async {
      final container = await _makeContainer();

      await container.read(authControllerProvider.notifier).rememberProfile(_testUserProfile);

      expect(container.read(authControllerProvider), fakeAuthUser);
      expect(
        await const AuthStorage().read(),
        const AuthUser(
          token: 'testToken',
          user: LightUser(id: UserId('testuser'), name: 'testUser', flair: 'nature.tree'),
          realName: 'Test User',
        ),
      );
    });

    test('rememberProfile ignores the profile of an account that is not active', () async {
      final container = await _makeContainer();

      await container
          .read(authControllerProvider.notifier)
          .rememberProfile(_testUserProfile.copyWith(id: const UserId('otheruser')));

      expect(await const AuthStorage().read(), fakeAuthUser);
    });

    test('a profile is not applied to a later session of the same account', () async {
      const newSession = AuthUser(
        token: 'newTestToken',
        user: LightUser(id: UserId('testuser'), name: 'testUser'),
      );
      final container = await _makeContainer(
        others: IList(const [_anotherAuthUser]),
        validTokens: {newSession.token, _anotherAuthUser.token},
      );
      final controller = container.read(authControllerProvider.notifier);

      await controller.rememberProfile(_testUserProfile);
      await controller.switchAccount(newSession);
      await controller.switchAccount(_anotherAuthUser);

      expect(await const AuthStorage().readOthers(), IList(const [newSession]));
    });

    test('switchAccount stores the loaded profile of the account it leaves', () async {
      final container = await _makeContainer(
        others: IList(const [_anotherAuthUser]),
        validTokens: {_anotherAuthUser.token},
      );
      final controller = container.read(authControllerProvider.notifier);

      await controller.rememberProfile(_testUserProfile);
      await controller.switchAccount(_anotherAuthUser);

      expect(
        await const AuthStorage().readOthers(),
        IList(const [
          AuthUser(
            token: 'testToken',
            user: LightUser(id: UserId('testuser'), name: 'testUser', flair: 'nature.tree'),
            realName: 'Test User',
          ),
        ]),
      );
    });

    test('closeAccount signs out of the closed account', () async {
      final container = await _makeContainer();

      await container
          .read(authControllerProvider.notifier)
          .closeAccount(username: 'testUser', password: 'secret', token: '', forever: false);

      expect(container.read(authControllerProvider), isNull);
      expect(await const AuthStorage().read(), isNull);
    });

    test('closeAccount keeps the account that replaced the closed one meanwhile', () async {
      final closeResponseSent = Completer<void>();
      final container = await _makeContainer(
        others: IList(const [_otherAuthUser]),
        validTokens: {_otherAuthUser.token},
        closeResponseSent: closeResponseSent.future,
      );
      final controller = container.read(authControllerProvider.notifier);

      final closing = controller.closeAccount(
        username: 'testUser',
        password: 'secret',
        token: '',
        forever: false,
      );
      // A request made with the revoked token gets a 401 response before the close one returns.
      await controller.checkToken(fakeAuthUser);
      closeResponseSent.complete();
      await closing;

      expect(container.read(authControllerProvider), _otherAuthUser);
      expect(await const AuthStorage().read(), _otherAuthUser);
    });

    test('closeAccount signs out if the session was cleared meanwhile', () async {
      final closeResponseSent = Completer<void>();
      final container = await _makeContainer(closeResponseSent: closeResponseSent.future);
      final controller = container.read(authControllerProvider.notifier);
      final events = <AuthEvent>[];
      final subscription = authEventsStream.listen(events.add);
      addTearDown(subscription.cancel);

      final closing = controller.closeAccount(
        username: 'testUser',
        password: 'secret',
        token: '',
        forever: false,
      );
      // A request made with the revoked token gets a 401 response before the close one returns,
      // and there is no other account to make active.
      await controller.checkToken(fakeAuthUser);
      closeResponseSent.complete();
      await closing;
      // The events are delivered asynchronously.
      await Future<void>.delayed(Duration.zero);

      expect(container.read(authControllerProvider), isNull);
      expect(events, [AuthEvent.signOut]);
    });

    test('switchAccount drops the aggregated responses of the previous account', () async {
      final container = await _makeContainer(
        others: IList(const [_anotherAuthUser]),
        validTokens: {_anotherAuthUser.token},
        homeResponse: (token) =>
            '{"account":{"token":"$token"},"inbox":{},"challenges":{},'
            '"ongoingGames":{}}',
      );
      // Enough of the home URIs read together to be aggregated, as the home screen does.
      Future<String> readAccountToken() async {
        final aggregator = container.read(aggregatorProvider);
        final [account, ..._] = await Future.wait([
          for (final path in [
            '/api/account',
            '/inbox/unread-count',
            '/api/challenge',
            '/api/account/playing',
          ])
            aggregator.readJson(Uri(path: path), atomicMapper: (json) => json),
        ]);
        return account['token'] as String;
      }

      expect(await readAccountToken(), signBearerToken(fakeAuthUser.token));

      await container.read(authControllerProvider.notifier).switchAccount(_anotherAuthUser);

      expect(await readAccountToken(), signBearerToken(_anotherAuthUser.token));
    });

    test('switchAccount to an expired session forgets the account', () async {
      final container = await _makeContainer(others: IList(const [_otherAuthUser]));

      await expectLater(
        container.read(authControllerProvider.notifier).switchAccount(_otherAuthUser),
        throwsA(isA<AccountSessionExpiredException>()),
      );

      expect(container.read(authControllerProvider), fakeAuthUser);
      expect(await const AuthStorage().readOthers(), isEmpty);
    });

    test('signOut makes the most recently used other account active', () async {
      final container = await _makeContainer(
        others: IList(const [_otherAuthUser, _anotherAuthUser]),
        validTokens: {_otherAuthUser.token},
      );

      await container.read(authControllerProvider.notifier).signOut();

      expect(container.read(authControllerProvider), _otherAuthUser);
      expect(await const AuthStorage().read(), _otherAuthUser);
      expect(await const AuthStorage().readOthers(), IList(const [_anotherAuthUser]));
    });

    test('signOut without other accounts signs the user out', () async {
      final container = await _makeContainer();

      await container.read(authControllerProvider.notifier).signOut();

      expect(container.read(authControllerProvider), isNull);
      expect(await const AuthStorage().read(), isNull);
    });

    test('signOut skips the other accounts whose session expired', () async {
      final container = await _makeContainer(
        others: IList(const [_otherAuthUser, _anotherAuthUser]),
        validTokens: {_anotherAuthUser.token},
      );

      await container.read(authControllerProvider.notifier).signOut();

      expect(container.read(authControllerProvider), _anotherAuthUser);
      expect(await const AuthStorage().read(), _anotherAuthUser);
      expect(await const AuthStorage().readOthers(), isEmpty);
    });

    test('an invalid active token makes the next other account active', () async {
      final container = await _makeContainer(
        others: IList(const [_otherAuthUser]),
        validTokens: {_otherAuthUser.token},
      );

      await container.read(authControllerProvider.notifier).checkToken(fakeAuthUser);

      expect(container.read(authControllerProvider), _otherAuthUser);
      expect(await const AuthStorage().read(), _otherAuthUser);
      expect(await const AuthStorage().readOthers(), isEmpty);
    });

    test('an invalid token of a session that is not active anymore is ignored', () async {
      final container = await _makeContainer(
        others: IList(const [_otherAuthUser, _anotherAuthUser]),
        validTokens: {_otherAuthUser.token, _anotherAuthUser.token},
      );
      final controller = container.read(authControllerProvider.notifier);

      // Two 401 responses of requests made with the same invalid token: only the first one replaces
      // the session, the second one must not replace the session that replaced it.
      await Future.wait([controller.checkToken(fakeAuthUser), controller.checkToken(fakeAuthUser)]);
      await controller.checkToken(fakeAuthUser);

      expect(container.read(authControllerProvider), _otherAuthUser);
      expect(await const AuthStorage().read(), _otherAuthUser);
      expect(await const AuthStorage().readOthers(), IList(const [_anotherAuthUser]));
    });

    test('unreadable other sessions are forgotten', () async {
      final container = await _makeContainer();
      await SecureStorage.instance.write(key: kAuthOtherSessionsStorageKey, value: 'not json');

      expect(await const AuthStorage().readOthers(), isEmpty);

      await _signInWithEmailCode(container);

      expect(container.read(authControllerProvider)?.user.id, const UserId('newuser'));
      expect(await const AuthStorage().readOthers(), IList(const [fakeAuthUser]));
    });

    test('a failing secure storage fails sign in with a SecureStorageException', () async {
      final container = await _makeContainer(authUser: null);
      FlutterSecureStorage.setMockInitialValues(_FailingStorage());

      await expectLater(_signInWithEmailCode(container), throwsA(isA<SecureStorageException>()));
      expect(container.read(authControllerProvider), isNull);
    });
  });
}

/// The data of a secure storage whose platform keystore fails, as on a device where a Play
/// Integrity spoofing module breaks key generation.
class _FailingStorage() extends MapBase<String, String> {
  static final _error = PlatformException(code: 'Exception encountered');

  @override
  String? operator [](Object? key) => throw _error;

  @override
  void operator []=(String key, String value) => throw _error;

  @override
  void clear() => throw _error;

  @override
  Iterable<String> get keys => throw _error;

  @override
  String? remove(Object? key) => throw _error;
}
