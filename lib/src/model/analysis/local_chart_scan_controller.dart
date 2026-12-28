import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/practice_controller.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/engine/work.dart';
import 'package:logging/logging.dart';

final _logger = Logger('LocalChartScanController');

/// Target search depth for background local Stockfish chart scans.
const int kLocalChartScanTargetDepth = 10;

/// Per-position time cap so the background scan stays snappy even on tricky middlegames.
const Duration kLocalChartScanMaxTimePerPly = Duration(seconds: 2);

/// Target search depth for explicit user-triggered on-device full-game analysis.
const int kLocalManualScanTargetDepth = 14;

/// Per-position time cap for explicit user-triggered on-device full-game analysis.
const Duration kLocalManualScanMaxTimePerPly = Duration(seconds: 3);

/// Initial per-ply estimate before the first position finishes during a scan.
const int _kInitialAutoMsPerPly = 1200;
const int _kInitialManualMsPerPly = 2200;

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

/// State of the background or manual local Stockfish mainline scan for one [EvaluationContext].
class const LocalChartScanState({
  /// Evaluations keyed by 0-based mainline move index (`0` = after move 1 by White).
  final IMap<int, LocalEval> evalsByMoveIndex = const IMapConst({}),
  final bool isScanning = false,
  final bool isManualScan = false,
  final int scannedCount = 0,
  final int totalCount = 0,
  final int targetDepth = kLocalChartScanTargetDepth,
  final Duration? estimatedRemaining,
  final bool isPaused = false,
}) {
  static const empty = LocalChartScanState();

  LocalChartScanState copyWith({
    IMap<int, LocalEval>? evalsByMoveIndex,
    bool? isScanning,
    bool? isManualScan,
    int? scannedCount,
    int? totalCount,
    int? targetDepth,
    Duration? Function()? estimatedRemaining,
    bool? isPaused,
  }) => LocalChartScanState(
    evalsByMoveIndex: evalsByMoveIndex ?? this.evalsByMoveIndex,
    isScanning: isScanning ?? this.isScanning,
    isManualScan: isManualScan ?? this.isManualScan,
    scannedCount: scannedCount ?? this.scannedCount,
    totalCount: totalCount ?? this.totalCount,
    targetDepth: targetDepth ?? this.targetDepth,
    estimatedRemaining: estimatedRemaining != null ? estimatedRemaining() : this.estimatedRemaining,
    isPaused: isPaused ?? this.isPaused,
  );
}

/// Evaluates unanalyzed mainline positions in the background at depth 10 (single-PV) to populate
/// the enhanced graph's gold **Local** curve, or runs an explicit deeper scan at depth 14 when
/// requested by the user.
///
/// Background scans automatically pause whenever active board analysis is enabled or Practice mode
/// is active. Explicit manual scans temporarily take priority over active board analysis (yielding
/// only to Practice mode) and release the evaluator when finished or cancelled.
final localChartScanControllerProvider = NotifierProvider.autoDispose
    .family<LocalChartScanController, LocalChartScanState, EvaluationContext>(
      LocalChartScanController.new,
      name: 'LocalChartScanControllerProvider',
    );

