import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/time_increment.dart';
import 'package:lichess_mobile/src/model/game/offline_computer_game.dart';
import 'package:logging/logging.dart';
import 'package:path_provider/path_provider.dart';

part 'offline_computer_game_storage.freezed.dart';
part 'offline_computer_game_storage.g.dart';

final _logger = Logger('OfflineComputerGameStorage');

@Freezed(fromJson: true, toJson: true)
sealed class const SavedOfflineComputerGame._() with _$SavedOfflineComputerGame {
  factory({
    required OfflineComputerGame game,
    @Default(TimeIncrement.infinite()) TimeIncrement timeIncrement,
    Duration? whiteTimeLeft,
    Duration? blackTimeLeft,
  }) = _SavedOfflineComputerGame;

  factory fromJson(Map<String, dynamic> json) => _$SavedOfflineComputerGameFromJson(json);
}

/// A provider for [OfflineComputerGameStorage].
final offlineComputerGameStorageProvider = Provider<OfflineComputerGameStorage>((Ref ref) {
  return OfflineComputerGameStorage(ref);
}, name: 'OfflineComputerGameStorageProvider');

const kOfflineComputerGameFileName = 'offline_computer_games.json';
const kLegacyOfflineComputerGameFileName = 'offline_computer_game.json';
const int maxSavedGames = 10;

final offlineComputerRecentGamesProvider = FutureProvider<List<SavedOfflineComputerGame>>((ref) {
  return ref.watch(offlineComputerGameStorageProvider).fetchGames();
});

class const OfflineComputerGameStorage(final Ref ref) {
  Future<File> _getFile() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/$kOfflineComputerGameFileName');
  }

  /// Loads the offline computer games from storage.
  /// Returns an empty list if there are no saved games or if an error occurs.
  Future<List<SavedOfflineComputerGame>> fetchGames() async {
    try {
      final file = await _getFile();

      if (!await file.exists()) {
        return await _migrateLegacyFile();
      }

      final contents = await file.readAsString();
      final json = jsonDecode(contents);

      if (json is! List) {
        throw const FormatException('Cannot fetch games: expected a list');
      }

      return json.map((e) => SavedOfflineComputerGame.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e, st) {
      _logger.warning('Failed to fetch games:', e, st);
      return [];
    }
  }

  /// Persist the offline computer game to storage. Use [fetchGames] to retrieve it later.
  Future<void> save(SavedOfflineComputerGame savedGame) async {
    try {
      final file = await _getFile();
      _logger.info('Saving game to ${file.path}');

      final List<SavedOfflineComputerGame> games;

      if (await file.exists()) {
        final contents = await file.readAsString();
        final json = jsonDecode(contents);

        if (json is! List) {
          throw const FormatException('Cannot save games: expected a list');
        }

        games = json
            .map((e) => SavedOfflineComputerGame.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        games = [];
      }

      final existingIndex = games.indexWhere((game) => game.game.id == savedGame.game.id);

      if (existingIndex != -1) {
        games[existingIndex] = savedGame;
      } else {
        games.add(savedGame);
      }

      if (games.length > maxSavedGames) {
        games.removeRange(0, games.length - maxSavedGames);
      }

      await file.writeAsString(jsonEncode(games.map((e) => e.toJson()).toList()));
    } catch (e, st) {
      _logger.warning('Failed to save game:', e, st);
    }
  }

  /// Migrates the legacy single-game JSON file to the new list format.
  Future<List<SavedOfflineComputerGame>> _migrateLegacyFile() async {
    try {
      final dir = await getApplicationSupportDirectory();
      final legacyFile = File('${dir.path}/$kLegacyOfflineComputerGameFileName');

      if (!await legacyFile.exists()) {
        return [];
      }

      final contents = await legacyFile.readAsString();
      final json = jsonDecode(contents);

      if (json is! Map<String, dynamic>) {
        throw const FormatException('Cannot migrate game: expected an object');
      }

      final savedGame = SavedOfflineComputerGame.fromJson(json);
      final games = [savedGame];

      // Persist using the new format.
      final newFile = await _getFile();
      await newFile.writeAsString(jsonEncode(games.map((e) => e.toJson()).toList()));

      // Remove the legacy file after successful migration.
      try {
        await legacyFile.delete();
      } catch (e, st) {
        _logger.warning('Failed to delete legacy offline computer game file:', e, st);
      }

      _logger.info('Successfully migrated legacy offline computer game.');

      return games;
    } catch (e, st) {
      _logger.warning('Failed to migrate legacy offline computer game:', e, st);
      return [];
    }
  }
}
