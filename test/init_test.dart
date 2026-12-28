import 'dart:convert';

import 'package:dynamic_system_colors/test_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/init.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/utils/color_palette.dart';
import 'package:material_color_utilities/material_color_utilities.dart';

import 'binding.dart';

// ignore: deprecated_member_use
final _corePalette = CorePalette.of(0xFF6750A4);

BoardPrefs? _storedBoardPrefs() {
  final stored = testBinding.sharedPreferences.getString(PrefCategory.board.storageKey);
  return stored != null ? BoardPrefs.fromJson(jsonDecode(stored) as Map<String, dynamic>) : null;
}

void main() {
  TestLichessBinding.ensureInitialized();

  setUp(() {
    addTearDown(testBinding.reset);
    addTearDown(() async {
      DynamicColorTestingUtils.setMockDynamicColors();
      await loadSystemColors();
    });
  });

  group('initializePreferences', () {
    test('sets the system board theme on first run when system colors are available', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      DynamicColorTestingUtils.setMockDynamicColors(corePalette: _corePalette);
      await loadSystemColors();

      final isFirstRun = await initializePreferences();

      expect(isFirstRun, isTrue);
      expect(_storedBoardPrefs()?.boardTheme, BoardTheme.system);
    });

    test('keeps the default board theme on first run without system colors', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      DynamicColorTestingUtils.setMockDynamicColors();
      await loadSystemColors();

      final isFirstRun = await initializePreferences();

      expect(isFirstRun, isTrue);
      expect(_storedBoardPrefs(), isNull);
    });

    test('turns off board dimming for existing installs without board preferences', () async {
      await testBinding.setInitialSharedPreferencesValues({'first_run': false});

      final isFirstRun = await initializePreferences();

      expect(isFirstRun, isFalse);
      expect(_storedBoardPrefs()?.dimInDarkMode, isFalse);
    });

    test('turns off board dimming when updating from a version without it', () async {
      await testBinding.setInitialSharedPreferencesValues({
        'first_run': false,
        'installed_version': '0.30.3',
      });

      await initializePreferences();

      expect(_storedBoardPrefs()?.dimInDarkMode, isFalse);
    });

    test('keeps board dimming on the next launches of a new install', () async {
      await testBinding.setInitialSharedPreferencesValues({
        'first_run': false,
        'installed_version': '0.31.2',
      });

      await initializePreferences();

      expect(_storedBoardPrefs(), isNull);
    });

    test('leaves the stored board preferences of existing installs untouched', () async {
      final stored = jsonEncode(BoardPrefs.defaults.copyWith(boardTheme: BoardTheme.blue).toJson());
      await testBinding.setInitialSharedPreferencesValues({
        'first_run': false,
        PrefCategory.board.storageKey: stored,
      });
      // System colors must not override a board theme chosen by the user.
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      DynamicColorTestingUtils.setMockDynamicColors(corePalette: _corePalette);
      await loadSystemColors();

      final isFirstRun = await initializePreferences();

      expect(isFirstRun, isFalse);
      expect(testBinding.sharedPreferences.getString(PrefCategory.board.storageKey), stored);
    });
  });
}
