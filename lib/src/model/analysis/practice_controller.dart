import 'dart:async';
import 'dart:math' as math;

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/engine/work.dart';
import 'package:logging/logging.dart';

part 'practice_controller.freezed.dart';

final _logger = Logger('PracticeController');

/// Winning-chance difference threshold matching `RetroController` (Lichess-style tolerance).
const double kPracticeCorrectMovePovDiffThreshold = -0.04;

/// Minimum depth required to accept a move, reuse a baseline, or show a hint without searching.
const int kPracticeMinActionDepth = minDepth;

/// Target depth for single-PV evaluations, pondering, and judging user moves.
const int kPracticeEvalDepthThreshold = kDebugMode ? 12 : 16;

/// If evaluating a user move takes longer than this, accept a shallower depth threshold.
const Duration kPracticeLowerDepthThresholdTime = Duration(seconds: 3);

/// Max time per single-PV search (baseline, move check, or ponder).
const Duration kPracticeEvalSearchTime = Duration(seconds: 4);

/// Max time for a fallback reply search when no cached/pondered/PV reply is available.
const Duration kPracticeReplySearchTime = Duration(milliseconds: 1200);

/// Minimum pause showing "Good move" or the "See best move" arrow before the computer replies.
const Duration kPracticeReplyMinDelay = Duration(seconds: 1);

/// Brief pause showing an incorrect move on the board before reverting it.
const Duration kPracticeRevertDelay = Duration(milliseconds: 450);

enum PracticePhase() {
  waitingForUser,
  computingBestMove,
  evaluatingUserMove,
  computerThinking,
  gameOver,
}

enum PracticeFeedback() {
  none,
  good,
  incorrect,
  sawBestMove,
}

enum _PendingAction() {
  hint,
  seeBestMove,
}

/// Callbacks connecting [PracticeController] to the hosting analysis controller (Game, Study, or
/// Broadcast).
class const PracticeSessionCallbacks({
  required final void Function(Move move) playMove,
  required final void Function() undoLastMove,
  required final Position? Function() getCurrentPosition,
  required final UciPath Function() getCurrentPath,
  required final ClientEval? Function() getCurrentNodeEval,
  required final void Function() onExit,
});

/// State for inline "Practice with computer" mode inside Analysis, Study, or Broadcast screens.
@freezed
sealed class const PracticeState._() with _$PracticeState {
  const factory({
    @Default(false) bool isActive,
    Side? userSide,
    @Default(PracticePhase.waitingForUser) PracticePhase phase,
    @Default(PracticeFeedback.none) PracticeFeedback feedback,

    /// Once the user taps "Get a hint", the link changes to "See best move" for this turn.
    @Default(false) bool hintUsed,

    /// Piece origin square highlighted with a green circle after tapping "Get a hint".
    Square? hintSquare,

    /// Green arrow from origin to destination shown after tapping "See best move".
    Move? bestMoveArrow,

    /// Move label shown when the user tapped "See best move".
    String? bestMoveSan,

    /// Evaluation of the position before the user plays their move.
    ClientEval? baselineEval,

    /// Path of the position where the user is currently expected to play.
    UciPath? userTurnPath,

    /// Game outcome when [phase] is [PracticePhase.gameOver].
    Outcome? outcome,
  }) = _PracticeState;

  /// Whether the user can currently play a move on the board.
  bool get canUserMove =>
      phase == PracticePhase.waitingForUser || phase == PracticePhase.computingBestMove;

  /// Whether the engine is actively computing (hint, move verdict, or computer reply).
  bool get isBusy =>
      phase == PracticePhase.computingBestMove ||
      phase == PracticePhase.evaluatingUserMove ||
      phase == PracticePhase.computerThinking;
}

/// Per-[EvaluationContext] controller managing inline "Practice with computer" sessions across
/// Analysis, Study, and Broadcast screens.
///
/// Always searches with `multiPv: 1` and caches evaluations by FEN for the session so hints,
/// exact best moves, repeated mistakes, pondered replies, and next-turn lookahead are as fast as
/// possible.
final practiceControllerProvider = NotifierProvider.autoDispose
    .family<PracticeController, PracticeState, EvaluationContext>(
      PracticeController.new,
      name: 'PracticeControllerProvider',
    );

