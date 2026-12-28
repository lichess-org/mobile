import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' show RequestAbortedException;
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/engine/engine.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/engine_providers.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_aggregator.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_coach.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_game_analyzer.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_repository.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_scan_preferences.dart';
import 'package:lichess_mobile/src/service/weights_service.dart';
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

final _logger = Logger('TutorController');

/// Arguments identifying the target user for a Tutor & Insights session.
@immutable
class const TutorArgs({required final UserId userId, required final String username}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is TutorArgs && other.userId == userId);

  @override
  int get hashCode => userId.hashCode;
}

/// Complete reactive UI state for `ProfileTutorScreen`.
@immutable
class const TutorState({
  final bool isLoadingCache = true,
  final bool isFetching = false,
  final int fetchCount = 0,
  final int fetchAnalyzedCount = 0,
  final int fetchWorkers = 0,
  final int fetchTarget = 200,
  final bool isScanning = false,
  final int scanGamesDone = 0,
  final int scanGamesTotal = 0,
  final int scanPliesDone = 0,
  final int scanPliesTotal = 0,
  final int scanThreads = 1,
  final int scanDepth = 10,
  final int scanEngines = 1,
  final Duration? scanEta,
  final String? errorMessage,
  final TutorRunConfig config = const TutorRunConfig(),
  final TutorFilterState filter = TutorFilterState.defaultFilter,
  final IList<TutorGameDigest> digests = const IListConst([]),
  final TutorAggregatedInsights insights = TutorAggregatedInsights.empty,
  final TutorCoachReport? coachReport,
  final TutorSnapshotSummary? currentSnapshot,
  final TutorSnapshotSummary? previousSnapshot,
  final TutorSnapshotDiff? snapshotDiff,
  final IMap<String, TutorMistakeProgress> mistakeProgress = const IMapConst({}),
  final TutorMatrixMetric matrixMetric = .accuracy,
  final TutorMatrixDimension matrixDimension = .opening,
  final IList<TutorMatrixRow> matrixRows = const IListConst([]),
  final bool isMe = false,
}) {
  bool get hasData => digests.isNotEmpty;

  TutorState copyWith({
    bool? isLoadingCache,
    bool? isFetching,
    int? fetchCount,
    int? fetchAnalyzedCount,
    int? fetchWorkers,
    int? fetchTarget,
    bool? isScanning,
    int? scanGamesDone,
    int? scanGamesTotal,
    int? scanPliesDone,
    int? scanPliesTotal,
    int? scanThreads,
    int? scanDepth,
    int? scanEngines,
    Duration? Function()? scanEta,
    String? Function()? errorMessage,
    TutorRunConfig? config,
    TutorFilterState? filter,
    IList<TutorGameDigest>? digests,
    TutorAggregatedInsights? insights,
    TutorCoachReport? Function()? coachReport,
    TutorSnapshotSummary? Function()? currentSnapshot,
    TutorSnapshotSummary? Function()? previousSnapshot,
    TutorSnapshotDiff? Function()? snapshotDiff,
    IMap<String, TutorMistakeProgress>? mistakeProgress,
    TutorMatrixMetric? matrixMetric,
    TutorMatrixDimension? matrixDimension,
    IList<TutorMatrixRow>? matrixRows,
    bool? isMe,
  }) => TutorState(
    isLoadingCache: isLoadingCache ?? this.isLoadingCache,
    isFetching: isFetching ?? this.isFetching,
    fetchCount: fetchCount ?? this.fetchCount,
    fetchAnalyzedCount: fetchAnalyzedCount ?? this.fetchAnalyzedCount,
    fetchWorkers: fetchWorkers ?? this.fetchWorkers,
    fetchTarget: fetchTarget ?? this.fetchTarget,
    isScanning: isScanning ?? this.isScanning,
    scanGamesDone: scanGamesDone ?? this.scanGamesDone,
    scanGamesTotal: scanGamesTotal ?? this.scanGamesTotal,
    scanPliesDone: scanPliesDone ?? this.scanPliesDone,
    scanPliesTotal: scanPliesTotal ?? this.scanPliesTotal,
    scanThreads: scanThreads ?? this.scanThreads,
    scanDepth: scanDepth ?? this.scanDepth,
    scanEngines: scanEngines ?? this.scanEngines,
    scanEta: scanEta != null ? scanEta() : this.scanEta,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    config: config ?? this.config,
    filter: filter ?? this.filter,
    digests: digests ?? this.digests,
    insights: insights ?? this.insights,
    coachReport: coachReport != null ? coachReport() : this.coachReport,
    currentSnapshot: currentSnapshot != null ? currentSnapshot() : this.currentSnapshot,
    previousSnapshot: previousSnapshot != null ? previousSnapshot() : this.previousSnapshot,
    snapshotDiff: snapshotDiff != null ? snapshotDiff() : this.snapshotDiff,
    mistakeProgress: mistakeProgress ?? this.mistakeProgress,
    matrixMetric: matrixMetric ?? this.matrixMetric,
    matrixDimension: matrixDimension ?? this.matrixDimension,
    matrixRows: matrixRows ?? this.matrixRows,
    isMe: isMe ?? this.isMe,
  );
}

