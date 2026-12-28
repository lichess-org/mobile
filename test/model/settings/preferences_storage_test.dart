import 'dart:convert';
import 'dart:ui';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/init.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_storage.dart';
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

BoardTheme _boardTheme(ProviderContainer container) =>
    container.read(boardPreferencesProvider).boardTheme;

Future<void> _setBoardTheme(ProviderContainer container, BoardTheme theme) =>
    container.read(boardPreferencesProvider.notifier).setBoardTheme(theme);

void main() {
  TestLichessBinding.ensureInitialized();

  group('with a single account', () {
    test('the preferences are kept when signing in and signing out', () async {
      final container = await lichessClientContainer(_client);
      final auth = container.read(authControllerProvider.notifier);
      const seek = GameSeek(days: 3, rated: false);

      await _setBoardTheme(container, BoardTheme.blue);
      await container.read(recentGameSeekProvider.notifier).addSeek(seek);

      await auth.switchAccount(fakeAuthUser);
      expect(_boardTheme(container), BoardTheme.blue);
      expect(container.read(recentGameSeekProvider).seeks, [seek]);

      await _setBoardTheme(container, BoardTheme.green);
      await auth.signOutOfAllAccounts();
      expect(container.read(authControllerProvider), isNull);
      expect(_boardTheme(container), BoardTheme.green);
    });

    test('they are stored under the same key as in the older app versions', () async {
      final container = await lichessClientContainer(_client, authUser: fakeAuthUser);
      for (final category in PrefCategory.values) {
        await testBinding.sharedPreferences.remove(category.storageKey);
      }

      await _setBoardTheme(container, BoardTheme.blue);

      expect(
        testBinding.sharedPreferences.keys.where((key) => key.startsWith('preferences.board')),
        [PrefCategory.board.storageKey],
      );
    });
  });

  group('with several accounts', () {
    test('a change only applies to the active account', () async {
      final container = await lichessClientContainer(_client, authUser: fakeAuthUser);
      final auth = container.read(authControllerProvider.notifier);
      await _setBoardTheme(container, BoardTheme.blue);

      await auth.switchAccount(_otherAuthUser);
      expect(_boardTheme(container), BoardTheme.blue);
      await _setBoardTheme(container, BoardTheme.brown);

      await auth.switchAccount(fakeAuthUser);
      expect(_boardTheme(container), BoardTheme.blue);
      await _setBoardTheme(container, BoardTheme.green);

      await auth.switchAccount(_otherAuthUser);
      expect(_boardTheme(container), BoardTheme.brown);
    });

    test('an account keeps its own preferences once it is the only one', () async {
      final container = await lichessClientContainer(_client, authUser: fakeAuthUser);
      final auth = container.read(authControllerProvider.notifier);
      await _setBoardTheme(container, BoardTheme.blue);
      await auth.switchAccount(_otherAuthUser);
      await _setBoardTheme(container, BoardTheme.green);

      await container.read(authStorageProvider).writeOthers(const IListConst([]));
      container.invalidate(boardPreferencesProvider);
      expect(_boardTheme(container), BoardTheme.green);
      await _setBoardTheme(container, BoardTheme.brown);

      // The signed out user has the shared ones, and the account gets its own back.
      await auth.signOutOfAllAccounts();
      expect(_boardTheme(container), BoardTheme.blue);
      await auth.switchAccount(_otherAuthUser);
      expect(_boardTheme(container), BoardTheme.brown);
    });
  });

  test('the device preferences are read from the general ones before the first launch', () async {
    // As when a push notification is handled in the background after an update.
    final container = await lichessClientContainer(_client, authUser: fakeAuthUser);
    await testBinding.setInitialSharedPreferencesValues({
      PrefCategory.general.storageKey: jsonEncode(_sharedGeneralPrefs),
    });

    expect(container.read(devicePreferencesProvider).locale, const Locale('fr'));
  });

  test('the device preferences are migrated, and survive a change of the general ones', () async {
    final container = await lichessClientContainer(_client, authUser: fakeAuthUser);
    await testBinding.setInitialSharedPreferencesValues({
      'first_run': false,
      PrefCategory.general.storageKey: jsonEncode(_sharedGeneralPrefs),
    });
    const expected = DevicePrefs(locale: Locale('fr'), socketRouting: .cdn);

    await initializePreferences();
    expect(container.read(devicePreferencesProvider), expected);
    expect(container.read(generalPreferencesProvider).soundTheme, SoundTheme.piano);

    await container.read(generalPreferencesProvider.notifier).setSoundTheme(SoundTheme.nes);
    // As on the next launch.
    await initializePreferences();
    container.invalidate(devicePreferencesProvider);

    expect(container.read(devicePreferencesProvider), expected);
  });
}
