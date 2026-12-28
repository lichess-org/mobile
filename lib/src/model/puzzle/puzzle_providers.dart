import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_angle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_opening.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_preferences.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_repository.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_session.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/model/puzzle/storm.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/puzzle_service.dart';
import 'package:lichess_mobile/src/utils/riverpod.dart';

/// Reads the next unsolved puzzle of [angle] from the local queue, without ever syncing with the
/// server.
///
/// This is what the puzzle tab previews use: merely listing angles must not download anything, or
/// opening the tab fires one batch request per saved angle at once. Refilling the queue is
/// [nextPuzzleProvider]'s job, and only happens when the user actually opens a puzzle.
///
/// The one exception is the mix angle: it is the tab's main entry, and the only preview shown
/// before anything has ever been downloaded, so an empty queue there falls back to
/// [nextPuzzleProvider].
final nextPuzzlePreviewProvider = FutureProvider.autoDispose.family<Puzzle?, PuzzleAngle>((
  Ref ref,
  PuzzleAngle angle,
) async {
  final authUser = ref.watch(authControllerProvider);
  // Watched, so that saving a batch (which invalidates the storage provider) refreshes the preview:
  // the puzzle just solved must not stay on display.
  final storage = await ref.watch(puzzleBatchStorageProvider.future);
  // useful for the preview puzzle list in the puzzle tab (providers in a list can be invalidated
  // multiple times when the user scrolls the list)
  ref.cacheFor(const Duration(minutes: 1));

  final batch = await storage.fetch(userId: authUser?.user.id, angle: angle);
  final next = batch?.unsolved.firstOrNull;
  if (next != null) return next;

  return isConfigurableOfflineQueueAngle(angle)
      ? (await ref.watch(nextPuzzleProvider(angle).future))?.puzzle
      : null;
}, name: 'NextPuzzlePreviewProvider');

/// Fetches the next puzzle for the given [PuzzleAngle], syncing the offline queue with the server
/// if it is short.
///
/// Because reading it downloads puzzles, it belongs to the screens that play them. Use
/// [nextPuzzlePreviewProvider] to only display a puzzle.
final nextPuzzleProvider = FutureProvider.autoDispose.family<PuzzleContext?, PuzzleAngle>((
  Ref ref,
  PuzzleAngle angle,
) async {
  final authUser = ref.watch(authControllerProvider);
  // Read, don't watch: rebuilding this provider runs a queue sync, which saves
  // a batch built from a snapshot taken before its own request, without
  // merging. Watching the offline queue length would make a change of that
  // setting start such a sync at the very moment [PuzzleQueueFiller] starts
  // filling the queue up to the new length, and the two writers would overwrite
  // each other. The value is picked up again on the next rebuild anyway.
  final nbOfflinePuzzles = ref.read(puzzlePreferencesProvider).nbOfflinePuzzles;
  final puzzleService = await ref.read(puzzleServiceFactoryProvider)(
    queueLength: offlineQueueLengthForAngle(angle, nbOfflinePuzzles),
  );
  // useful for for preview puzzle list in puzzle tab (providers in a list can
  // be invalidated multiple times when the user scrolls the list)
  ref.cacheFor(const Duration(minutes: 1));

  return await puzzleService.nextPuzzle(userId: authUser?.user.id, angle: angle);
}, name: 'NextPuzzleProvider');

/// Fetches the list of puzzles to replay for the given number of [days] and [theme].
final puzzleReplayProvider = FutureProvider.autoDispose
    .family<PuzzleContext?, ({int days, String theme})>((
      Ref ref,
      ({int days, String theme}) params,
    ) async {
      final authUser = ref.watch(authControllerProvider);
      if (authUser == null) return null;
      final repo = ref.read(puzzleRepositoryProvider);
      const angle = PuzzleTheme(PuzzleThemeKey.mix);
      final session = ref.read(puzzleSessionProvider((userId: authUser.user.id, angle: angle)));
      final replayed = session.attempts.where((a) => a.win).map((a) => a.id).toSet();
      final remaining = (await repo.puzzleReplay(
        params.days,
        params.theme,
      )).removeWhere(replayed.contains);
      if (remaining.isEmpty) return null;
      final puzzle = await repo.fetch(remaining.first);
      return PuzzleContext(
        puzzle: puzzle,
        angle: angle,
        userId: authUser.user.id,
        replayRemaining: remaining.removeAt(0),
      );
    }, name: 'PuzzleReplayProvider');

/// Fetches a storm of puzzles.
final stormProvider = FutureProvider.autoDispose<PuzzleStormResponse>((Ref ref) {
  return ref.read(puzzleRepositoryProvider).storm();
}, name: 'StormProvider');

/// Fetches a puzzle from the local storage if available, otherwise fetches it from the server.
final puzzleProvider = FutureProvider.autoDispose.family<Puzzle, PuzzleId>((
  Ref ref,
  PuzzleId id,
) async {
  final puzzleStorage = await ref.watch(puzzleStorageProvider.future);
  final puzzle = await puzzleStorage.fetch(puzzleId: id);
  if (puzzle != null) return puzzle;
  return await ref.read(puzzleRepositoryProvider).fetch(id);
}, name: 'PuzzleProvider');

