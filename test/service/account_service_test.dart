import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/account_service.dart';
import 'package:lichess_mobile/src/service/notification_service.dart';

import '../binding.dart';
import '../mock_server_responses.dart';
import '../model/auth/fake_auth_storage.dart';
import '../model/notifications/fake_notification_display.dart';
import '../network/fake_http_client_factory.dart';
import '../test_container.dart';
import '../test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('refreshes the account bookmark count only after successful changes', () async {
    var nbBookmarks = 0;
    var nbAccountRequests = 0;
    var failBookmark = false;
    final mockClient = MockClient((request) {
      if (request.url.path == '/api/account') {
        nbAccountRequests++;
        return mockResponse(
          mockApiAccountResponse('testUser').replaceFirst(
            '"perfs": {',
            '"count": {"all": 20, "win": 10, "draw": 2, "loss": 8, '
                '"bookmark": $nbBookmarks}, "perfs": {',
          ),
          200,
        );
      }
      if (request.method == 'POST' && request.url.path == '/bookmark/abcdefgh') {
        if (failBookmark) return mockResponse('', 400);
        nbBookmarks = request.url.queryParameters['v'] == '1' ? 1 : 0;
        return mockResponse('', 200);
      }
      return mockResponse('', 404);
    });
    final container = await makeContainer(
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(() => mockClient),
        ),
      },
    );
    container.listen(accountProvider, (_, _) {});
    final service = container.read(accountServiceProvider);

    expect((await container.read(accountProvider.future))?.count?.bookmark, 0);

    await service.setGameBookmark(const GameId('abcdefgh'), bookmark: true);
    expect((await container.read(accountProvider.future))?.count?.bookmark, 1);

    await service.setGameBookmark(const GameId('abcdefgh'), bookmark: false);
    expect((await container.read(accountProvider.future))?.count?.bookmark, 0);
    expect(nbAccountRequests, 3);

    failBookmark = true;
    await expectLater(
      service.setGameBookmark(const GameId('abcdefgh'), bookmark: true),
      throwsA(isA<ServerException>()),
    );
    expect((await container.read(accountProvider.future))?.count?.bookmark, 0);
    expect(nbAccountRequests, 3);
  });

  test('notifies of a playban once per account, whatever the account switches', () async {
    const otherAuthUser = AuthUser(
      token: 'otherToken',
      user: LightUser(id: UserId('otheruser'), name: 'otherUser'),
    );
    var isBanned = true;
    final mockClient = MockClient((request) {
      if (request.url.path == '/api/token/test') {
        return mockResponse('{"${request.body}": {"userId": "user", "scopes": "web:mobile"}}', 200);
      }
      if (request.url.path == '/api/account') {
        final isOther = request.headers['Authorization']!.contains('otherToken');
        final response = mockApiAccountResponse(isOther ? 'otherUser' : 'testUser');
        return mockResponse(
          isOther || !isBanned
              ? response
              : response.replaceFirst(
                  '"perfs": {',
                  '"playban": {"date": 1760000000000, "mins": 10}, "perfs": {',
                ),
          200,
        );
      }
      return mockResponse('', 404);
    });
    final display = _CountingNotificationDisplay();
    final container = await makeContainer(
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(() => mockClient),
        ),
        notificationDisplayProvider: notificationDisplayProvider.overrideWithValue(display),
      },
    );
    container.read(accountServiceProvider).start();
    final auth = container.read(authControllerProvider.notifier);

    Future<void> loadAccount(String id) async {
      expect((await container.read(accountProvider.future))?.id, UserId(id));
      await pumpEventQueue();
    }

    await loadAccount('testuser');
    expect(display.nbShown, 1);
    expect(await display.getActiveNotifications(), hasLength(1));

    await auth.switchAccount(otherAuthUser);
    await loadAccount('otheruser');
    expect(await display.getActiveNotifications(), isEmpty);

    await auth.switchAccount(fakeAuthUser);
    await loadAccount('testuser');
    expect(display.nbShown, 1);

    // Once the ban is over, the next one is notified again.
    isBanned = false;
    container.invalidate(accountProvider);
    await loadAccount('testuser');
    isBanned = true;
    container.invalidate(accountProvider);
    await loadAccount('testuser');
    expect(display.nbShown, 2);
  });

  test('does not notify again of a playban notified by an older app version', () async {
    final date = DateTime.fromMillisecondsSinceEpoch(1760000000000);
    final mockClient = MockClient((request) {
      if (request.url.path != '/api/account') return mockResponse('', 404);
      return mockResponse(
        mockApiAccountResponse('testUser').replaceFirst(
          '"perfs": {',
          '"playban": {"date": ${date.millisecondsSinceEpoch}, "mins": 10}, "perfs": {',
        ),
        200,
      );
    });
    final display = _CountingNotificationDisplay();
    final container = await makeContainer(
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(() => mockClient),
        ),
        notificationDisplayProvider: notificationDisplayProvider.overrideWithValue(display),
      },
    );
    await testBinding.setInitialSharedPreferencesValues({
      'account.playban_notification_date': date.toIso8601String(),
    });
    container.read(accountServiceProvider).start();

    expect((await container.read(accountProvider.future))?.playban?.date, date);
    await pumpEventQueue();

    expect(display.nbShown, 0);
  });

  test('removes the playban notification of an account that was not loaded', () async {
    const otherKey = 'account.playban_notification_date.otheruser';
    final date = DateTime.fromMillisecondsSinceEpoch(1760000000000).toIso8601String();
    final mockClient = MockClient((request) {
      if (request.url.path != '/api/account') return mockResponse('', 404);
      return mockResponse(mockApiAccountResponse('testUser'), 200);
    });
    final display = _CountingNotificationDisplay();
    final container = await makeContainer(
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(() => mockClient),
        ),
        notificationDisplayProvider: notificationDisplayProvider.overrideWithValue(display),
      },
    );
    await testBinding.setInitialSharedPreferencesValues({otherKey: date});
    await display.show(id: date.hashCode);
    container.read(accountServiceProvider).start();

    await container.read(accountProvider.future);
    await pumpEventQueue();

    expect(await display.getActiveNotifications(), isEmpty);
    // Still stored, so that the other account is not notified again.
    expect(testBinding.sharedPreferences.getString(otherKey), date);
  });

  test('refreshes the account at the end of the playban after switching back to it', () async {
    const otherAuthUser = AuthUser(
      token: 'otherToken',
      user: LightUser(id: UserId('otheruser'), name: 'otherUser'),
    );
    final date = DateTime.now()
        .subtract(const Duration(minutes: 10))
        .add(const Duration(milliseconds: 1500));
    var nbBannedRequests = 0;
    final mockClient = MockClient((request) {
      if (request.url.path == '/api/token/test') {
        return mockResponse('{"${request.body}": {"userId": "user", "scopes": "web:mobile"}}', 200);
      }
      if (request.url.path == '/api/account') {
        if (request.headers['Authorization']!.contains('otherToken')) {
          return mockResponse(mockApiAccountResponse('otherUser'), 200);
        }
        nbBannedRequests++;
        return mockResponse(
          mockApiAccountResponse('testUser').replaceFirst(
            '"perfs": {',
            '"playban": {"date": ${date.millisecondsSinceEpoch}, "mins": 10}, "perfs": {',
          ),
          200,
        );
      }
      return mockResponse('', 404);
    });
    final container = await makeContainer(
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(() => mockClient),
        ),
      },
    );
    container.read(accountServiceProvider).start();
    final auth = container.read(authControllerProvider.notifier);

    await container.read(accountProvider.future);
    await auth.switchAccount(otherAuthUser);
    await container.read(accountProvider.future);
    await auth.switchAccount(fakeAuthUser);
    await container.read(accountProvider.future);
    expect(nbBannedRequests, 2);

    await Future<void>.delayed(const Duration(seconds: 2));
    // Once only, even though the server still reports the ban.
    expect(nbBannedRequests, 3);
  });
}

class _CountingNotificationDisplay() extends FakeNotificationDisplay {
  int nbShown = 0;

  @override
  Future<void> show({
    required int id,
    String? title,
    String? body,
    NotificationDetails? notificationDetails,
    String? payload,
  }) {
    nbShown++;
    return super.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
      payload: payload,
    );
  }
}
