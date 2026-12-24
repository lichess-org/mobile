import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/settings/background_image_files.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:path/path.dart' as p;

import '../../binding.dart';
import '../auth/fake_auth_storage.dart';

String _prefsWithImage(String path) => jsonEncode(
  GeneralPrefs.defaults
      .copyWith(
        backgroundImage: BackgroundImage(
          path: path,
          transform: Matrix4.identity(),
          isBlurred: false,
          seedColor: const Color(0xff435665),
          meanLuminance: 0.5,
          width: 10,
          height: 10,
          viewportWidth: 10,
          viewportHeight: 10,
        ),
      )
      .toJson(),
);

void main() {
  TestLichessBinding.ensureInitialized();

  test('only deletes the background images that no preferences refer to', () async {
    addTearDown(testBinding.reset);
    final directory = await Directory.systemTemp.createTemp('background_images');
    addTearDown(() => directory.delete(recursive: true));
    for (final name in [
      'custom-board-background.jpg',
      'custom-board-background-1.jpg',
      'custom-board-background-2.jpg',
      'custom-board-background-3.jpg',
      'other.jpg',
    ]) {
      await File(p.join(directory.path, name)).create();
    }
    final key = PrefCategory.general.storageKey;
    await testBinding.setInitialSharedPreferencesValues({
      key: _prefsWithImage('custom-board-background.jpg'),
      SessionPreferencesStorage.key(key, null): _prefsWithImage('custom-board-background-1.jpg'),
      SessionPreferencesStorage.key(key, fakeAuthUser): _prefsWithImage(
        'custom-board-background-2.jpg',
      ),
    });

    await deleteUnusedBackgroundImages(directory);

    expect(directory.listSync().map((file) => p.basename(file.path)), {
      'custom-board-background.jpg',
      'custom-board-background-1.jpg',
      'custom-board-background-2.jpg',
      'other.jpg',
    });
  });
}