class LocalChartScanController(final EvaluationContext context)
    extends Notifier<LocalChartScanState> {
  ProviderSubscription<EngineEvaluationState>? _evaluatorSubscription;
  StreamSubscription<EvalResult>? _evalSub;
  Timer? _safetyTimer;
  ViewRoot? _lastRoot;
  int _generation = 0;
  bool _runningLoop = false;
  bool _summaryVisible = false;
  bool _isManualScan = false;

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

  /// Requests scanning [root]'s mainline while the summary tab is visible.
  void ensureScanning(ViewRoot root) {
    _summaryVisible = true;
    final rootChanged = !identical(_lastRoot, root);
    _lastRoot = root;

    if (_isManualScan) {
      if (rootChanged && _runningLoop) {
        _scheduleStart(root, manual: true);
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

  /// Starts an explicit deeper on-device scan (depth 14, up to 3s/ply).
  ///
  /// Temporarily takes priority over active board analysis so the user can always run full-game
  /// analysis on-device, even when live engine analysis is enabled or logged out.
  void startManualScan(ViewRoot root) {
    _lastRoot = root;
    if (_isPracticeActive) return;
    _isManualScan = true;
    _scheduleStart(root, manual: true);
  }

  /// Cancels an active manual or background scan.
  void cancelScan() {
    _isManualScan = false;
    _generation++;
    _runningLoop = false;
    _cancelActiveSearch();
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
    _pause();
  }

  void _scheduleStart(ViewRoot root, {required bool manual}) {
    if (manual) {
      if (_isPracticeActive) return;
    } else {
      if (_shouldPauseForBackground || !_summaryVisible) return;
    }

    final targetDepth = manual ? kLocalManualScanTargetDepth : kLocalChartScanTargetDepth;
    final maxTimePerPly = manual ? kLocalManualScanMaxTimePerPly : kLocalChartScanMaxTimePerPly;
    final initialMsPerPly = manual ? _kInitialManualMsPerPly : _kInitialAutoMsPerPly;

    final mainline = root.mainline.toList(growable: false);
    if (mainline.isEmpty) return;

    // Seed any already-cached node.eval at target depth without re-evaluating.
    final updated = Map<int, LocalEval>.from(state.evalsByMoveIndex.unlock);
    var pendingCount = 0;
    for (var i = 0; i < mainline.length; i++) {
      final existing = updated[i];
      if (existing != null && existing.depth >= targetDepth) continue;
      final nodeEval = mainline[i].eval;
      if (nodeEval is LocalEval && nodeEval.depth >= targetDepth) {
        updated[i] = nodeEval;
        continue;
      }
      if (nodeEval is CloudEval && nodeEval.depth >= targetDepth) {
        continue;
      }
      if (mainline[i].position.isGameOver) continue;
      pendingCount++;
    }

    if (pendingCount == 0) {
      _isManualScan = false;
      state = state.copyWith(
        evalsByMoveIndex: updated.lock,
        isScanning: false,
        isManualScan: false,
        isPaused: false,
        targetDepth: targetDepth,
        totalCount: mainline.length,
        scannedCount: mainline.length,
        estimatedRemaining: () => null,
      );
      return;
    }

    final gen = ++_generation;
    _cancelActiveSearch();
    _runningLoop = true;
    _isManualScan = manual;
    state = state.copyWith(
      evalsByMoveIndex: updated.lock,
      isScanning: true,
      isManualScan: manual,
      isPaused: false,
      targetDepth: targetDepth,
      totalCount: mainline.length,
      scannedCount: mainline.length - pendingCount,
      estimatedRemaining: () => Duration(milliseconds: pendingCount * initialMsPerPly),
    );

    unawaited(
      _scanLoop(
        root,
        mainline,
        gen,
        manual: manual,
        targetDepth: targetDepth,
        maxTimePerPly: maxTimePerPly,
        initialPending: pendingCount,
        initialMsPerPly: initialMsPerPly,
      ),
    );
  }

  void _pause({bool cancelManual = false}) {
    if (cancelManual) _isManualScan = false;
    _generation++;
    _runningLoop = false;
    _cancelActiveSearch();
    if (ref.mounted && (state.isScanning || state.isManualScan || !state.isPaused)) {
      state = state.copyWith(
        isScanning: false,
        isManualScan: !cancelManual && state.isManualScan,
        isPaused: true,
        estimatedRemaining: () => null,
      );
    }
  }

  Future<void> _scanLoop(
    ViewRoot root,
    List<ViewBranch> mainline,
    int gen, {
    required bool manual,
    required int targetDepth,
    required Duration maxTimePerPly,
    required int initialPending,
    required int initialMsPerPly,
  }) async {
    final steps = <Step>[];
    final initialPosition = root.position;
    final stopwatch = Stopwatch()..start();
    var completedNew = 0;
    var remaining = initialPending;

    for (var i = 0; i < mainline.length; i++) {
      final node = mainline[i];
      steps.add(Step(position: node.position, sanMove: node.sanMove, eval: node.eval));

      final shouldStop = manual
          ? _isPracticeActive
          : (!_summaryVisible || _shouldPauseForBackground);
      if (gen != _generation || !ref.mounted || shouldStop) {
        _runningLoop = false;
        if (manual) _isManualScan = false;
        if (ref.mounted) {
          state = state.copyWith(
            isScanning: false,
            isManualScan: false,
            isPaused: shouldStop,
            estimatedRemaining: () => null,
          );
        }
        return;
      }

      if (node.position.isGameOver) continue;
      final already = state.evalsByMoveIndex.get(i);
      if (already != null && already.depth >= targetDepth) continue;
      final nodeEval = node.eval;
      if (nodeEval != null && nodeEval.depth >= targetDepth) continue;

      final result = await _evaluateSingle(
        initialPosition: initialPosition,
        steps: steps.toIList(),
        generation: gen,
        manual: manual,
        targetDepth: targetDepth,
        maxTimePerPly: maxTimePerPly,
      );

      if (gen != _generation || !ref.mounted) {
        _runningLoop = false;
        return;
      }

      completedNew++;
      remaining = (remaining - 1).clamp(0, mainline.length);
      final avgMsPerPly = completedNew > 0
          ? stopwatch.elapsedMilliseconds / completedNew
          : initialMsPerPly.toDouble();
      final eta = remaining > 0 ? Duration(milliseconds: (remaining * avgMsPerPly).round()) : null;

      if (result != null) {
        final nextMap = state.evalsByMoveIndex.add(i, result);
        state = state.copyWith(
          evalsByMoveIndex: nextMap,
          scannedCount: (state.scannedCount + 1).clamp(0, mainline.length),
          estimatedRemaining: () => eta,
        );
      } else {
        state = state.copyWith(
          scannedCount: (state.scannedCount + 1).clamp(0, mainline.length),
          estimatedRemaining: () => eta,
        );
      }
    }

    _runningLoop = false;
    _isManualScan = false;
    if (gen == _generation && ref.mounted) {
      state = state.copyWith(
        isScanning: false,
        isManualScan: false,
        isPaused: false,
        scannedCount: mainline.length,
        totalCount: mainline.length,
        estimatedRemaining: () => null,
      );
    }
  }

  Future<LocalEval?> _evaluateSingle({
    required Position initialPosition,
    required IList<Step> steps,
    required int generation,
    required bool manual,
    required int targetDepth,
    required Duration maxTimePerPly,
  }) {
    _cancelActiveSearch();
    _evaluatorSubscription ??= ref.listen(positionEvaluatorProvider(context), (_, _) {});
    final evaluator = ref.read(positionEvaluatorProvider(context).notifier);
    final budget = ref.read(engineBudgetProvider);
    final evalPrefs = ref.read(engineEvaluationPreferencesProvider);

    final work = EvalWork(
      id: context.id,
      variant: context.variant,
      threads: budget.analysisThreads(evalPrefs.numEngineCores),
      path: null,
      searchTime: maxTimePerPly,
      multiPv: 1,
      threatMode: false,
      initialPosition: initialPosition,
      steps: steps,
    );

    final completer = Completer<LocalEval?>();
    LocalEval? bestSoFar;

    void finish(LocalEval? eval) {
      _safetyTimer?.cancel();
      _safetyTimer = null;
      _evalSub?.cancel();
      _evalSub = null;
      if (!completer.isCompleted) completer.complete(eval);
    }

    bool shouldAbort() => manual ? _isPracticeActive : _shouldPauseForBackground;

    _safetyTimer = Timer(maxTimePerPly + const Duration(milliseconds: 500), () {
      if (generation == _generation && !shouldAbort()) {
        evaluator.stop();
      }
      finish(bestSoFar);
    });

    try {
      _evalSub = evaluator
          .evaluate(work)
          .listen(
            (event) {
              if (generation != _generation || shouldAbort()) {
                finish(null);
                return;
              }
              final eval = event.$2;
              bestSoFar = eval;
              if (eval.depth >= targetDepth) {
                evaluator.stop();
                finish(eval);
              }
            },
            onError: (Object e, StackTrace st) {
              _logger.warning('Local chart scan error', e, st);
              finish(bestSoFar);
            },
            onDone: () => finish(bestSoFar),
          );
    } catch (e, st) {
      _logger.warning('Failed to start local chart scan', e, st);
      finish(bestSoFar);
    }

    return completer.future;
  }

  void _cancelActiveSearch() {
    _safetyTimer?.cancel();
    _safetyTimer = null;
    _evalSub?.cancel();
    _evalSub = null;
  }

  void _cleanup() {
    _generation++;
    _runningLoop = false;
    _summaryVisible = false;
    _isManualScan = false;
    _cancelActiveSearch();
    _evaluatorSubscription?.close();
    _evaluatorSubscription = null;
  }
}