/// Fetches the daily puzzle.
final dailyPuzzleProvider = FutureProvider.autoDispose<Puzzle>((Ref ref) {
  return ref.withClientCacheFor(
    (client) => PuzzleRepository(client).daily(),
    const Duration(hours: 6),
  );
}, name: 'DailyPuzzleProvider');

/// Fetches the angles of all saved puzzle batches for the current user.
final savedBatchesProvider = FutureProvider.autoDispose<IList<PuzzleAngle>>((Ref ref) async {
  final authUser = ref.watch(authControllerProvider);
  final storage = await ref.watch(puzzleBatchStorageProvider.future);
  return await storage.fetchAllAngles(userId: authUser?.user.id);
}, name: 'SavedBatchesProvider');

/// Fetches saved puzzle theme batches for the current user.
final savedThemeBatchesProvider = FutureProvider.autoDispose<IMap<PuzzleThemeKey, int>>((
  Ref ref,
) async {
  final authUser = ref.watch(authControllerProvider);
  final storage = await ref.watch(puzzleBatchStorageProvider.future);
  return await storage.fetchSavedThemes(userId: authUser?.user.id);
}, name: 'SavedThemeBatchesProvider');

/// Fetches the keys of the saved puzzle opening batches for the current user.
final savedOpeningBatchesProvider = FutureProvider.autoDispose<ISet<String>>((Ref ref) async {
  final authUser = ref.watch(authControllerProvider);
  final storage = await ref.watch(puzzleBatchStorageProvider.future);
  return await storage.fetchSavedOpenings(userId: authUser?.user.id);
}, name: 'SavedOpeningBatchesProvider');

/// Fetches the number of unsolved puzzles saved for the given [PuzzleAngle].
final savedBatchNbUnsolvedProvider = FutureProvider.autoDispose.family<int, PuzzleAngle>((
  Ref ref,
  PuzzleAngle angle,
) async {
  final authUser = ref.watch(authControllerProvider);
  final storage = await ref.watch(puzzleBatchStorageProvider.future);
  // useful for the openings list and the puzzle tab, where providers can be disposed and recreated
  // many times as the user scrolls
  ref.cacheFor(const Duration(minutes: 1));

  return await storage.fetchNbUnsolved(userId: authUser?.user.id, angle: angle);
}, name: 'SavedBatchNbUnsolvedProvider');

/// Fetches the puzzle dashboard for the current user for the given number of [days].
final puzzleDashboardProvider = FutureProvider.autoDispose.family<PuzzleDashboard?, int>((
  Ref ref,
  int days,
) {
  final authUser = ref.watch(authControllerProvider);
  if (authUser == null) return null;
  return ref.watch(puzzleRepositoryProvider).puzzleDashboard(days);
}, name: 'PuzzleDashboardProvider');

/// Fetches recent puzzle activity for the current user.
final puzzleRecentActivityProvider = FutureProvider.autoDispose<IList<PuzzleHistoryEntry>?>((
  Ref ref,
) {
  final authUser = ref.watch(authControllerProvider);
  if (authUser == null) return null;
  return ref.watch(puzzleRepositoryProvider).puzzleActivity(20);
}, name: 'PuzzleRecentActivityProvider');

/// Fetches the storm dashboard for a given user [UserId].
final stormDashboardProvider = FutureProvider.autoDispose.family<StormDashboard?, UserId>((
  Ref ref,
  UserId id,
) {
  return ref.read(puzzleRepositoryProvider).stormDashboard(id);
}, name: 'StormDashboardProvider');

/// Fetches available puzzle themes.
final puzzleThemesProvider = FutureProvider.autoDispose<IMap<PuzzleThemeKey, PuzzleThemeData>>((
  Ref ref,
) {
  return ref.withClientCacheFor(
    (client) => PuzzleRepository(client).puzzleThemes(),
    const Duration(days: 1),
  );
}, name: 'PuzzleThemesProvider');

/// Fetches available puzzle openings.
final puzzleOpeningsProvider = FutureProvider.autoDispose
    .family<IList<PuzzleOpeningFamily>, PuzzleOpeningSort>((Ref ref, PuzzleOpeningSort sort) {
      return ref.withClientCacheFor(
        (client) =>
            PuzzleRepository(client)
                .puzzleOpenings(alphabetical: sort == PuzzleOpeningSort.alphabetical),
        const Duration(days: 1),
      );
    }, name: 'PuzzleOpeningsProvider');

/// Returns a flattened list of openings with their respective counts.
final flatOpeningsListProvider = FutureProvider.autoDispose<IList<PuzzleOpeningData>>((
  Ref ref,
) async {
  final families = await ref.watch(puzzleOpeningsProvider(PuzzleOpeningSort.popular).future);
  return families
      .map(
        (f) => [
          (key: f.key, name: f.name, count: f.count),
          ...f.openings.map((o) => (key: o.key, name: '${f.name}: ${o.name}', count: o.count)),
        ],
      )
      .expand((e) => e)
      .toIList();
}, name: 'FlatOpeningsListProvider');

/// Provides the name of a puzzle opening given its key.
final puzzleOpeningNameProvider = FutureProvider.autoDispose.family<String, String>((
  Ref ref,
  String key,
) async {
  final openings = await ref.watch(flatOpeningsListProvider.future);
  return openings.firstWhere((element) => element.key == key).name;
}, name: 'PuzzleOpeningNameProvider');
