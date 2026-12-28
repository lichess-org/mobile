import 'dart:async';
import 'dart:math' as math;

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/practice_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/engine/engine.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/engine_providers.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_scan_preferences.dart';
import 'package:lichess_mobile/src/service/weights_service.dart';
import 'package:logging/logging.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

final _logger = Logger('LocalChartScanController');

/// Formats [remaining] as a compact human-readable ETA (e.g. `~45s left`, `~1m 20s left`).
String? formatLocalScanEta(Duration? remaining) {
  if (remaining == null) return null;
  final totalSeconds = remaining.inSeconds;
  if (totalSeconds < 1) return '<1s left';
  if (totalSeconds < 60) return '~${totalSeconds}s left';
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '~${minutes}m ${seconds}s left';
}

/// Formats a compact status label for an active local chart scan.
String formatLocalScanStatus(LocalChartScanState scan) {
  final enginesPart = scan.activeEngines > 1 ? ' · ${scan.activeEngines} engines' : '';
  final configPart = 'd${scan.targetDepth}$enginesPart · ${scan.activeThreads}t';
  final eta = formatLocalScanEta(scan.estimatedRemaining);
  final base = 'Analyzing on device (${scan.scannedCount}/${scan.totalCount}, $configPart)';
  return eta != null ? '$base · $eta' : base;
}

class const _ScanJob({
  required final int moveIndex,
  required final Position position,
  required final IList<UCIMove> uciMoves,
});

class const _ScanParams({
  required final int depth,
  required final Duration maxTimePerPly,
  required final int threads,
  required final ISet<TutorScanEngine> engines,
});

