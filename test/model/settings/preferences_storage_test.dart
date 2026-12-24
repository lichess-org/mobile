import 'dart:convert';
import 'dart:ui';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/lobby/game_seek.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/settings/device_preferences.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

import '../../binding.dart';
import '../../test_container.dart';
import '../auth/fake_auth_storage.dart';

const _otherAuthUser = AuthUser(
  token: 'otherToken',
  user: LightUser(id: UserId('otheruser'), name: 'otherUser'),
);

/// Accepts every token, so that the accounts can be switched.
final _client = MockClient((request) async {
  if (request.url.path == '/api/token/test') {
    return http.Response(
      jsonEncode({
        for (final token in request.body.split(','))
          token: {'userId': 'user', 'scopes': 'web:mobile'},
      }),
      200,
    );
  }
  return http.Response('', 404);
});

/// The general preferences as stored by the versions that shared them between all accounts.
const _sharedGeneralPrefs = {
  'themeMode': 'dark',
  'isSoundEnabled': false,
  'soundTheme': 'piano',
  'masterVolume': 0.5,
  'systemColors': false,
  'locale': {'languageCode': 'fr', 'countryCode': null, 'scriptCode': null},
  'socketRouting': 'cdn',
};

void main() {
  TestLichessBinding.ensureInitialized();

  test('each account has its own preferences', () async {
    final container = await lichessClientContainer(_client, authUser: fakeAuthUser);
    final auth = container.read(authControllerProvider.notifier);
    container.listen(boardPreferencesProvider, (_, _) {});

    await container.read(boardPreferencesProvider.notifier).setBoardTheme(BoardTheme.blue);
    await auth.switchAccount(_otherAuthUser);
    expect(container.read(boardPreferencesProvider).boardTheme, BoardPrefs.defaults.boardTheme);

    await container.read(boardPreferencesProvider.notifier).setBoardTheme(BoardTheme.green);
    await auth.switchAccount(fakeAuthUser);
    expect(container.read(boardPreferencesProvider).boardTheme, BoardTheme.blue);
  });

  test(
    'an account without stored preferences gets the shared ones, and never writes them',
    () async {
      final container = await lichessClientContainer(_client, authUser: fakeAuthUser);
      final shared = jsonEncode(_sharedGeneralPrefs);
      await testBinding.setInitialSharedPreferencesValues({
        PrefCategory.general.storageKey: shared,
      });

      expect(container.read(generalPreferencesProvider).soundTheme, SoundTheme.piano);
      await container.read(generalPreferencesProvider.notifier).setSoundTheme(SoundTheme.nes);
      expect(testBinding.sharedPreferences.getString(PrefCategory.general.storageKey), shared);

      await container.read(authControllerProvider.notifier).switchAccount(_otherAuthUser);
      expect(container.read(generalPreferencesProvider).soundTheme, SoundTheme.piano);
    },
  );

  test('the recent seeks shared by older versions are not given to an account', () async {
    final container = await lichessClientContainer(_client, authUser: fakeAuthUser);
    await testBinding.setInitialSharedPreferencesValues({
      PrefCategory.gameSeeks.storageKey: jsonEncode(
        RecentGameSeekPrefs(seeks: IList(const [GameSeek(days: 3, rated: true)])).toJson(),
      ),
    });

    expect(container.read(recentGameSeekProvider).seeks, isEmpty);
  });

  test('the device preferences are migrated, and kept when switching accounts', () async {
    final container = await lichessClientContainer(_client, authUser: fakeAuthUser);
    await testBinding.setInitialSharedPreferencesValues({
      PrefCategory.general.storageKey: jsonEncode(_sharedGeneralPrefs),
    });

    expect(
      container.read(devicePreferencesProvider),
      const DevicePrefs(locale: Locale('fr'), socketRouting: .cdn),
    );

    await container.read(devicePreferencesProvider.notifier).setLocale(const Locale('de'));
    await container.read(authControllerProvider.notifier).switchAccount(_otherAuthUser);
    container.invalidate(devicePreferencesProvider);

    expect(
      container.read(devicePreferencesProvider),
      const DevicePrefs(locale: Locale('de'), socketRouting: .cdn),
    );
  });

  group('signing in from the signed out state', () {
    test('keeps the preferences set while signed out', () async {
      final container = await lichessClientContainer(_client);
      await container.read(boardPreferencesProvider.notifier).setBoardTheme(BoardTheme.blue);
      await container
          .read(recentGameSeekProvider.notifier)
          .addSeek(const GameSeek(days: 3, rated: false));

      await container.read(authControllerProvider.notifier).switchAccount(fakeAuthUser);

      expect(container.read(boardPreferencesProvider).boardTheme, BoardTheme.blue);
      expect(container.read(recentGameSeekProvider).seeks, isEmpty);
    });

    test('does not replace the preferences of the account', () async {
      final container = await lichessClientContainer(_client);
      await testBinding.setInitialSharedPreferencesValues({
        SessionPreferencesStorage.key(PrefCategory.board.storageKey, fakeAuthUser): jsonEncode(
          BoardPrefs.defaults.copyWith(boardTheme: BoardTheme.green).toJson(),
        ),
      });
      await container.read(boardPreferencesProvider.notifier).setBoardTheme(BoardTheme.blue);

      await container.read(authControllerProvider.notifier).switchAccount(fakeAuthUser);

      expect(container.read(boardPreferencesProvider).boardTheme, BoardTheme.green);
    });
  });
}
