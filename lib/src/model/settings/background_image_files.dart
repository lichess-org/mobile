import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;

const _kFilePrefix = 'custom-board-background';

final _logger = Logger('BackgroundImageFiles');

/// The name of the file a newly picked background image is saved to.
///
/// It is unique, because the preferences of several accounts can each refer to an image.
String newBackgroundImageFileName(String extension) =>
    '$_kFilePrefix-${clock.now().microsecondsSinceEpoch}$extension';

/// Deletes the background images of [directory] that no stored preferences refer to, whether they
/// belong to an account, to the signed out user or are the ones older app versions shared.
Future<void> deleteUnusedBackgroundImages(Directory directory) async {
  final prefs = LichessBinding.instance.sharedPreferences;
  final storedPrefs = [
    for (final key in prefs.keys)
      if (key.startsWith(PrefCategory.general.storageKey)) ?prefs.getString(key),
  ];
  try {
    await for (final file in directory.list()) {
      final name = p.basename(file.path);
      if (file is! File || !name.startsWith(_kFilePrefix)) continue;
      if (storedPrefs.any((stored) => stored.contains(jsonEncode(name)))) continue;
      await file.delete();
    }
  } catch (e, st) {
    _logger.warning('Could not delete the unused background images:', e, st);
  }
}