class PracticeController(final EvaluationContext context) extends Notifier<PracticeState> {
  PracticeSessionCallbacks? _callbacks;
  ProviderSubscription<EngineEvaluationState>? _evaluatorSubscription;
  StreamSubscription<EvalResult>? _evalSub;
  Timer? _revertTimer;
  Timer? _replyTimer;
  Timer? _safetyTimer;
  Completer<LocalEval?>? _activeEvalCompleter;
  String? _activeSearchFen;

  /// Per-session cache of evaluations keyed by full position FEN.
  final Map<String, ClientEval> _evalCache = {};

  int _generation = 0;
  _PendingAction? _pendingAction;
  Position? _userTurnPosition;

  @override
  PracticeState build() {
    ref.onDispose(_cleanup);
    return const PracticeState();
  }

  PositionEvaluator get _evaluator {
    _evaluatorSubscription ??= ref.listen(positionEvaluatorProvider(context), (_, _) {});
    return ref.read(positionEvaluatorProvider(context).notifier);
  }

  /// Starts a new practice session from the current board position.
  void start(PracticeSessionCallbacks callbacks) {
    _cancelAsync();
    _evalCache.clear();
    _callbacks = callbacks;

    final position = callbacks.getCurrentPosition();
    if (position == null) return;

    if (position.isGameOver) {
      state = PracticeState(
        isActive: true,
        userSide: position.turn,
        phase: .gameOver,
        outcome: position.outcome,
        userTurnPath: callbacks.getCurrentPath(),
      );
      return;
    }

    _userTurnPosition = position;
    final savedEval = callbacks.getCurrentNodeEval();
    final usableSavedEval =
        savedEval != null &&
            savedEval.position.fen == position.fen &&
            savedEval.depth >= kPracticeMinActionDepth
        ? savedEval
        : null;
    if (usableSavedEval != null) {
      _cacheEval(usableSavedEval);
    }

    state = PracticeState(
      isActive: true,
      userSide: position.turn,
      phase: .waitingForUser,
      feedback: .none,
      baselineEval: usableSavedEval,
      userTurnPath: callbacks.getCurrentPath(),
    );

    unawaited(_warmAndPonder(position, _generation));
  }

  /// Ends the practice session and resumes normal engine analysis.
  void stop() {
    final onExit = _callbacks?.onExit;
    _cleanup();
    state = const PracticeState();
    onExit?.call();
  }

  /// Handles tapping "Get a hint" — circles the best move's piece origin without drawing an arrow.
  void requestHint() {
    if (!state.isActive || state.hintUsed || !state.canUserMove) return;
    final position = _userTurnPosition ?? _callbacks?.getCurrentPosition();
    if (position == null) return;

    final bestMove = _parseBestMove(position, _baselineFor(position));
    if (bestMove != null) {
      _applyHint(bestMove);
      return;
    }

    _pendingAction = .hint;
    state = state.copyWith(phase: .computingBestMove);
    if (_activeSearchFen != position.fen) {
      unawaited(_warmAndPonder(position, _generation));
    }
  }

  /// Handles tapping "See best move" — plays the best move, draws a green arrow from origin to
  /// destination, then lets the computer reply after a brief pause.
  void seeBestMove() {
    if (!state.isActive || !state.hintUsed || !state.canUserMove) return;
    final position = _userTurnPosition ?? _callbacks?.getCurrentPosition();
    if (position == null) return;

    final bestMove = _parseBestMove(position, _baselineFor(position));
    if (bestMove != null) {
      _executeSeeBestMove(position, bestMove);
      return;
    }

    _pendingAction = .seeBestMove;
    state = state.copyWith(phase: .computingBestMove);
    if (_activeSearchFen != position.fen) {
      unawaited(_warmAndPonder(position, _generation));
    }
  }

