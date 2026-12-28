import 'dart:convert';

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_models.dart';
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';

final _logger = Logger('OpeningTrainerProgress');

const _kStorageKey = 'opening_trainer.progress.v1';
const _kFavoritesStorageKey = 'opening_trainer.favorites.v1';
const _kShowMoveTreeStorageKey = 'opening_trainer.show_move_tree.v1';

/// Spaced-repetition intervals in days for consecutive clean runs: 1d -> 3d -> 7d -> 14d.
const List<int> kOpeningReviewIntervalsDays = [1, 3, 7, 14];

/// Persisted progress for one `(opening line, side)` pair.
@immutable
class const OpeningLineProgress({
  required final int attempts,
  required final double bestAccuracy,
  required final int cleanStreak,
  required final int intervalIndex,
  required final DateTime lastPracticed,
  required final DateTime nextDue,
}) {
  bool isDue(DateTime now) => !now.isBefore(nextDue);

  /// Current spaced-repetition interval in days.
  int get intervalDays =>
      kOpeningReviewIntervalsDays[intervalIndex.clamp(0, kOpeningReviewIntervalsDays.length - 1)];

  /// Returns an updated copy after completing the opening line with [accuracy] and [mistakes].
  OpeningLineProgress recordAttempt({
    required double accuracy,
    required int mistakes,
    required DateTime now,
  }) {
    final isClean = mistakes == 0;
    final nextStreak = isClean ? cleanStreak + 1 : 0;
    final nextIntervalIndex = isClean
        ? (intervalIndex + 1).clamp(0, kOpeningReviewIntervalsDays.length - 1)
        : 0;
    final nextIntervalDays = kOpeningReviewIntervalsDays[nextIntervalIndex];
    return OpeningLineProgress(
      attempts: attempts + 1,
      bestAccuracy: accuracy > bestAccuracy ? accuracy : bestAccuracy,
      cleanStreak: nextStreak,
      intervalIndex: nextIntervalIndex,
      lastPracticed: now,
      nextDue: now.add(Duration(days: nextIntervalDays)),
    );
  }

  /// Creates the first progress record after completing an opening line for the first time.
  factory initial({required double accuracy, required int mistakes, required DateTime now}) {
    final isClean = mistakes == 0;
    const intervalIndex = 0;
    return OpeningLineProgress(
      attempts: 1,
      bestAccuracy: accuracy,
      cleanStreak: isClean ? 1 : 0,
      intervalIndex: intervalIndex,
      lastPracticed: now,
      nextDue: now.add(Duration(days: kOpeningReviewIntervalsDays[intervalIndex])),
    );
  }

  Map<String, dynamic> toJson() => {
    'attempts': attempts,
    'bestAccuracy': bestAccuracy,
    'cleanStreak': cleanStreak,
    'intervalIndex': intervalIndex,
    'lastPracticed': lastPracticed.toIso8601String(),
    'nextDue': nextDue.toIso8601String(),
  };

  factory fromJson(Map<String, dynamic> json) => OpeningLineProgress(
    attempts: (json['attempts'] as num?)?.toInt() ?? 1,
    bestAccuracy: (json['bestAccuracy'] as num?)?.toDouble() ?? 0.0,
    cleanStreak: (json['cleanStreak'] as num?)?.toInt() ?? 0,
    intervalIndex: (json['intervalIndex'] as num?)?.toInt() ?? 0,
    lastPracticed:
        DateTime.tryParse(json['lastPracticed'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
    nextDue:
        DateTime.tryParse(json['nextDue'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
  );
}

/// Builds the storage key for an opening line and trained [side].
String openingProgressKey(OpeningLine line, Side side) => '${line.id}|${side.name}';

/// Map of `openingProgressKey(line, side)` -> [OpeningLineProgress], persisted in SharedPreferences.
final openingTrainerProgressProvider =
    NotifierProvider<OpeningTrainerProgressNotifier, IMap<String, OpeningLineProgress>>(
      OpeningTrainerProgressNotifier.new,
      name: 'OpeningTrainerProgressProvider',
    );

class OpeningTrainerProgressNotifier() extends Notifier<IMap<String, OpeningLineProgress>> {
  @override
  IMap<String, OpeningLineProgress> build() {
    final raw = LichessBinding.instance.sharedPreferences.getString(_kStorageKey);
    if (raw == null || raw.isEmpty) return const IMapConst({});
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final entries = <String, OpeningLineProgress>{};
      for (final entry in decoded.entries) {
        if (entry.value is Map<String, dynamic>) {
          entries[entry.key] = OpeningLineProgress.fromJson(entry.value as Map<String, dynamic>);
        }
      }
      return entries.lock;
    } catch (e, st) {
      _logger.warning('Failed to decode opening trainer progress', e, st);
      return const IMapConst({});
    }
  }

  /// Returns saved progress for [line] on [side], or `null` if never practiced.
  OpeningLineProgress? forLine(OpeningLine line, Side side) =>
      state[openingProgressKey(line, side)];

  /// Returns whether any practiced side of [line] is currently due for review.
  bool isLineDue(OpeningLine line, DateTime now) {
    final white = state[openingProgressKey(line, Side.white)];
    final black = state[openingProgressKey(line, Side.black)];
    return (white != null && white.isDue(now)) || (black != null && black.isDue(now));
  }

  /// Best recorded accuracy across either side of [line], or `null` if never practiced.
  double? bestAccuracyForLine(OpeningLine line) {
    final white = state[openingProgressKey(line, Side.white)];
    final black = state[openingProgressKey(line, Side.black)];
    if (white == null && black == null) return null;
    if (white == null) return black!.bestAccuracy;
    if (black == null) return white.bestAccuracy;
    return white.bestAccuracy >= black.bestAccuracy ? white.bestAccuracy : black.bestAccuracy;
  }

  /// Records a completed attempt of [line] as [side] and persists the updated schedule.
  Future<void> recordAttempt({
    required OpeningLine line,
    required Side side,
    required double accuracy,
    required int mistakes,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    final key = openingProgressKey(line, side);
    final existing = state[key];
    final updated = existing == null
        ? OpeningLineProgress.initial(accuracy: accuracy, mistakes: mistakes, now: timestamp)
        : existing.recordAttempt(accuracy: accuracy, mistakes: mistakes, now: timestamp);

    final nextState = state.add(key, updated);
    state = nextState;
    await _persist(nextState);
  }

  /// Clears all saved opening trainer progress.
  Future<void> resetAll() async {
    state = const IMapConst({});
    await LichessBinding.instance.sharedPreferences.remove(_kStorageKey);
  }

  Future<void> _persist(IMap<String, OpeningLineProgress> map) async {
    final encoded = jsonEncode({for (final entry in map.entries) entry.key: entry.value.toJson()});
    await LichessBinding.instance.sharedPreferences.setString(_kStorageKey, encoded);
  }
}

/// Set of favorited [OpeningLine.id]s, persisted in SharedPreferences.
final openingTrainerFavoritesProvider =
    NotifierProvider<OpeningTrainerFavoritesNotifier, ISet<String>>(
      OpeningTrainerFavoritesNotifier.new,
      name: 'OpeningTrainerFavoritesProvider',
    );

class OpeningTrainerFavoritesNotifier() extends Notifier<ISet<String>> {
  @override
  ISet<String> build() {
    final raw = LichessBinding.instance.sharedPreferences.getString(_kFavoritesStorageKey);
    if (raw == null || raw.isEmpty) return const ISetConst({});
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.whereType<String>().toISet();
    } catch (e, st) {
      _logger.warning('Failed to decode opening trainer favorites', e, st);
      return const ISetConst({});
    }
  }

  bool isFavorite(OpeningLine line) => state.contains(line.id);

  /// Toggles favorite status for [line] and persists the updated set.
  Future<void> toggle(OpeningLine line) async {
    final next = state.contains(line.id) ? state.remove(line.id) : state.add(line.id);
    state = next;
    await LichessBinding.instance.sharedPreferences.setString(
      _kFavoritesStorageKey,
      jsonEncode(next.toList()),
    );
  }

  /// Clears all favorited openings.
  Future<void> clearAll() async {
    state = const ISetConst({});
    await LichessBinding.instance.sharedPreferences.remove(_kFavoritesStorageKey);
  }
}

/// Whether the move tree (`AnalysisTreeView`) is visible inside `OpeningTrainerPanel`.
///
/// Defaults to `true` and persists across sessions in SharedPreferences.
final openingTrainerShowMoveTreeProvider =
    NotifierProvider<OpeningTrainerShowMoveTreeNotifier, bool>(
      OpeningTrainerShowMoveTreeNotifier.new,
      name: 'OpeningTrainerShowMoveTreeProvider',
    );

class OpeningTrainerShowMoveTreeNotifier() extends Notifier<bool> {
  @override
  bool build() {
    return LichessBinding.instance.sharedPreferences.getBool(_kShowMoveTreeStorageKey) ?? true;
  }

  /// Toggles move tree visibility and persists the preference.
  Future<void> toggle() async {
    final next = !state;
    state = next;
    await LichessBinding.instance.sharedPreferences.setBool(_kShowMoveTreeStorageKey, next);
  }
}
