import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';

import '../test_container.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('org.lichess/sound_effect');

  test(
    'a theme change while the sounds are loading leaves only the sounds of the last one',
    () async {
      // The paths by sound id, as the native player has them.
      final loaded = <String, String>{};
      final methods = <String>[];
      binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        methods.add(call.method);
        switch (call.method) {
          case 'load':
            final {'soundId': String soundId, 'path': String path} = call.arguments as Map;
            await Future<void>.delayed(const Duration(milliseconds: 1));
            loaded[soundId] = path;
          case 'release':
            loaded.clear();
        }
        return null;
      });
      addTearDown(() => binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

      final container = await makeContainer(
        overrides: {soundServiceProvider: soundServiceProvider.overrideWith(SoundService.new)},
      );
      final service = container.read(soundServiceProvider)..start();
      final piano = service.changeTheme(SoundTheme.piano);
      // Wait for the load of the first theme to be under way.
      while (loaded.isEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
      await service.changeTheme(SoundTheme.nes);
      await piano;

      expect(loaded.keys, unorderedEquals(Sound.values.map((sound) => sound.name)));
      expect(loaded['move'], contains('/nes/'));
      expect(loaded.values, everyElement(isNot(contains('/piano/'))));
      expect(
        methods.where((method) => method == 'init').length,
        methods.where((m) => m == 'release').length + 1,
      );
    },
    skip: Platform.isLinux ? 'Linux does not use the sound plugin' : false,
  );
}