  /// Handles a user move attempted on the board during practice mode.
  Future<void> onUserMove(Move move) async {
    final callbacks = _callbacks;
    if (!state.isActive || !state.canUserMove || callbacks == null) return;

    final userPosition = _userTurnPosition ?? callbacks.getCurrentPosition();
    if (userPosition == null) return;

    final legalMove = _normalizeIfLegal(userPosition, move);
    if (legalMove == null) return;

    // Cancel any active warm/ponder search since the user played a move.
    final gen = ++_generation;
    _cancelActiveSearch();
    _pendingAction = null;

    final userSide = state.userSide ?? userPosition.turn;
    final newPosition = userPosition.playUnchecked(legalMove);

    // Show the user's move immediately on the board.
    callbacks.playMove(legalMove);
    final newPath = callbacks.getCurrentPath();

    // Delivering checkmate is always a good move and ends practice.
    if (newPosition.isCheckmate) {
      state = state.copyWith(
        phase: .gameOver,
        feedback: .good,
        hintUsed: false,
        hintSquare: null,
        bestMoveArrow: null,
        bestMoveSan: null,
        outcome: newPosition.outcome,
      );
      return;
    }

    // Reuse any cached baseline at depth >= kPracticeMinActionDepth without re-searching.
    final baseline = _baselineFor(userPosition);
    if (baseline != null && _isExactBestMove(userPosition, legalMove, baseline)) {
      final knownReply = _knownReplyForMove(userPosition, legalMove, baseline, newPosition);
      _acceptUserMove(newPosition, newPath, gen, knownReply: knownReply);
      return;
    }

    // Check if the resulting position is already cached (e.g. pondered or repeated wrong move).
    final cachedNewEval = _cachedEvalFor(newPosition);
    if (baseline != null && cachedNewEval != null) {
      final diff = Eval.winningChancesPovDiff(userSide, cachedNewEval, baseline);
      if (diff > kPracticeCorrectMovePovDiffThreshold) {
        _acceptUserMove(
          newPosition,
          newPath,
          gen,
          knownReply: _parseBestMove(newPosition, cachedNewEval),
        );
      } else {
        _rejectUserMove(gen, waitBeforeRevert: true);
      }
      return;
    }

    state = state.copyWith(phase: .evaluatingUserMove);

    // Only compute the baseline if we had no usable eval (depth < kPracticeMinActionDepth).
    var resolvedBaseline = baseline;
    if (resolvedBaseline == null) {
      final computedBaseline = await _evaluatePosition(
        userPosition,
        targetDepth: kPracticeEvalDepthThreshold,
        lowerDepthAfter: kPracticeLowerDepthThresholdTime,
        searchTime: kPracticeEvalSearchTime,
        generation: gen,
      );
      if (gen != _generation || !ref.mounted) return;
      if (computedBaseline != null) {
        _cacheEval(computedBaseline);
        resolvedBaseline = computedBaseline;
        state = state.copyWith(baselineEval: computedBaseline);
      }

      if (resolvedBaseline != null && _isExactBestMove(userPosition, legalMove, resolvedBaseline)) {
        final knownReply = _knownReplyForMove(
          userPosition,
          legalMove,
          resolvedBaseline,
          newPosition,
        );
        _acceptUserMove(newPosition, newPath, gen, knownReply: knownReply);
        return;
      }
    }

    // Evaluate the user's alternative move once with multiPv: 1 and reuse its bestMove as reply.
    final ClientEval? newEval;
    if (newPosition.isGameOver) {
      newEval = LocalEval(
        position: newPosition,
        depth: kPracticeEvalDepthThreshold,
        nodes: 0,
        pvs: const IListConst([]),
        millis: 1,
        searchTime: Duration.zero,
        threatMode: false,
        cp: 0,
      );
    } else if (cachedNewEval != null) {
      newEval = cachedNewEval;
    } else {
      newEval = await _evaluatePosition(
        newPosition,
        targetDepth: kPracticeEvalDepthThreshold,
        lowerDepthAfter: kPracticeLowerDepthThresholdTime,
        searchTime: kPracticeEvalSearchTime,
        generation: gen,
      );
      if (gen != _generation || !ref.mounted) return;
      if (newEval != null) {
        _cacheEval(newEval);
      }
    }

    if (resolvedBaseline == null || newEval == null) {
      _acceptUserMove(newPosition, newPath, gen, knownReply: _parseBestMove(newPosition, newEval));
      return;
    }

    final diff = Eval.winningChancesPovDiff(userSide, newEval, resolvedBaseline);
    if (diff > kPracticeCorrectMovePovDiffThreshold) {
      _acceptUserMove(newPosition, newPath, gen, knownReply: _parseBestMove(newPosition, newEval));
    } else {
      _rejectUserMove(gen, waitBeforeRevert: false);
    }
  }