/// State of the background or manual local Stockfish mainline scan for one [EvaluationContext].
class const LocalChartScanState({
  /// Evaluations keyed by 0-based mainline move index (`0` = after move 1 by White).
  final IMap<int, LocalEval> evalsByMoveIndex = const IMapConst({}),
  final bool isScanning = false,
  final bool isManualScan = false,
  final int scannedCount = 0,
  final int totalCount = 0,
  final int targetDepth = 10,
  final int activeEngines = 1,
  final int activeThreads = 1,
  final Duration? estimatedRemaining,
  final bool isPaused = false,
  final String? errorMessage,
}) {
  static const empty = LocalChartScanState();

  LocalChartScanState copyWith({
    IMap<int, LocalEval>? evalsByMoveIndex,
    bool? isScanning,
    bool? isManualScan,
    int? scannedCount,
    int? totalCount,
    int? targetDepth,
    int? activeEngines,
    int? activeThreads,
    Duration? Function()? estimatedRemaining,
    bool? isPaused,
    String? Function()? errorMessage,
  }) => LocalChartScanState(
    evalsByMoveIndex: evalsByMoveIndex ?? this.evalsByMoveIndex,
    isScanning: isScanning ?? this.isScanning,
    isManualScan: isManualScan ?? this.isManualScan,
    scannedCount: scannedCount ?? this.scannedCount,
    totalCount: totalCount ?? this.totalCount,
    targetDepth: targetDepth ?? this.targetDepth,
    activeEngines: activeEngines ?? this.activeEngines,
    activeThreads: activeThreads ?? this.activeThreads,
    estimatedRemaining: estimatedRemaining != null ? estimatedRemaining() : this.estimatedRemaining,
    isPaused: isPaused ?? this.isPaused,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}

/// Evaluates unanalyzed mainline positions directly on [engineProvider] using `go depth` +
/// `maxTimePerPly` timeout (bypassing [PositionEvaluator]'s 200ms UI throttle) and the user's
/// saved [tutorScanPrefsProvider] settings.
///
/// Supports 1–3 concurrent bundled engines pulling plies from a shared dynamic queue. Background
/// scans pause automatically whenever active board analysis is enabled or Practice mode is active.
/// Explicit manual scans temporarily take priority over active board analysis (yielding only to
/// Practice mode) and keep the screen awake until finished or cancelled.
final localChartScanControllerProvider = NotifierProvider.autoDispose
    .family<LocalChartScanController, LocalChartScanState, EvaluationContext>(
      LocalChartScanController.new,
      name: 'LocalChartScanControllerProvider',
    );

class LocalChartScanController(final EvaluationContext context)
    extends Notifier<LocalChartScanState> {
  final List<ProviderSubscription<AsyncValue<Engine>>> _engineSubscriptions = [];
  final Set<Search> _activeSearches = {};
  ViewRoot? _lastRoot;
  _ScanParams? _lastManualParams;
  int _generation = 0;
  bool _runningLoop = false;
  bool _summaryVisible = false;
  bool _isManualScan = false;
  bool _wakelockActive = false;

  @override
  LocalChartScanState build() {
    ref.onDispose(_cleanup);

    // Yield background scans immediately when the user turns on active board analysis.
    // Manual scans temporarily take priority over live board analysis.
    ref.listen<bool>(engineEvaluationPreferencesProvider.select((p) => p.isEnabled), (_, enabled) {
      if (_isManualScan) return;
      if (enabled) {
        _pause();
      } else if (_summaryVisible && _lastRoot != null) {
        _scheduleStart(_lastRoot!, manual: false);
      }
    });

    // Always yield immediately when Practice mode starts.
    ref.listen<bool>(practiceControllerProvider(context).select((p) => p.isActive), (_, active) {
      if (active) {
        _pause(cancelManual: true);
      } else if (_summaryVisible && _lastRoot != null) {
        _scheduleStart(_lastRoot!, manual: false);
      }
    });

    return LocalChartScanState.empty;
  }

  bool get _isPracticeActive =>
      ref.read(practiceControllerProvider(context).exists) &&
      ref.read(practiceControllerProvider(context)).isActive;

  bool get _shouldPauseForBackground {
    final evalEnabled = ref.read(engineEvaluationPreferencesProvider).isEnabled;
    return evalEnabled || _isPracticeActive;
  }

  _ScanParams _resolveDefaultParams() {
    final saved = ref.read(tutorScanPrefsProvider);
    final budget = ref.read(engineBudgetProvider);
    final globalEngine = ref.read(engineEvaluationPreferencesProvider).enginePref;
    final threads = budget.analysisThreads(saved.threads);
    final engines = saved.enabledEngines ?? ISet([TutorScanEngine.fromEnginePref(globalEngine)]);
    return _ScanParams(
      depth: saved.depth,
      maxTimePerPly: saved.maxTimePerPly,
      threads: threads,
      engines: engines,
    );
  }

  /// Requests scanning [root]'s mainline while the summary tab is visible, using the saved
  /// [tutorScanPrefsProvider] settings.
  void ensureScanning(ViewRoot root) {
    _summaryVisible = true;
    final rootChanged = !identical(_lastRoot, root);
    _lastRoot = root;

    if (_isManualScan) {
      if (rootChanged && _runningLoop) {
        _scheduleStart(root, manual: true, params: _lastManualParams);
      }
      return;
    }

    if (_shouldPauseForBackground) {
      if (!state.isPaused) {
        state = state.copyWith(isPaused: true, isScanning: false, estimatedRemaining: () => null);
      }
      return;
    }

    if (!_runningLoop || rootChanged) {
      _scheduleStart(root, manual: false);
    }
  }

  /// Starts an explicit on-device scan using the given settings (falling back to
  /// [tutorScanPrefsProvider] for any omitted parameter).
  ///
  /// Temporarily takes priority over active board analysis so the user can always run full-game
  /// analysis on-device, even when live engine analysis is enabled or logged out.
  void startManualScan(
    ViewRoot root, {
    int? depth,
    Duration? maxTimePerPly,
    int? threads,
    ISet<TutorScanEngine>? engines,
  }) {
    _lastRoot = root;
    if (_isPracticeActive) return;

    final defaults = _resolveDefaultParams();
    final budget = ref.read(engineBudgetProvider);
    final params = _ScanParams(
      depth: (depth ?? defaults.depth).clamp(kTutorScanMinDepth, kTutorScanMaxDepth),
      maxTimePerPly: maxTimePerPly ?? defaults.maxTimePerPly,
      threads: budget.analysisThreads(threads ?? defaults.threads),
      engines: (engines != null && engines.isNotEmpty) ? engines : defaults.engines,
    );

    _lastManualParams = params;
    _isManualScan = true;

    // Stop any live board evaluation immediately because this scan runs directly on
    // engineProvider rather than going through PositionEvaluator's last-caller-wins queue.
    if (ref.read(positionEvaluatorProvider(context).exists)) {
      ref.read(positionEvaluatorProvider(context).notifier).stop();
    }

    _scheduleStart(root, manual: true, params: params);
  }

  /// Cancels an active manual or background scan.
  void cancelScan() {
    _isManualScan = false;
    _lastManualParams = null;
    _generation++;
    _runningLoop = false;
    _stopAllEngines();
    _releaseWakelock();
    if (ref.mounted) {
      state = state.copyWith(
        isScanning: false,
        isManualScan: false,
        isPaused: false,
        estimatedRemaining: () => null,
      );
    }
  }

  /// Stops background scanning when the summary tab is disposed or hidden.
  ///
  /// Explicit manual scans continue running in the background while the user inspects the board.
  void pauseForHiddenSummary() {
    _summaryVisible = false;
    if (_isManualScan) return;
    _generation++;
    _runningLoop = false;
    _stopAllEngines();
    // Defer the state write because this is called from State.dispose() during widget unmount,
    // when Riverpod forbids modifying a watched provider synchronously.
    Future.microtask(() {
      if (!ref.mounted || _summaryVisible || _isManualScan || _runningLoop) return;
      if (state.isScanning || !state.isPaused) {
        state = state.copyWith(isScanning: false, isPaused: true, estimatedRemaining: () => null);
      }
    });
  }

  void _scheduleStart(ViewRoot root, {required bool manual, _ScanParams? params}) {
    if (manual) {
      if (_isPracticeActive) return;
    } else {
      if (_shouldPauseForBackground || !_summaryVisible) return;
    }

    final effectiveParams = params ?? _resolveDefaultParams();
    final targetDepth = effectiveParams.depth;
    final mainline = root.mainline.toList(growable: false);
    if (mainline.isEmpty) return;

    // Seed any already-cached eval at target depth without re-evaluating.
    final updated = Map<int, LocalEval>.from(state.evalsByMoveIndex.unlock);
    final jobs = <_ScanJob>[];
    final uciMoves = <UCIMove>[];
    final initialPosition = root.position;
    Position prevPos = initialPosition;

    for (var i = 0; i < mainline.length; i++) {
      final node = mainline[i];
      final normalizedUci = prevPos.normalizeMove(node.sanMove.move).uci;
      uciMoves.add(normalizedUci);
      prevPos = node.position;

      final existing = updated[i];
      if (existing != null && existing.depth >= targetDepth) continue;
      final nodeEval = node.eval;
      if (nodeEval is LocalEval && nodeEval.depth >= targetDepth) {
        updated[i] = nodeEval;
        continue;
      }
      if (nodeEval is CloudEval && nodeEval.depth >= targetDepth) {
        continue;
      }
      if (node.position.isGameOver) continue;

      jobs.add(_ScanJob(moveIndex: i, position: node.position, uciMoves: uciMoves.lock));
    }

    if (jobs.isEmpty) {
      _isManualScan = false;
      _lastManualParams = null;
      _releaseWakelock();
      state = state.copyWith(
        evalsByMoveIndex: updated.lock,
        isScanning: false,
        isManualScan: false,
        isPaused: false,
        targetDepth: targetDepth,
        activeEngines: 1,
        activeThreads: effectiveParams.threads,
        totalCount: mainline.length,
        scannedCount: mainline.length,
        estimatedRemaining: () => null,
        errorMessage: () => null,
      );
      return;
    }

    final gen = ++_generation;
    _stopAllEngines();
    _runningLoop = true;
    _isManualScan = manual;
    if (manual) {
      _acquireWakelock();
    } else {
      _releaseWakelock();
    }

    final initialEtaMs =
        (jobs.length * effectiveParams.maxTimePerPly.inMilliseconds) ~/
        math.max(1, effectiveParams.engines.length);
    state = state.copyWith(
      evalsByMoveIndex: updated.lock,
      isScanning: true,
      isManualScan: manual,
      isPaused: false,
      targetDepth: targetDepth,
      activeEngines: effectiveParams.engines.length.clamp(1, effectiveParams.threads),
      activeThreads: effectiveParams.threads,
      totalCount: mainline.length,
      scannedCount: mainline.length - jobs.length,
      estimatedRemaining: () => Duration(milliseconds: initialEtaMs),
      errorMessage: () => null,
    );

    unawaited(
      _scanLoop(
        initialPosition: initialPosition,
        jobs: jobs,
        totalMoves: mainline.length,
        gen: gen,
        manual: manual,
        params: effectiveParams,
      ),
    );
  }

  void _pause({bool cancelManual = false}) {
    if (cancelManual) {
      _isManualScan = false;
      _lastManualParams = null;
      _releaseWakelock();
    }
    _generation++;
    _runningLoop = false;
    _stopAllEngines();
    if (ref.mounted && (state.isScanning || state.isManualScan || !state.isPaused)) {
      state = state.copyWith(
        isScanning: false,
        isManualScan: !cancelManual && state.isManualScan,
        isPaused: true,
        estimatedRemaining: () => null,
      );
    }
  }

  Future<void> _scanLoop({
    required Position initialPosition,
    required List<_ScanJob> jobs,
    required int totalMoves,
    required int gen,
    required bool manual,
    required _ScanParams params,
  }) async {
    final stopwatch = Stopwatch()..start();
    var nextJobIndex = 0;
    var completedNew = 0;
    var remaining = jobs.length;

    bool shouldStop() =>
        manual ? _isPracticeActive : (!_summaryVisible || _shouldPauseForBackground);

    try {
      final nnueService = ref.read(stockfishNnueServiceProvider);
      final hasNonStandard =
          !officialStockfishVariants.contains(context.variant) ||
          jobs.any((j) => hasNonStandardMaterial(j.position));

      final Map<TutorScanEngine, int> allocation;
      if (hasNonStandard) {
        allocation = {TutorScanEngine.fairy: params.threads};
      } else {
        final hasNnue = params.engines.contains(.sfLatest) && await nnueService.checkNNUEFile();
        if (!ref.mounted || gen != _generation || shouldStop()) return;

        final activeEngines = clampTutorScanEnginesForThreads(
          selected: params.engines,
          threads: params.threads,
          hasNnue: hasNnue,
        );
        allocation = allocateTutorScanThreads(
          selected: activeEngines,
          totalThreads: params.threads,
        );
      }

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

      final workers = <(TutorScanEngine, Engine, int)>[];
      await Future.wait([
        for (final entry in specsByEngine.entries)
          ref
              .read(engineProvider(entry.value).future)
              .then((engine) {
                workers.add((entry.key, engine, allocation[entry.key] ?? 1));
              })
              .catchError((Object e, StackTrace st) {
                _logger.warning('Could not start ${entry.key.label} for chart scan', e, st);
              }),
      ]);

      if (!ref.mounted || gen != _generation || shouldStop()) return;
      if (workers.isEmpty) {
        throw StateError('No local Stockfish engine could be started.');
      }

      final totalWorkerThreads = workers.fold<int>(0, (sum, w) => sum + w.$3);
      state = state.copyWith(activeEngines: workers.length, activeThreads: totalWorkerThreads);

      Future<void> runWorker((TutorScanEngine, Engine, int) worker) async {
        final (engineType, engine, workerThreads) = worker;
        final gameToken = ('local-chart-scan', context.id, engineType.name);

        while (ref.mounted && gen == _generation && !shouldStop()) {
          final idx = nextJobIndex++;
          if (idx >= jobs.length) break;

          final job = jobs[idx];
          final request = SearchRequest(
            initialPosition: initialPosition,
            moves: job.uciMoves,
            variant: context.variant,
            limit: SearchLimit.depth(params.depth),
            threads: workerThreads,
            multiPv: 1,
            game: gameToken,
          );

          final result = await _awaitDirectSearch(
            engine: engine,
            request: request,
            position: job.position,
            timeout: params.maxTimePerPly,
          );

          if (!ref.mounted || gen != _generation || shouldStop()) break;

          completedNew++;
          remaining = (remaining - 1).clamp(0, jobs.length);
          final avgMsPerPly = completedNew > 0
              ? stopwatch.elapsedMilliseconds / completedNew
              : params.maxTimePerPly.inMilliseconds.toDouble();
          final eta = remaining > 0
              ? Duration(milliseconds: (remaining * avgMsPerPly).round())
              : null;

          final nextMap = result != null
              ? state.evalsByMoveIndex.add(job.moveIndex, result)
              : state.evalsByMoveIndex;
          state = state.copyWith(
            evalsByMoveIndex: nextMap,
            scannedCount: (state.scannedCount + 1).clamp(0, totalMoves),
            estimatedRemaining: () => eta,
          );
        }
      }

      await Future.wait([for (final worker in workers) runWorker(worker)]);

      if (ref.mounted && gen == _generation) {
        final stopped = shouldStop();
        state = state.copyWith(
          isScanning: false,
          isManualScan: false,
          isPaused: stopped,
          scannedCount: stopped ? state.scannedCount : totalMoves,
          totalCount: totalMoves,
          estimatedRemaining: () => null,
        );
      }
    } catch (e, st) {
      _logger.warning('Local chart scan error', e, st);
      if (ref.mounted && gen == _generation) {
        state = state.copyWith(
          isScanning: false,
          isManualScan: false,
          estimatedRemaining: () => null,
          errorMessage: () => 'Local scan failed: $e',
        );
      }
    } finally {
      if (gen == _generation) {
        _runningLoop = false;
        if (manual) {
          _isManualScan = false;
          _lastManualParams = null;
          _releaseWakelock();
        }
        _stopAllEngines();
      }
    }
  }

  Future<LocalEval?> _awaitDirectSearch({
    required Engine engine,
    required SearchRequest request,
    required Position position,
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
    try {
      await search.bestMove.timeout(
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
    if (chosen == null || (chosen.cp == null && chosen.mate == null)) return null;

    final isMate = chosen.mate != null;
    final povEv = chosen.mate ?? chosen.cp!;
    final ev = position.turn == Side.white ? povEv : -povEv;
    final pvData = PvData(moves: chosen.pv, cp: isMate ? null : ev, mate: isMate ? ev : null);

    return LocalEval(
      position: position,
      searchTime: chosen.elapsed,
      depth: chosen.depth,
      nodes: chosen.nodes,
      cp: isMate ? null : ev,
      mate: isMate ? ev : null,
      pvs: IList([pvData]),
      millis: chosen.elapsed.inMilliseconds,
      threatMode: false,
    );
  }

  void _stopAllEngines() {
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

  void _cleanup() {
    _generation++;
    _runningLoop = false;
    _summaryVisible = false;
    _isManualScan = false;
    _lastManualParams = null;
    _stopAllEngines();
    _releaseWakelock();
  }
}
