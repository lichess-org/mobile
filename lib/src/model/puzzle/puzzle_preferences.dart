import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_angle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_difficulty.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

part 'puzzle_preferences.freezed.dart';
part 'puzzle_preferences.g.dart';

final puzzlePreferencesProvider = NotifierProvider<PuzzlePreferences, PuzzlePrefs>(
  PuzzlePreferences.new,
  name: 'PuzzlePreferencesProvider',
);

class PuzzlePreferences()
    extends Notifier<PuzzlePrefs>
    with SessionPreferencesStorage<PuzzlePrefs> {
  @override
  @protected
  final prefCategory = PrefCategory.puzzle;

  @override
  PuzzlePrefs defaults({LightUser? user}) => PuzzlePrefs.defaults(id: user?.id);

  @override
  PuzzlePrefs fromJson(Map<String, dynamic> json) => PuzzlePrefs.fromJson(json);

  @override
  PuzzlePrefs build() {
    final prefs = fetch();
    // Clamp the offline queue length loaded from storage: corrupted or
    // manually edited prefs could otherwise bypass the bounds enforced by
    // [setNbOfflinePuzzles] and trigger very large downloads.
    final clamped = prefs.nbOfflinePuzzles.clamp(kMinOfflinePuzzles, kMaxOfflinePuzzles);
    return clamped == prefs.nbOfflinePuzzles ? prefs : prefs.copyWith(nbOfflinePuzzles: clamped);
  }

  Future<void> setDifficulty(PuzzleDifficulty difficulty) {
    return save(state.copyWith(difficulty: difficulty));
  }

  Future<void> setAutoNext(bool autoNext) {
    return save(state.copyWith(autoNext: autoNext));
  }

  Future<void> setRated(bool rated) {
    return save(state.copyWith(rated: rated));
  }

  Future<void> setBlindMode(bool blindMode) {
    return save(state.copyWith(blindMode: blindMode));
  }

  Future<void> setNumberBlindMoves(int nbBlindMoves) {
    return save(state.copyWith(nbBlindMoves: nbBlindMoves.clamp(1, 10)));
  }

  Future<void> setNbOfflinePuzzles(int nbOfflinePuzzles) {
    return save(
      state.copyWith(
        nbOfflinePuzzles: nbOfflinePuzzles.clamp(kMinOfflinePuzzles, kMaxOfflinePuzzles),
      ),
    );
  }
}

/// Minimum number of puzzles kept in the offline queue.
const kMinOfflinePuzzles = 100;

/// Maximum number of puzzles kept in the offline queue.
const kMaxOfflinePuzzles = 300;

/// Available choices for the size of the offline puzzle queue.
const kOfflinePuzzlesChoices = [100, 150, 200, 250, 300];

/// Maximum number of puzzles a single batch request can return, whatever `nb` asks for
/// (`nb.atMost(50)` in lila's `Puzzle` controller).
const kServerPuzzleBatchCap = 50;

/// Offline-queue length of the angles the configurable size does not apply to.
///
/// Deliberately equal to [kServerPuzzleBatchCap]: a single request fills such a queue exactly, so
/// it never keeps a standing deficit.
const kFixedOfflineQueueLength = kServerPuzzleBatchCap;

/// Whether the configurable offline-queue size ([PuzzlePrefs.nbOfflinePuzzles]) applies to [angle].
/// Where it doesn't, the queue stays at [kFixedOfflineQueueLength].
bool isConfigurableOfflineQueueAngle(PuzzleAngle angle) =>
    angle == const PuzzleTheme(PuzzleThemeKey.mix);

/// The offline-queue length for [angle]: the configurable [nbOfflinePuzzles] where
/// [isConfigurableOfflineQueueAngle] allows it, otherwise the fixed [kFixedOfflineQueueLength].
int offlineQueueLengthForAngle(PuzzleAngle angle, int nbOfflinePuzzles) =>
    isConfigurableOfflineQueueAngle(angle) ? nbOfflinePuzzles : kFixedOfflineQueueLength;

@Freezed(fromJson: true, toJson: true)
sealed class PuzzlePrefs with _$PuzzlePrefs implements Serializable {
  const factory({
    required UserId? id,
    required PuzzleDifficulty difficulty,

    /// If `true`, will show next puzzle after successful completion. This has
    /// no effect on puzzle streaks, which always show next puzzle. Defaults to
    /// `false`.
    @Default(false) bool autoNext,

    /// If `true`, the puzzle will be rated for logged in users.
    /// Defaults to `true`.
    @Default(true) bool rated,

    /// If `true`, the puzzles will be showed blindMoves moves earlier (blind mode).
    /// Defaults to `false`
    @Default(false) bool blindMode,

    /// Number of moves (for each player) that is hidden in the blind mode.
    @Default(3) int nbBlindMoves,

    /// Number of puzzles to keep downloaded in the offline queue.
    /// Defaults to `100`.
    @Default(100) int nbOfflinePuzzles,
  }) = _PuzzlePrefs;

  factory defaults({UserId? id}) => PuzzlePrefs(
    id: id,
    difficulty: PuzzleDifficulty.normal,
    autoNext: false,
    rated: true,
    blindMode: false,
    nbBlindMoves: 3,
    nbOfflinePuzzles: 100,
  );

  factory fromJson(Map<String, dynamic> json) => _$PuzzlePrefsFromJson(json);
}