  /// Called when the user navigates backward during practice mode.
  void onNavigateBack(VoidCallback navigateBack) {
    if (!state.isActive) {
      navigateBack();
      return;
    }

    final callbacks = _callbacks;
    if (callbacks == null) return;

    final gen = ++_generation;
    _cancelAsync();

    navigateBack();

    final newPosition = callbacks.getCurrentPosition();
    if (newPosition == null) return;

    _userTurnPosition = newPosition;

    if (newPosition.isGameOver) {
      state = state.copyWith(
        userSide: newPosition.turn,
        phase: .gameOver,
        feedback: .none,
        hintUsed: false,
        hintSquare: null,
        bestMoveArrow: null,
        bestMoveSan: null,
        baselineEval: null,
        userTurnPath: callbacks.getCurrentPath(),
        outcome: newPosition.outcome,
      );
      return;
    }

    final cachedBaseline = _cachedEvalFor(newPosition);
    state = state.copyWith(
      userSide: newPosition.turn,
      phase: .waitingForUser,
      feedback: .none,
      hintUsed: false,
      hintSquare: null,
      bestMoveArrow: null,
      bestMoveSan: null,
      baselineEval: cachedBaseline,
      userTurnPath: callbacks.getCurrentPath(),
      outcome: null,
    );

    unawaited(_warmAndPonder(newPosition, gen));
  }

  /// Evaluates [position] with `multiPv: 1` (if not already cached at target depth), then
  /// immediately ponders the opponent's reply to the best move while the user is thinking.
  Future<void> _warmAndPonder(Position position, int gen) async {
    var baseline = _cachedEvalFor(position);
    if (baseline != null &&
        (state.baselineEval == null ||
            state.baselineEval!.position.fen != position.fen ||
            baseline.depth >= state.baselineEval!.depth)) {
      state = state.copyWith(baselineEval: baseline);
      _fulfillPendingActionIfReady(position, baseline);
    }

    if (baseline == null || baseline.depth < kPracticeEvalDepthThreshold) {
      final result = await _evaluatePosition(
        position,
        targetDepth: kPracticeEvalDepthThreshold,
        lowerDepthAfter: kPracticeLowerDepthThresholdTime,
        searchTime: kPracticeEvalSearchTime,
        generation: gen,
        onIntermediate: (eval) {
          if (gen != _generation || !ref.mounted) return;
          _cacheEval(eval);
          final current = state.baselineEval;
          if (current == null ||
              current.position.fen != eval.position.fen ||
              eval.depth >= current.depth) {
            state = state.copyWith(baselineEval: eval);
          }
          _fulfillPendingActionIfReady(position, eval);
        },
      );

      if (gen != _generation || !ref.mounted) return;
      if (result != null) {
        _cacheEval(result);
        baseline = result;
        state = state.copyWith(baselineEval: result);
        _fulfillPendingActionIfReady(position, result);
      }

      if (_pendingAction != null && state.phase == .computingBestMove) {
        _pendingAction = null;
        state = state.copyWith(phase: .waitingForUser);
      }
    }

    // Once we have the best move for this position, immediately ponder the opponent's reply so
    // it is cached when the user plays the best move or taps "See best move".
    if (gen != _generation || !ref.mounted || !state.isActive || !state.canUserMove) return;
    final bestMove = _parseBestMove(position, baseline);
    if (bestMove == null) return;

    final afterBest = position.playUnchecked(bestMove);
    if (afterBest.isGameOver) return;

    final cachedReply = _cachedEvalFor(afterBest);
    if (cachedReply != null && cachedReply.depth >= kPracticeEvalDepthThreshold) return;

    final ponderResult = await _evaluatePosition(
      afterBest,
      targetDepth: kPracticeEvalDepthThreshold,
      lowerDepthAfter: kPracticeLowerDepthThresholdTime,
      searchTime: kPracticeEvalSearchTime,
      generation: gen,
      onIntermediate: (eval) {
        if (gen != _generation || !ref.mounted) return;
        _cacheEval(eval);
      },
    );
    if (gen != _generation || !ref.mounted) return;
    if (ponderResult != null) {
      _cacheEval(ponderResult);
    }
  }