final tutorControllerProvider = NotifierProvider.autoDispose
    .family<TutorController, TutorState, TutorArgs>(
      TutorController.new,
      name: 'TutorControllerProvider',
    );

class TutorController(final TutorArgs args) extends Notifier<TutorState> {
  Completer<void>? _abortCompleter;
  final List<ProviderSubscription<AsyncValue<Engine>>> _engineSubscriptions = [];
  final Set<Search> _activeSearches = {};
  int _scanGeneration = 0;
  bool _wakelockActive = false;

  @override
  TutorState build() {
    ref.onDispose(() {
      _abortCompleter?.complete();
      _abortCompleter = null;
      _scanGeneration++;
      _stopAllScanEngines();
      _releaseWakelock();
    });
    final authUser = ref.read(authControllerProvider);
    final isMe = authUser != null && authUser.user.id == args.userId;
    Future.microtask(_loadCache);
    return TutorState(isMe: isMe);
  }

  Future<void> _loadCache() async {
    final repo = ref.read(tutorRepositoryProvider);
    try {
      final cached = await repo.loadCachedData(args.userId.value);
      if (!ref.mounted) return;
      final config = cached.lastConfig ?? const TutorRunConfig();
      final filter = TutorFilterState.fromConfig(config);
      final computed = _recompute(
        digests: cached.digests,
        filter: filter,
        metric: state.matrixMetric,
        dimension: state.matrixDimension,
        previousSnapshot: cached.previousSnapshot,
        currentSnapshot: cached.currentSnapshot,
      );
      state = state.copyWith(
        isLoadingCache: false,
        config: config,
        filter: filter,
        digests: cached.digests,
        insights: computed.insights,
        coachReport: () => computed.report,
        currentSnapshot: () => cached.currentSnapshot,
        previousSnapshot: () => cached.previousSnapshot,
        snapshotDiff: () => computed.diff,
        mistakeProgress: cached.mistakeProgress,
        matrixRows: computed.matrixRows,
      );
    } catch (e, st) {
      _logger.warning('Failed to load tutor cache for ${args.userId}', e, st);
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoadingCache: false,
        errorMessage: () => 'Could not load cached analysis.',
      );
    }
  }

  /// Runs a full fetch & analysis, shifting the previous cached snapshot for diff comparison.
  Future<void> runFull(TutorRunConfig config) async {
    if (state.isFetching) return;
    cancelLocalStockfishScan();
    final abort = Completer<void>();
    _abortCompleter = abort;
    state = state.copyWith(
      isFetching: true,
      fetchCount: 0,
      fetchAnalyzedCount: 0,
      fetchWorkers: 0,
      fetchTarget: config.maxGames,
      config: config,
      errorMessage: () => null,
    );

    final repo = ref.read(tutorRepositoryProvider);
    final viewerId = ref.read(authControllerProvider)?.user.id.value;
    try {
      final fetched = await repo.fetchUserGames(
        userId: args.userId.value,
        config: config,
        viewerUserId: viewerId,
        abortTrigger: abort.future,
        onAnalysisProgress: (fetchedCount, analyzedCount, target, workers) {
          if (!ref.mounted || abort.isCompleted) return;
          state = state.copyWith(
            fetchCount: fetchedCount,
            fetchAnalyzedCount: analyzedCount,
            fetchTarget: target,
            fetchWorkers: workers,
          );
        },
      );
      if (!ref.mounted) return;
      final previousSnap = state.currentSnapshot;
      final filter = TutorFilterState.fromConfig(config);
      final computed = _recompute(
        digests: fetched,
        filter: filter,
        metric: state.matrixMetric,
        dimension: state.matrixDimension,
        previousSnapshot: previousSnap,
      );
      final newSnap = buildSnapshotSummary(
        insights: computed.insights,
        archetypeName: computed.report.archetype.name,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );
      await repo.saveFullRun(
        userId: args.userId.value,
        digests: fetched,
        newSnapshot: newSnap,
        config: config,
      );
      ref.invalidate(tutorSnapshotSummaryProvider(args.userId));
      if (!ref.mounted) return;
      state = state.copyWith(
        isFetching: false,
        filter: filter,
        digests: fetched,
        insights: computed.insights,
        coachReport: () => computed.report,
        currentSnapshot: () => newSnap,
        previousSnapshot: () => previousSnap,
        snapshotDiff: () => previousSnap != null
            ? diffTutorSnapshots(current: newSnap, previous: previousSnap)
            : null,
        matrixRows: computed.matrixRows,
      );
    } on RequestAbortedException {
      if (ref.mounted) state = state.copyWith(isFetching: false);
    } catch (e, st) {
      _logger.warning('Tutor full run failed for ${args.userId}', e, st);
      if (!ref.mounted) return;
      state = state.copyWith(isFetching: false, errorMessage: () => 'Could not fetch games: $e');
    } finally {
      if (identical(_abortCompleter, abort)) _abortCompleter = null;
    }
  }

  /// Fetches only games newer than the latest cached game, merges them, and updates the diff.
  Future<void> runUpdate() async {
    if (state.isFetching) return;
    if (state.digests.isEmpty) {
      await runFull(state.config);
      return;
    }
    cancelLocalStockfishScan();
    final abort = Completer<void>();
    _abortCompleter = abort;
    final newestMs = state.digests.map((d) => d.createdAtMs).reduce((a, b) => a > b ? a : b);
    state = state.copyWith(
      isFetching: true,
      fetchCount: 0,
      fetchAnalyzedCount: 0,
      fetchWorkers: 0,
      fetchTarget: state.config.maxGames,
      errorMessage: () => null,
    );

    final repo = ref.read(tutorRepositoryProvider);
    final viewerId = ref.read(authControllerProvider)?.user.id.value;
    try {
      final newer = await repo.fetchUserGames(
        userId: args.userId.value,
        config: state.config,
        sinceMs: newestMs + 1,
        viewerUserId: viewerId,
        abortTrigger: abort.future,
        onAnalysisProgress: (fetchedCount, analyzedCount, target, workers) {
          if (!ref.mounted || abort.isCompleted) return;
          state = state.copyWith(
            fetchCount: fetchedCount,
            fetchAnalyzedCount: analyzedCount,
            fetchTarget: target,
            fetchWorkers: workers,
          );
        },
      );
      if (!ref.mounted) return;

      final mergedMap = <String, TutorGameDigest>{
        for (final d in state.digests) d.gameId: d,
        for (final d in newer) d.gameId: d,
      };
      final merged =
          (mergedMap.values.toList()..sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs))).lock;

      final previousSnap = state.currentSnapshot;
      final computed = _recompute(
        digests: merged,
        filter: state.filter,
        metric: state.matrixMetric,
        dimension: state.matrixDimension,
        previousSnapshot: previousSnap,
      );
      final allInsights = aggregateTutorInsights(
        allDigests: merged,
        filter: TutorFilterState.empty,
        viewerUserId: viewerId,
      );
      final allReport = buildTutorCoachReport(
        username: args.username,
        insights: allInsights,
        isMe: state.isMe,
      );
      final newSnap = buildSnapshotSummary(
        insights: allInsights,
        archetypeName: allReport.archetype.name,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      );
      await repo.saveIncrementalUpdate(
        userId: args.userId.value,
        newDigests: newer,
        newSnapshot: newSnap,
        config: state.config,
      );
      ref.invalidate(tutorSnapshotSummaryProvider(args.userId));
      if (!ref.mounted) return;
      state = state.copyWith(
        isFetching: false,
        digests: merged,
        insights: computed.insights,
        coachReport: () => computed.report,
        currentSnapshot: () => newSnap,
        previousSnapshot: () => previousSnap,
        snapshotDiff: () => previousSnap != null
            ? diffTutorSnapshots(current: newSnap, previous: previousSnap)
            : null,
        matrixRows: computed.matrixRows,
      );
    } on RequestAbortedException {
      if (ref.mounted) state = state.copyWith(isFetching: false);
    } catch (e, st) {
      _logger.warning('Tutor incremental update failed for ${args.userId}', e, st);
      if (!ref.mounted) return;
      state = state.copyWith(isFetching: false, errorMessage: () => 'Update failed: $e');
    } finally {
      if (identical(_abortCompleter, abort)) _abortCompleter = null;
    }
  }

  /// Cancels an active NDJSON download.
  void cancelFetch() {
    if (_abortCompleter != null && !_abortCompleter!.isCompleted) {
      _abortCompleter!.complete();
    }
  }

  /// Updates the global in-memory filter bar and instantaneously recomputes all tabs.
  void updateFilter(TutorFilterState filter) {
    final computed = _recompute(
      digests: state.digests,
      filter: filter,
      metric: state.matrixMetric,
      dimension: state.matrixDimension,
      previousSnapshot: state.previousSnapshot,
      currentSnapshot: state.currentSnapshot,
    );
    state = state.copyWith(
      filter: filter,
      insights: computed.insights,
      coachReport: () => computed.report,
      matrixRows: computed.matrixRows,
    );
  }

  void resetFilters() => updateFilter(TutorFilterState.defaultFilter);

  void clearFilters() => updateFilter(TutorFilterState.empty);

  /// Updates the Explore / Matrix tab query.
  void setMatrixQuery({TutorMatrixMetric? metric, TutorMatrixDimension? dimension}) {
    final nextMetric = metric ?? state.matrixMetric;
    final nextDimension = dimension ?? state.matrixDimension;
    final rows = buildTutorMatrix(
      allDigests: state.digests,
      filter: state.filter,
      metric: nextMetric,
      dimension: nextDimension,
    );
    state = state.copyWith(
      matrixMetric: nextMetric,
      matrixDimension: nextDimension,
      matrixRows: rows,
    );
  }

  /// Records a drill attempt for [mistakeId] and updates in-memory state + SQLite.
  Future<void> recordMistakeAttempt({required String mistakeId, required bool mastered}) async {
    final updated = await ref
        .read(tutorRepositoryProvider)
        .recordMistakeAttempt(userId: args.userId.value, mistakeId: mistakeId, mastered: mastered);
    if (!ref.mounted) return;
    state = state.copyWith(mistakeProgress: state.mistakeProgress.add(mistakeId, updated));
  }

  /// Deletes all cached data for this profile.
  Future<void> clearCache() async {
    cancelFetch();
    cancelLocalStockfishScan();
    await ref.read(tutorRepositoryProvider).clearCache(args.userId.value);
    ref.invalidate(tutorSnapshotSummaryProvider(args.userId));
    if (!ref.mounted) return;
    state = TutorState(isLoadingCache: false, isMe: state.isMe);
  }

  /// Starts a user-triggered batch local Stockfish scan on unanalyzed Standard/Chess960 games.
  ///
  /// Talks directly to [Engine] (via [engineProvider]) instead of `PositionEvaluator` to avoid its
  /// 200ms UI emission throttle and send native `go depth <d>` searches with a `maxTimePerPly`
  /// timeout. Supports running 1 to 3 distinct bundled engine binaries concurrently via a shared
  /// game queue, automatically clamping engines to NNUE availability and [threads] (deactivating
  /// Fairy-Stockfish below 3 threads). Persists each completed game immediately into SQLite.
  Future<void> startLocalStockfishScan({
    int? maxGames,
    int depth = 10,
    Duration maxTimePerPly = const Duration(seconds: 1),
    int? threads,
    ChessEnginePref? enginePref,
    ISet<TutorScanEngine>? engines,
  }) async {
    if (state.isScanning || state.isFetching) return;
    final eligible = state.digests.where(
      (d) => !d.hasEvals && d.isVariantWithFullAnalysis && (d.movesSan?.isNotEmpty ?? false),
    );
    final candidates = (maxGames != null ? eligible.take(maxGames) : eligible).toList();
    if (candidates.isEmpty) return;

    final budget = ref.read(engineBudgetProvider);
    final effectiveThreads = budget.analysisThreads(threads ?? budget.maxCores);
    final nnueService = ref.read(stockfishNnueServiceProvider);

    final requestedEngines = (engines != null && engines.isNotEmpty)
        ? engines
        : ISet([
            TutorScanEngine.fromEnginePref(
              enginePref ?? ref.read(engineEvaluationPreferencesProvider).enginePref,
            ),
          ]);

    final gen = ++_scanGeneration;
    final totalPlies = candidates.fold<int>(
      0,
      (sum, d) => sum + d.movesSan!.trim().split(RegExp(r'\s+')).length,
    );
    state = state.copyWith(
      isScanning: true,
      scanGamesDone: 0,
      scanGamesTotal: candidates.length,
      scanPliesDone: 0,
      scanPliesTotal: totalPlies,
      scanThreads: effectiveThreads,
      scanDepth: depth,
      scanEngines: 1,
      scanEta: () => Duration(milliseconds: totalPlies * maxTimePerPly.inMilliseconds),
      errorMessage: () => null,
    );
    _acquireWakelock();

    final repo = ref.read(tutorRepositoryProvider);
    final scanKey = 'tutor-scan-${args.userId.value}';
    int nextGameIndex = 0;
    int gamesDone = 0;
    int pliesDone = 0;
    bool updatedAny = false;
    final startedAt = DateTime.now();
    final updatedMap = <String, TutorGameDigest>{for (final d in state.digests) d.gameId: d};

    try {
      final hasNnue = requestedEngines.contains(.sfLatest) && await nnueService.checkNNUEFile();
      if (!ref.mounted || gen != _scanGeneration) return;

      final activeEngines = clampTutorScanEnginesForThreads(
        selected: requestedEngines,
        threads: effectiveThreads,
        hasNnue: hasNnue,
      );
      final allocation = allocateTutorScanThreads(
        selected: activeEngines,
        totalThreads: effectiveThreads,
      );

      _stopAllScanEngines();
      final specsByEngine = <TutorScanEngine, EngineSpec>{
        for (final engineType in allocation.keys)
          engineType: switch (engineType) {
            .sfLatest => StockfishSpec.latest(nnuePath: nnueService.nnueFile.path),
            .sfLight => const StockfishSpec.light(),
            .fairy => const StockfishSpec.fairy(),
          },
      };

      for (final spec in specsByEngine.values) {
        _engineSubscriptions.add(ref.listen<AsyncValue<Engine>>(engineProvider(spec), (_, _) {}));
      }

      final runningWorkers = <(TutorScanEngine, Engine, int)>[];
      await Future.wait([
        for (final entry in specsByEngine.entries)
          ref
              .read(engineProvider(entry.value).future)
              .then((engine) {
                runningWorkers.add((entry.key, engine, allocation[entry.key] ?? 1));
              })
              .catchError((Object e, StackTrace st) {
                _logger.warning('Could not start ${entry.key.label} for batch scan', e, st);
              }),
      ]);
      if (!ref.mounted || gen != _scanGeneration) return;
      if (runningWorkers.isEmpty) {
        throw StateError('No local Stockfish engine could be started.');
      }

      final totalWorkerThreads = runningWorkers.fold<int>(0, (sum, w) => sum + w.$3);
      state = state.copyWith(scanEngines: runningWorkers.length, scanThreads: totalWorkerThreads);

      Future<void> runWorker((TutorScanEngine, Engine, int) worker) async {
        final (engineType, engine, workerThreads) = worker;
        while (ref.mounted && gen == _scanGeneration) {
          final gIdx = nextGameIndex++;
          if (gIdx >= candidates.length) break;

          final digest = candidates[gIdx];
          final movesList = digest.movesSan!.trim().split(RegExp(r'\s+'));
          Position pos;
          try {
            pos = digest.initialFen != null && digest.initialFen!.isNotEmpty
                ? Chess.fromSetup(Setup.parseFen(digest.initialFen!))
                : Chess.initial;
          } catch (_) {
            pos = Chess.initial;
          }
          final initialPos = pos;
          final uciMoves = <UCIMove>[];
          final evalsByPly = <TutorPlyEval>[];
          final gameToken = (scanKey, engineType.name, digest.gameId);

          for (int pIdx = 0; pIdx < movesList.length; pIdx++) {
            if (!ref.mounted || gen != _scanGeneration) break;
            final san = movesList[pIdx];
            final move = pos.parseSan(san);
            if (move == null) break;
            final normalizedUci = pos.normalizeMove(move).uci;
            pos = pos.playUnchecked(move);
            uciMoves.add(normalizedUci);

            if (pos.isGameOver) {
              final mate = pos.isCheckmate ? (pos.turn == Side.white ? -1 : 1) : null;
              evalsByPly.add(TutorPlyEval(cp: mate == null ? 0 : null, mate: mate));
            } else {
              final request = SearchRequest(
                initialPosition: initialPos,
                moves: uciMoves.lock,
                variant: digest.variant,
                limit: SearchLimit.depth(depth),
                threads: workerThreads,
                multiPv: 1,
                game: gameToken,
              );
              final plyEval = await _awaitDirectSearch(
                engine: engine,
                request: request,
                sideToMove: pos.turn,
                timeout: maxTimePerPly,
              );
              if (!ref.mounted || gen != _scanGeneration) break;
              evalsByPly.add(plyEval);
            }

            pliesDone++;
            final elapsedMs = DateTime.now().difference(startedAt).inMilliseconds;
            final msPerPly = pliesDone > 0 ? elapsedMs / pliesDone : maxTimePerPly.inMilliseconds;
            final remainingPlies = (totalPlies - pliesDone).clamp(0, totalPlies);
            if (ref.mounted &&
                gen == _scanGeneration &&
                (pliesDone.isEven || pIdx == movesList.length - 1)) {
              state = state.copyWith(
                scanPliesDone: pliesDone,
                scanEta: () => Duration(milliseconds: (remainingPlies * msPerPly).round()),
              );
            }
          }

          if (!ref.mounted || gen != _scanGeneration) break;
          if (evalsByPly.length == movesList.length && evalsByPly.isNotEmpty) {
            final upgraded = reanalyzeDigestWithLocalEvals(digest: digest, evalsByPly: evalsByPly);
            updatedMap[digest.gameId] = upgraded;
            updatedAny = true;
            await repo.saveDigest(userId: args.userId.value, digest: upgraded);
          }

          gamesDone++;
          if (ref.mounted && gen == _scanGeneration) {
            state = state.copyWith(scanGamesDone: gamesDone, scanPliesDone: pliesDone);
          }
        }
      }

      await Future.wait([for (final worker in runningWorkers) runWorker(worker)]);

      if (updatedAny && ref.mounted) {
        final newDigests =
            (updatedMap.values.toList()..sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs)))
                .lock;
        final computed = _recompute(
          digests: newDigests,
          filter: state.filter,
          metric: state.matrixMetric,
          dimension: state.matrixDimension,
          previousSnapshot: state.previousSnapshot,
          currentSnapshot: state.currentSnapshot,
        );
        final viewerId = ref.read(authControllerProvider)?.user.id.value;
        final fullIns = aggregateTutorInsights(
          allDigests: newDigests,
          filter: TutorFilterState.empty,
          viewerUserId: viewerId,
        );
        final fullReport = buildTutorCoachReport(
          username: args.username,
          insights: fullIns,
          isMe: state.isMe,
        );
        final snap = buildSnapshotSummary(
          insights: fullIns,
          archetypeName: fullReport.archetype.name,
          updatedAtMs: DateTime.now().millisecondsSinceEpoch,
        );
        await repo.updateCurrentSnapshot(
          userId: args.userId.value,
          snapshot: snap,
          config: state.config,
        );
        ref.invalidate(tutorSnapshotSummaryProvider(args.userId));
        if (ref.mounted) {
          state = state.copyWith(
            digests: newDigests,
            insights: computed.insights,
            coachReport: () => computed.report,
            matrixRows: computed.matrixRows,
            currentSnapshot: () => snap,
          );
        }
      }
    } catch (e, st) {
      _logger.warning('Batch local Stockfish scan error', e, st);
      if (ref.mounted && gen == _scanGeneration) {
        state = state.copyWith(errorMessage: () => 'Local scan failed: $e');
      }
    } finally {
      _stopAllScanEngines();
      _releaseWakelock();
      if (ref.mounted && gen == _scanGeneration) {
        state = state.copyWith(isScanning: false, scanEta: () => null);
      }
    }
  }

  /// Cancels any active batch local Stockfish scan.
  void cancelLocalStockfishScan() {
    _scanGeneration++;
    _stopAllScanEngines();
    _releaseWakelock();
    if (ref.mounted && state.isScanning) {
      state = state.copyWith(isScanning: false, scanEta: () => null);
    }
  }

  void _stopAllScanEngines() {
    for (final search in _activeSearches.toList()) {
      search.stop();
    }
    _activeSearches.clear();
    for (final sub in _engineSubscriptions) {
      sub.close();
    }
    _engineSubscriptions.clear();
  }

  void _acquireWakelock() {
    if (_wakelockActive) return;
    _wakelockActive = true;
    unawaited(WakelockPlus.enable().catchError((Object _) {}));
  }

  void _releaseWakelock() {
    if (!_wakelockActive) return;
    _wakelockActive = false;
    unawaited(WakelockPlus.disable().catchError((Object _) {}));
  }

  Future<TutorPlyEval> _awaitDirectSearch({
    required Engine engine,
    required SearchRequest request,
    required Side sideToMove,
    required Duration timeout,
  }) async {
    final search = engine.search(request);
    _activeSearches.add(search);
    UciInfo? exactInfo;
    UciInfo? latestInfo;
    final infoSub = search.infos.listen((info) {
      latestInfo = info;
      if (!info.isLowerBound && !info.isUpperBound) {
        exactInfo = info;
      }
    });
    final timer = Timer(timeout, search.stop);
    UCIMove? bestMove;
    try {
      bestMove = await search.bestMove.timeout(
        timeout + const Duration(milliseconds: 500),
        onTimeout: () {
          search.stop();
          return null;
        },
      );
    } finally {
      timer.cancel();
      await infoSub.cancel();
      _activeSearches.remove(search);
    }

    final chosen = exactInfo ?? latestInfo;
    final povCp = chosen?.cp;
    final povMate = chosen?.mate;
    final cpWhite = povCp == null ? null : (sideToMove == Side.white ? povCp : -povCp);
    final mateWhite = povMate == null ? null : (sideToMove == Side.white ? povMate : -povMate);
    return TutorPlyEval(cp: cpWhite, mate: mateWhite, bestUci: bestMove ?? chosen?.pv.firstOrNull);
  }

  ({
    TutorAggregatedInsights insights,
    TutorCoachReport report,
    IList<TutorMatrixRow> matrixRows,
    TutorSnapshotDiff? diff,
  })
  _recompute({
    required IList<TutorGameDigest> digests,
    required TutorFilterState filter,
    required TutorMatrixMetric metric,
    required TutorMatrixDimension dimension,
    TutorSnapshotSummary? previousSnapshot,
    TutorSnapshotSummary? currentSnapshot,
  }) {
    final viewerId = ref.read(authControllerProvider)?.user.id.value;
    final insights = aggregateTutorInsights(
      allDigests: digests,
      filter: filter,
      viewerUserId: viewerId,
    );
    final report = buildTutorCoachReport(
      username: args.username,
      insights: insights,
      isMe: state.isMe,
    );
    final matrixRows = buildTutorMatrix(
      allDigests: digests,
      filter: filter,
      metric: metric,
      dimension: dimension,
    );
    final diff = (currentSnapshot != null && previousSnapshot != null)
        ? diffTutorSnapshots(current: currentSnapshot, previous: previousSnapshot)
        : null;
    return (insights: insights, report: report, matrixRows: matrixRows, diff: diff);
  }
}