  /// Warms the next user position silently in the background during the 1s "Good move" pause.
  Future<void> _warmNextUserPosition(Position position, int gen) async {
    final existing = _cachedEvalFor(position);
    if (existing != null && existing.depth >= kPracticeEvalDepthThreshold) return;

    final result = await _evaluatePosition(
      position,
      targetDepth: kPracticeEvalDepthThreshold,
      lowerDepthAfter: kPracticeLowerDepthThresholdTime,
      searchTime: kPracticeEvalSearchTime,
      generation: gen,
      onIntermediate: (eval) {
        if (gen != _generation || !ref.mounted) return;
        _cacheEval(eval);
        if (state.phase == .waitingForUser && _userTurnPosition?.fen == position.fen) {
          final current = state.baselineEval;
          if (current == null ||
              current.position.fen != eval.position.fen ||
              eval.depth >= current.depth) {
            state = state.copyWith(baselineEval: eval);
          }
          _fulfillPendingActionIfReady(position, eval);
        }
      },
    );

    if (gen != _generation || !ref.mounted) return;
    if (result != null) {
      _cacheEval(result);
      if (state.phase == .waitingForUser && _userTurnPosition?.fen == position.fen) {
        state = state.copyWith(baselineEval: result);
        _fulfillPendingActionIfReady(position, result);
      }
    }
  }

  void _fulfillPendingActionIfReady(Position position, ClientEval eval) {
    final pending = _pendingAction;
    if (pending == null || eval.depth < kPracticeMinActionDepth) return;
    final bestMove = _parseBestMove(position, eval);
    if (bestMove == null) return;

    _pendingAction = null;
    switch (pending) {
      case .hint:
        _applyHint(bestMove);
      case .seeBestMove:
        _executeSeeBestMove(position, bestMove);
    }
  }

  void _applyHint(Move bestMove) {
    state = state.copyWith(
      phase: .waitingForUser,
      hintUsed: true,
      hintSquare: bestMove is NormalMove ? bestMove.from : null,
      bestMoveArrow: null,
    );
  }

  void _executeSeeBestMove(Position position, Move bestMove) {
    final callbacks = _callbacks;
    if (callbacks == null) return;

    final gen = ++_generation;
    _cancelActiveSearch();
    _pendingAction = null;

    final baseline = _baselineFor(position);
    final san = position.makeSan(bestMove).$2;
    callbacks.playMove(bestMove);
    final newPosition = position.playUnchecked(bestMove);
    final newPath = callbacks.getCurrentPath();

    if (newPosition.isGameOver) {
      state = state.copyWith(
        phase: .gameOver,
        feedback: .sawBestMove,
        hintUsed: false,
        hintSquare: null,
        bestMoveArrow: bestMove,
        bestMoveSan: san,
        outcome: newPosition.outcome,
      );
      return;
    }

    final knownReply = _knownReplyForMove(position, bestMove, baseline, newPosition);
    state = state.copyWith(
      phase: .computerThinking,
      feedback: .sawBestMove,
      hintUsed: false,
      hintSquare: null,
      bestMoveArrow: bestMove,
      bestMoveSan: san,
    );

    unawaited(
      _scheduleComputerReply(
        newPosition,
        newPath,
        gen,
        keepGoodBanner: false,
        knownReply: knownReply,
      ),
    );
  }

  void _acceptUserMove(Position newPosition, UciPath newPath, int gen, {Move? knownReply}) {
    if (newPosition.isGameOver) {
      state = state.copyWith(
        phase: .gameOver,
        feedback: .good,
        hintUsed: false,
        hintSquare: null,
        bestMoveArrow: null,
        bestMoveSan: null,
        outcome: newPosition.outcome,
      );
      return;
    }

    state = state.copyWith(
      phase: .computerThinking,
      feedback: .good,
      hintUsed: false,
      hintSquare: null,
      bestMoveArrow: null,
      bestMoveSan: null,
    );

    unawaited(
      _scheduleComputerReply(
        newPosition,
        newPath,
        gen,
        keepGoodBanner: true,
        knownReply: knownReply,
      ),
    );
  }

  void _rejectUserMove(int gen, {required bool waitBeforeRevert}) {
    // Keep hintUsed and hintSquare intact so the user still has to use "See best move" if they
    // already tapped "Get a hint".
    state = state.copyWith(feedback: .incorrect);

    void doRevert() {
      if (gen != _generation || !ref.mounted) return;
      _callbacks?.undoLastMove();
      state = state.copyWith(phase: .waitingForUser);
    }

    if (waitBeforeRevert) {
      _revertTimer?.cancel();
      _revertTimer = Timer(kPracticeRevertDelay, doRevert);
    } else {
      doRevert();
    }
  }

  Future<void> _scheduleComputerReply(
    Position position,
    UciPath path,
    int gen, {
    required bool keepGoodBanner,
    Move? knownReply,
  }) async {
    final startedAt = DateTime.now();

    Move? replyMove = knownReply;
    if (replyMove != null) {
      // Reply is already known (pondered, PV[1], or from the move-check eval). Warm the next user
      // position during the 1s visual pause so the next hint is ready right away.
      final afterReply = position.playUnchecked(replyMove);
      if (!afterReply.isGameOver) {
        unawaited(_warmNextUserPosition(afterReply, gen));
      }
    } else {
      final replyEval = await _evaluatePosition(
        position,
        targetDepth: kPracticeEvalDepthThreshold,
        lowerDepthAfter: const Duration(milliseconds: 900),
        searchTime: kPracticeReplySearchTime,
        generation: gen,
      );
      if (gen != _generation || !ref.mounted) return;
      if (replyEval != null) {
        _cacheEval(replyEval);
      }
      replyMove = _parseBestMove(position, replyEval) ?? _fallbackLegalMove(position);
    }

    final elapsed = DateTime.now().difference(startedAt);
    final remaining = kPracticeReplyMinDelay - elapsed;
    if (remaining > Duration.zero) {
      final delayCompleter = Completer<void>();
      _replyTimer?.cancel();
      _replyTimer = Timer(remaining, () {
        if (!delayCompleter.isCompleted) delayCompleter.complete();
      });
      await delayCompleter.future;
      if (gen != _generation || !ref.mounted) return;
    }

    final callbacks = _callbacks;
    if (callbacks == null) return;

    if (replyMove == null) {
      state = state.copyWith(phase: .gameOver, outcome: position.outcome);
      return;
    }

    callbacks.playMove(replyMove);
    final afterReply = position.playUnchecked(replyMove);
    final afterReplyPath = callbacks.getCurrentPath();
    _userTurnPosition = afterReply;

    if (afterReply.isGameOver) {
      _cancelActiveSearch();
      state = state.copyWith(
        phase: .gameOver,
        feedback: keepGoodBanner ? .good : .none,
        hintUsed: false,
        hintSquare: null,
        bestMoveArrow: null,
        bestMoveSan: null,
        baselineEval: null,
        userTurnPath: afterReplyPath,
        outcome: afterReply.outcome,
      );
      return;
    }

    final preWarmed = _cachedEvalFor(afterReply);
    state = state.copyWith(
      phase: .waitingForUser,
      feedback: keepGoodBanner ? .good : .none,
      hintUsed: false,
      hintSquare: null,
      bestMoveArrow: null,
      bestMoveSan: null,
      baselineEval: preWarmed,
      userTurnPath: afterReplyPath,
    );

    // Keep an already-running warm search for this position alive rather than restarting it.
    if (_activeSearchFen != afterReply.fen) {
      unawaited(_warmAndPonder(afterReply, gen));
    }
  }

  Future<LocalEval?> _evaluatePosition(
    Position position, {
    required int targetDepth,
    required Duration lowerDepthAfter,
    required Duration searchTime,
    required int generation,
    void Function(LocalEval eval)? onIntermediate,
  }) {
    _cancelActiveSearch();
    _activeSearchFen = position.fen;

    final budget = ref.read(engineBudgetProvider);
    final evalPrefs = ref.read(engineEvaluationPreferencesProvider);
    final evaluator = _evaluator;

    final work = EvalWork(
      id: context.id,
      variant: context.variant,
      threads: budget.analysisThreads(evalPrefs.numEngineCores),
      path: null,
      searchTime: searchTime,
      multiPv: 1,
      threatMode: false,
      initialPosition: position,
      steps: const IListConst([]),
    );

    final completer = Completer<LocalEval?>();
    _activeEvalCompleter = completer;
    LocalEval? bestSoFar;
    final startedAt = DateTime.now();

    void finish(LocalEval? result) {
      _safetyTimer?.cancel();
      _safetyTimer = null;
      _evalSub?.cancel();
      _evalSub = null;
      if (identical(_activeEvalCompleter, completer)) {
        _activeEvalCompleter = null;
        _activeSearchFen = null;
      }
      if (!completer.isCompleted) {
        completer.complete(result);
      }
    }

    _safetyTimer = Timer(searchTime + const Duration(milliseconds: 500), () {
      if (generation == _generation) {
        evaluator.stop();
      }
      finish(bestSoFar);
    });

    try {
      _evalSub = evaluator
          .evaluate(work)
          .listen(
            (result) {
              if (generation != _generation) {
                finish(null);
                return;
              }
              final eval = result.$2;
              bestSoFar = eval;
              onIntermediate?.call(eval);

              final elapsed = DateTime.now().difference(startedAt);
              final reachedTarget = eval.depth >= targetDepth;
              final reachedFallback =
                  eval.depth >= math.max(kPracticeMinActionDepth, targetDepth - 4) &&
                  elapsed >= lowerDepthAfter;

              if (reachedTarget || reachedFallback) {
                evaluator.stop();
                finish(eval);
              }
            },
            onError: (Object error, StackTrace stackTrace) {
              _logger.warning('Practice eval failed', error, stackTrace);
              finish(bestSoFar);
            },
            onDone: () => finish(bestSoFar),
          );
    } catch (e, st) {
      _logger.warning('Failed to start practice evaluation', e, st);
      finish(bestSoFar);
    }

    return completer.future;
  }

  void _cacheEval(ClientEval eval) {
    final fen = eval.position.fen;
    final existing = _evalCache[fen];
    if (existing == null || eval.depth >= existing.depth) {
      _evalCache[fen] = eval;
    }
  }

  ClientEval? _cachedEvalFor(Position position) {
    final eval = _evalCache[position.fen];
    if (eval == null || eval.depth < kPracticeMinActionDepth) return null;
    return eval;
  }

  ClientEval? _baselineFor(Position position) {
    final cached = _cachedEvalFor(position);
    final current = state.baselineEval;
    if (current != null &&
        current.position.fen == position.fen &&
        current.depth >= kPracticeMinActionDepth &&
        (cached == null || current.depth >= cached.depth)) {
      return current;
    }
    return cached;
  }

  bool _isExactBestMove(Position position, Move move, ClientEval baseline) {
    final bestMove = _parseBestMove(position, baseline);
    if (bestMove == null) return false;
    final normalizedUci = position.normalizeMove(move).uci;
    return bestMove.uci == normalizedUci || bestMove.uci == move.uci;
  }

  /// Resolves the computer's reply for [move] from the ponder cache first, then from the second
  /// move of [baseline]'s principal variation.
  Move? _knownReplyForMove(
    Position beforeMove,
    Move move,
    ClientEval? baseline,
    Position afterMove,
  ) {
    final pondered = _cachedEvalFor(afterMove);
    final ponderedMove = _parseBestMove(afterMove, pondered);
    if (ponderedMove != null) return ponderedMove;

    if (baseline != null && _isExactBestMove(beforeMove, move, baseline)) {
      final pvMoves = baseline.pvs.firstOrNull?.moves;
      if (pvMoves != null && pvMoves.length >= 2) {
        final pvReply = _parseUciMove(afterMove, pvMoves[1]);
        if (pvReply != null) return pvReply;
      }
    }
    return null;
  }

  Move? _parseBestMove(Position position, ClientEval? eval) {
    final uci = eval?.pvs.firstOrNull?.moves.firstOrNull;
    if (uci == null) return null;
    return _parseUciMove(position, uci);
  }

  Move? _parseUciMove(Position position, UCIMove uci) {
    final parsed = Move.parse(uci);
    if (parsed == null) return null;
    return _normalizeIfLegal(position, parsed);
  }

  Move? _normalizeIfLegal(Position position, Move move) {
    if (position.isLegal(move)) return move;
    final normalized = position.normalizeMove(move);
    if (position.isLegal(normalized)) return normalized;
    return null;
  }

  Move? _fallbackLegalMove(Position position) {
    for (final entry in position.legalMoves.entries) {
      final to = entry.value.squares.firstOrNull;
      if (to != null) {
        return NormalMove(from: entry.key, to: to);
      }
    }
    return null;
  }

  void _cancelActiveSearch() {
    _safetyTimer?.cancel();
    _safetyTimer = null;
    _evalSub?.cancel();
    _evalSub = null;
    _activeSearchFen = null;
    final completer = _activeEvalCompleter;
    _activeEvalCompleter = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete(null);
    }
  }

  void _cancelAsync() {
    _revertTimer?.cancel();
    _revertTimer = null;
    _replyTimer?.cancel();
    _replyTimer = null;
    _pendingAction = null;
    _cancelActiveSearch();
  }

  void _cleanup() {
    _generation++;
    _cancelAsync();
    _evalCache.clear();
    _evaluatorSubscription?.close();
    _evaluatorSubscription = null;
    _callbacks = null;
    _userTurnPosition = null;
  }
}
