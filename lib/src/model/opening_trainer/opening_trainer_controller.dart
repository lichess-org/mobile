import 'dart:async';
import 'dart:math' as math;

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/practice_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/opening_book.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/engine/work.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer_repository.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_models.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_progress.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';

final _logger = Logger('OpeningTrainerController');

const _kOpponentBookDelay = Duration(milliseconds: 450);
const _kExplorerTimeout = Duration(milliseconds: 1500);
const _kExplorerSpeeds = ISetConst({Speed.blitz, Speed.rapid, Speed.classical});
const _kExplorerRatings = ISetConst({1600, 1800, 2000, 2200});

enum _PendingAction() {
  hint,
  seeBestMove,
}

/// Callbacks connecting [OpeningTrainerController] to the hosting `AnalysisController`.
class const OpeningTrainerCallbacks({
  required final void Function(Move move) playMove,
  required final void Function(UciPath path) jumpToPath,
  required final Position? Function() getCurrentPosition,
  required final UciPath Function() getCurrentPath,
  required final IList<Move> Function(UciPath path) getMovesOnPath,
  required final ClientEval? Function() getCurrentNodeEval,
  required final void Function() onRequestEval,
  required final void Function() onExit,
});

/// State for inline Opening Trainer mode inside `AnalysisScreen`.
@immutable
class const OpeningTrainerState({
  final bool isActive = false,
  final bool showEngineSpoilers = false,
  final OpeningLine? line,
  final IList<Move> bookMoves = const IListConst([]),
  final Side userSide = Side.white,
  final OpeningTrainerSideChoice sideChoice = .auto,
  final OpeningExplorerSource explorerSource = .off,
  final OpeningTrainerPhase phase = .inBook,
  final OpeningTrainerFeedback feedback = .none,
  final int currentPly = 0,
  final bool inBook = true,
  final bool hintUsed = false,
  final Square? hintSquare,
  final Move? bestMoveArrow,
  final String? bestMoveSan,
  final int totalUserBookPlies = 0,
  final int cleanBookPlies = 0,
  final int mistakes = 0,
  final OpeningBookSummary? bookSummary,
  final ClientEval? baselineEval,
  final Outcome? outcome,
  final Position? currentPosition,
}) {
  int get totalBookPlies => bookMoves.length;
  bool get isUserTurn => currentPosition?.turn == userSide;
  bool get canUserMove =>
      isActive &&
      (phase == .inBook || phase == .outOfBook) &&
      isUserTurn &&
      currentPosition != null &&
      !currentPosition!.isGameOver;

  bool get isBusy =>
      isActive &&
      (phase == .evaluatingUserMove || phase == .computerThinking || phase == .computingBestMove);

  /// Minimum ply that [OpeningTrainerController.takeBack] will step back to so the user lands on
  /// their own turn (ply 0 for White, ply 1 for Black).
  int get minTakeBackPly => userSide == Side.white ? 0 : 1;

  bool get canTakeBack => isActive && !isBusy && currentPly > minTakeBackPly;

  OpeningTrainerState copyWith({
    bool? isActive,
    bool? showEngineSpoilers,
    Object? line = _sentinel,
    IList<Move>? bookMoves,
    Side? userSide,
    OpeningTrainerSideChoice? sideChoice,
    OpeningExplorerSource? explorerSource,
    OpeningTrainerPhase? phase,
    OpeningTrainerFeedback? feedback,
    int? currentPly,
    bool? inBook,
    bool? hintUsed,
    Object? hintSquare = _sentinel,
    Object? bestMoveArrow = _sentinel,
    Object? bestMoveSan = _sentinel,
    int? totalUserBookPlies,
    int? cleanBookPlies,
    int? mistakes,
    Object? bookSummary = _sentinel,
    Object? baselineEval = _sentinel,
    Object? outcome = _sentinel,
    Object? currentPosition = _sentinel,
  }) {
    return OpeningTrainerState(
      isActive: isActive ?? this.isActive,
      showEngineSpoilers: showEngineSpoilers ?? this.showEngineSpoilers,
      line: identical(line, _sentinel) ? this.line : line as OpeningLine?,
      bookMoves: bookMoves ?? this.bookMoves,
      userSide: userSide ?? this.userSide,
      sideChoice: sideChoice ?? this.sideChoice,
      explorerSource: explorerSource ?? this.explorerSource,
      phase: phase ?? this.phase,
      feedback: feedback ?? this.feedback,
      currentPly: currentPly ?? this.currentPly,
      inBook: inBook ?? this.inBook,
      hintUsed: hintUsed ?? this.hintUsed,
      hintSquare: identical(hintSquare, _sentinel) ? this.hintSquare : hintSquare as Square?,
      bestMoveArrow: identical(bestMoveArrow, _sentinel)
          ? this.bestMoveArrow
          : bestMoveArrow as Move?,
      bestMoveSan: identical(bestMoveSan, _sentinel) ? this.bestMoveSan : bestMoveSan as String?,
      totalUserBookPlies: totalUserBookPlies ?? this.totalUserBookPlies,
      cleanBookPlies: cleanBookPlies ?? this.cleanBookPlies,
      mistakes: mistakes ?? this.mistakes,
      bookSummary: identical(bookSummary, _sentinel)
          ? this.bookSummary
          : bookSummary as OpeningBookSummary?,
      baselineEval: identical(baselineEval, _sentinel)
          ? this.baselineEval
          : baselineEval as ClientEval?,
      outcome: identical(outcome, _sentinel) ? this.outcome : outcome as Outcome?,
      currentPosition: identical(currentPosition, _sentinel)
          ? this.currentPosition
          : currentPosition as Position?,
    );
  }
}

const Object _sentinel = Object();

/// Per-[EvaluationContext] controller managing inline hybrid opening training sessions inside
/// `AnalysisScreen`.
///
/// Mirrors [PracticeController]: drives the host `AnalysisController`'s move tree via callbacks,
/// keeps variations intact when taking moves back, re-enters book mode when stepping back onto the
/// book line, and optionally lets the user toggle engine eval spoilers on/off mid-drill.
final openingTrainerControllerProvider = NotifierProvider.autoDispose
    .family<OpeningTrainerController, OpeningTrainerState, EvaluationContext>(
      OpeningTrainerController.new,
      name: 'OpeningTrainerControllerProvider',
    );

/// Builds the stable [EvaluationContext] / `AnalysisOptions.pgn` ID used for an opening line.
StringId openingTrainerContextId(OpeningLine line) =>
    StringId('opening-trainer-${line.eco}-${line.uciMoves.hashCode}');

/// Builds the stable [EvaluationContext] used by Stockfish inside an opening trainer session.
EvaluationContext openingTrainerEvalContext(OpeningLine line) => EvaluationContext(
  id: openingTrainerContextId(line),
  variant: Variant.standard,
  initialPosition: Chess.initial,
);

/// Returns whether [moves] is a prefix of [bookMoves].
bool isBookPrefix(IList<Move> moves, IList<Move> bookMoves) {
  if (moves.length > bookMoves.length) return false;
  for (var i = 0; i < moves.length; i++) {
    if (moves[i].uci != bookMoves[i].uci) return false;
  }
  return true;
}

class OpeningTrainerController(final EvaluationContext context)
    extends Notifier<OpeningTrainerState> {
  final math.Random _random = math.Random();
  final Map<String, ClientEval> _evalCache = {};
  final Map<String, List<BookMove>> _explorerCache = {};

  OpeningTrainerCallbacks? _callbacks;
  ProviderSubscription<EngineEvaluationState>? _evaluatorSubscription;
  StreamSubscription<EvalResult>? _evalSub;
  Timer? _revertTimer;
  Timer? _replyTimer;
  Timer? _safetyTimer;
  Completer<LocalEval?>? _activeEvalCompleter;
  String? _activeSearchFen;

  int _generation = 0;
  bool _currentPlyHadMistake = false;
  bool _progressRecorded = false;
  _PendingAction? _pendingAction;
  Move? _hintedExplorerMove;
  String? _hintedExplorerFen;

  PositionEvaluator get _evaluator {
    _evaluatorSubscription ??= ref.listen(positionEvaluatorProvider(context), (_, _) {});
    return ref.read(positionEvaluatorProvider(context).notifier);
  }

  @override
  OpeningTrainerState build() {
    ref.onDispose(_cleanup);
    return const OpeningTrainerState();
  }

  /// Starts an inline opening training session on the host `AnalysisScreen`.
  ///
  /// When [startFromCurrentPath] is `true`, the drill starts from the current path if it stays on
  /// or extends the chosen [OpeningLine]; otherwise it jumps to the starting position.
  void start(
    OpeningTrainerArgs args,
    OpeningTrainerCallbacks callbacks, {
    bool startFromCurrentPath = false,
  }) {
    _cancelAsync();
    _callbacks = callbacks;
    _currentPlyHadMistake = false;
    _progressRecorded = false;
    _pendingAction = null;
    _clearExplorerHint();

    final bookMoves = args.line.parseMoves();
    final gen = ++_generation;

    var initialPath = callbacks.getCurrentPath();
    var movesOnPath = callbacks.getMovesOnPath(initialPath);
    if (!startFromCurrentPath ||
        !isBookPrefix(movesOnPath, bookMoves) ||
        movesOnPath.length >= bookMoves.length) {
      callbacks.jumpToPath(UciPath.empty);
      initialPath = UciPath.empty;
      movesOnPath = const IListConst([]);
    }

    final position = callbacks.getCurrentPosition() ?? Chess.initial;
    final currentPly = movesOnPath.length;
    final inBook = isBookPrefix(movesOnPath, bookMoves) && currentPly < bookMoves.length;
    final isGameOver = position.isGameOver;

    state = OpeningTrainerState(
      isActive: true,
      showEngineSpoilers: false,
      line: args.line,
      bookMoves: bookMoves,
      userSide: args.side,
      sideChoice: args.sideChoice,
      explorerSource: args.explorerSource,
      phase: isGameOver
          ? .gameOver
          : inBook
          ? .inBook
          : .outOfBook,
      feedback: .none,
      currentPly: currentPly,
      inBook: inBook,
      hintUsed: false,
      hintSquare: null,
      bestMoveArrow: null,
      bestMoveSan: null,
      totalUserBookPlies: 0,
      cleanBookPlies: 0,
      mistakes: 0,
      bookSummary: null,
      baselineEval: null,
      outcome: isGameOver ? position.outcome : null,
      currentPosition: position,
    );

    if (isGameOver) return;

    if (position.turn != args.side) {
      unawaited(_playOpponentMove(gen, delay: _kOpponentBookDelay));
    } else if (!inBook) {
      unawaited(_warmAndPonder(position, gen));
    }
  }

  /// Exits inline Opening Trainer mode and resumes normal `AnalysisScreen` evaluation.
  void stop() {
    final onExit = _callbacks?.onExit;
    _cleanup();
    _callbacks = null;
    state = const OpeningTrainerState();
    onExit?.call();
  }

  /// Toggles visibility of engine eval gauge, lines, suggestion arrows, and tactical overlays while
  /// actively drilling.
  void toggleEngineSpoilers() {
    if (!state.isActive) return;
    final nextShow = !state.showEngineSpoilers;
    state = state.copyWith(showEngineSpoilers: nextShow);
    if (nextShow) {
      _callbacks?.onRequestEval();
    }
  }

  /// Updates the optional Opening Explorer source used for opponent replies while in book.
  void setExplorerSource(OpeningExplorerSource source) {
    if (!state.isActive) return;
    state = state.copyWith(explorerSource: source);
  }

  /// Restarts the opening line from ply 0 (keeping the existing move tree intact for variations).
  void replay({bool swapSide = false}) {
    final callbacks = _callbacks;
    final line = state.line;
    if (!state.isActive || callbacks == null || line == null) return;

    _cancelAsync();
    _currentPlyHadMistake = false;
    _progressRecorded = false;
    _pendingAction = null;
    _clearExplorerHint();

    final nextSide = swapSide ? state.userSide.opposite : state.userSide;
    final gen = ++_generation;

    callbacks.jumpToPath(UciPath.empty);
    final startPos = callbacks.getCurrentPosition() ?? Chess.initial;
    final startsOutOfBook = state.bookMoves.isEmpty;

    state = state.copyWith(
      userSide: nextSide,
      phase: startsOutOfBook ? .outOfBook : .inBook,
      feedback: .none,
      currentPly: 0,
      inBook: !startsOutOfBook,
      hintUsed: false,
      hintSquare: null,
      bestMoveArrow: null,
      bestMoveSan: null,
      totalUserBookPlies: 0,
      cleanBookPlies: 0,
      mistakes: 0,
      bookSummary: null,
      baselineEval: null,
      outcome: null,
      currentPosition: startPos,
    );

    if (nextSide == Side.black) {
      unawaited(_playOpponentMove(gen, delay: _kOpponentBookDelay));
    } else if (startsOutOfBook) {
      unawaited(_warmAndPonder(startPos, gen));
    }
  }

  /// Steps back to the user's previous turn (2 plies when it's the user's turn, 1 ply otherwise)
  /// while keeping the move tree intact and re-entering book mode if back on the book line.
  ///
  /// Recorded mistakes and accuracy for the session are preserved until [replay] is called.
  void takeBack() {
    final callbacks = _callbacks;
    if (!state.canTakeBack || callbacks == null) return;

    final currentPath = callbacks.getCurrentPath();
    final position = callbacks.getCurrentPosition();
    if (position == null) return;

    final minPly = state.minTakeBackPly;
    final currentPly = state.currentPly;
    final desiredSteps = position.turn == state.userSide ? 2 : 1;
    final actualSteps = (currentPly - desiredSteps) >= minPly
        ? desiredSteps
        : (currentPly > minPly ? 1 : 0);
    if (actualSteps == 0) return;

    var targetPath = currentPath;
    for (var i = 0; i < actualSteps; i++) {
      targetPath = targetPath.penultimate;
    }

    _cancelAsync();
    _pendingAction = null;
    _currentPlyHadMistake = false;
    _clearExplorerHint();
    ++_generation;

    callbacks.jumpToPath(targetPath);
    syncWithCurrentPath();
  }

  /// Synchronizes trainer state with the host `AnalysisController`'s current path (e.g. after
  /// navigating in the Moves tab, pressing Prev/Next, or calling [takeBack]).
  void syncWithCurrentPath() {
    final callbacks = _callbacks;
    if (!state.isActive || callbacks == null) return;

    final path = callbacks.getCurrentPath();
    final position = callbacks.getCurrentPosition();
    if (position == null) return;

    final moves = callbacks.getMovesOnPath(path);
    final ply = moves.length;
    final inBook = isBookPrefix(moves, state.bookMoves) && ply < state.bookMoves.length;
    final isGameOver = position.isGameOver;

    final nextPhase = isGameOver
        ? OpeningTrainerPhase.gameOver
        : inBook
        ? OpeningTrainerPhase.inBook
        : OpeningTrainerPhase.outOfBook;

    final preWarmed = inBook ? null : _cachedEvalFor(position);
    _clearExplorerHint();
    state = state.copyWith(
      currentPly: ply,
      inBook: inBook,
      phase: nextPhase,
      feedback: .none,
      hintUsed: false,
      hintSquare: null,
      bestMoveArrow: null,
      bestMoveSan: null,
      baselineEval: preWarmed,
      outcome: isGameOver ? position.outcome : null,
      currentPosition: position,
    );

    if (!isGameOver && !inBook && position.turn == state.userSide && !state.showEngineSpoilers) {
      unawaited(_warmAndPonder(position, ++_generation));
    } else if (state.showEngineSpoilers) {
      callbacks.onRequestEval();
    }
  }

  /// Highlights the origin square of the expected book move first, then the active Opening
  /// Explorer's top move (when enabled), falling back to Stockfish only when no opening move exists.
  void requestHint() {
    if (!state.canUserMove || state.hintUsed) return;
    final position = state.currentPosition ?? _callbacks?.getCurrentPosition();
    if (position == null) return;

    if (state.inBook && state.currentPly < state.bookMoves.length) {
      final move = _normalizeIfLegal(position, state.bookMoves[state.currentPly]);
      if (move != null) {
        _clearExplorerHint();
        _applyHint(move);
        return;
      }
    }

    if (state.explorerSource != .off) {
      final gen = _generation;
      state = state.copyWith(phase: .computingBestMove);
      unawaited(_resolveExplorerOrStockfishHint(position, gen, playMove: false));
      return;
    }

    _requestStockfishHint(position);
  }

  /// Reveals and plays the expected book move first, then the active Opening Explorer's top move
  /// (when enabled), falling back to Stockfish only when no opening move exists.
  void seeBestMove() {
    if (!state.canUserMove || !state.hintUsed) return;
    final position = state.currentPosition ?? _callbacks?.getCurrentPosition();
    if (position == null) return;

    if (state.inBook && state.currentPly < state.bookMoves.length) {
      final move = state.bookMoves[state.currentPly];
      final legal = _normalizeIfLegal(position, move);
      if (legal != null) {
        _clearExplorerHint();
        // Using "Hint -> See best" lowers clean accuracy for this ply without incrementing mistakes.
        _currentPlyHadMistake = true;
        _playBestMoveAndAdvance(position, legal, countAsBookUserMove: true);
        return;
      }
    }

    if (_hintedExplorerMove != null && _hintedExplorerFen == position.fen) {
      final legal = _normalizeIfLegal(position, _hintedExplorerMove!);
      _clearExplorerHint();
      if (legal != null) {
        _playBestMoveAndAdvance(position, legal, countAsBookUserMove: false);
        return;
      }
    }

    if (state.explorerSource != .off) {
      final gen = _generation;
      state = state.copyWith(phase: .computingBestMove);
      unawaited(_resolveExplorerOrStockfishHint(position, gen, playMove: true));
      return;
    }

    _requestStockfishSeeBestMove(position);
  }

  Future<void> _resolveExplorerOrStockfishHint(
    Position position,
    int gen, {
    required bool playMove,
  }) async {
    final explorerMove = await _topExplorerMove(position, state.explorerSource);
    if (gen != _generation || !ref.mounted) return;
    if (explorerMove != null) {
      if (playMove) {
        _clearExplorerHint();
        _playBestMoveAndAdvance(position, explorerMove, countAsBookUserMove: false);
      } else {
        _hintedExplorerMove = explorerMove;
        _hintedExplorerFen = position.fen;
        _applyHint(explorerMove);
      }
      return;
    }

    // No Explorer opening move available — fall back to Stockfish.
    if (playMove) {
      _requestStockfishSeeBestMove(position);
    } else {
      _requestStockfishHint(position);
    }
  }

  void _requestStockfishHint(Position position) {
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

  void _requestStockfishSeeBestMove(Position position) {
    final bestMove = _parseBestMove(position, _baselineFor(position));
    if (bestMove != null) {
      _playBestMoveAndAdvance(position, bestMove, countAsBookUserMove: false);
      return;
    }

    _pendingAction = .seeBestMove;
    state = state.copyWith(phase: .computingBestMove);
    if (_activeSearchFen != position.fen) {
      unawaited(_warmAndPonder(position, _generation));
    }
  }

  void _clearExplorerHint() {
    _hintedExplorerMove = null;
    _hintedExplorerFen = null;
  }

  /// Handles a move played by the user on the analysis board during opening training.
  Future<void> onUserMove(Move move) async {
    final callbacks = _callbacks;
    if (!state.canUserMove || callbacks == null) return;

    final userPosition = state.currentPosition ?? callbacks.getCurrentPosition();
    if (userPosition == null) return;

    final legalMove = _normalizeIfLegal(userPosition, move);
    if (legalMove == null) return;

    final preMovePath = callbacks.getCurrentPath();
    final gen = ++_generation;
    _cancelActiveSearch();
    _pendingAction = null;

    if (state.inBook && state.currentPly < state.bookMoves.length) {
      await _handleInBookUserMove(userPosition, legalMove, preMovePath, gen);
      return;
    }

    await _handleOutOfBookUserMove(userPosition, legalMove, preMovePath, gen);
  }

  Future<void> _handleInBookUserMove(
    Position userPosition,
    Move legalMove,
    UciPath preMovePath,
    int gen,
  ) async {
    final callbacks = _callbacks;
    if (callbacks == null) return;

    final expected = _normalizeIfLegal(userPosition, state.bookMoves[state.currentPly]);
    final newPosition = userPosition.playUnchecked(legalMove);
    final nextPly = state.currentPly + 1;

    callbacks.playMove(legalMove);
    state = state.copyWith(currentPly: nextPly, currentPosition: newPosition);

    if (expected != null && legalMove.uci == expected.uci) {
      final wasClean = !_currentPlyHadMistake;
      final nextTotal = state.totalUserBookPlies + 1;
      final nextClean = state.cleanBookPlies + (wasClean ? 1 : 0);
      _currentPlyHadMistake = false;

      if (newPosition.isCheckmate) {
        state = state.copyWith(
          totalUserBookPlies: nextTotal,
          cleanBookPlies: nextClean,
          phase: .gameOver,
          feedback: .good,
          hintUsed: false,
          hintSquare: null,
          bestMoveArrow: null,
          bestMoveSan: null,
          outcome: newPosition.outcome,
        );
        unawaited(_recordCompletedBook(deviatedByExplorer: false));
        return;
      }

      if (nextPly >= state.bookMoves.length) {
        final summary = OpeningBookSummary(
          totalUserPlies: nextTotal,
          cleanPlies: nextClean,
          mistakes: state.mistakes,
          deviatedByExplorer: false,
        );
        state = state.copyWith(
          totalUserBookPlies: nextTotal,
          cleanBookPlies: nextClean,
          inBook: false,
          bookSummary: summary,
          phase: .computerThinking,
          feedback: .outOfBookTransition,
          hintUsed: false,
          hintSquare: null,
          bestMoveArrow: null,
          bestMoveSan: null,
        );
        unawaited(_recordCompletedBook(deviatedByExplorer: false));
        unawaited(
          _playOpponentMove(
            gen,
            delay: kPracticeReplyMinDelay,
            keepBannerFeedback: .outOfBookTransition,
          ),
        );
        return;
      }

      state = state.copyWith(
        totalUserBookPlies: nextTotal,
        cleanBookPlies: nextClean,
        phase: .computerThinking,
        feedback: .good,
        hintUsed: false,
        hintSquare: null,
        bestMoveArrow: null,
        bestMoveSan: null,
      );
      unawaited(_playOpponentMove(gen, delay: kPracticeReplyMinDelay, keepBannerFeedback: .good));
      return;
    }

    // Wrong move while in book: show briefly, jump back to pre-move path, and preserve hint state.
    _markCurrentPlyMistake();
    state = state.copyWith(feedback: .incorrect);
    await _delay(kPracticeRevertDelay);
    if (gen != _generation || !ref.mounted) return;
    callbacks.jumpToPath(preMovePath);
    state = state.copyWith(
      phase: .inBook,
      feedback: .incorrect,
      currentPly: state.currentPly - 1,
      currentPosition: userPosition,
    );
  }

  Future<void> _handleOutOfBookUserMove(
    Position userPosition,
    Move legalMove,
    UciPath preMovePath,
    int gen,
  ) async {
    final callbacks = _callbacks;
    if (callbacks == null) return;

    final userSide = state.userSide;
    final newPosition = userPosition.playUnchecked(legalMove);
    callbacks.playMove(legalMove);
    state = state.copyWith(currentPly: state.currentPly + 1, currentPosition: newPosition);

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

    final baseline = _baselineFor(userPosition);
    if (baseline != null && _isExactBestMove(userPosition, legalMove, baseline)) {
      final knownReply = _knownReplyForMove(userPosition, legalMove, baseline, newPosition);
      _acceptOutOfBookMove(gen, knownReply: knownReply);
      return;
    }

    final cachedNewEval = _cachedEvalFor(newPosition);
    if (baseline != null && cachedNewEval != null) {
      final diff = Eval.winningChancesPovDiff(userSide, cachedNewEval, baseline);
      if (diff > kPracticeCorrectMovePovDiffThreshold) {
        _acceptOutOfBookMove(gen, knownReply: _parseBestMove(newPosition, cachedNewEval));
      } else {
        _rejectOutOfBookMove(preMovePath, userPosition, gen, waitBeforeRevert: true);
      }
      return;
    }

    state = state.copyWith(phase: .evaluatingUserMove);

    var resolvedBaseline = baseline;
    if (resolvedBaseline == null) {
      final computed = await _evaluatePosition(
        userPosition,
        targetDepth: kPracticeEvalDepthThreshold,
        lowerDepthAfter: kPracticeLowerDepthThresholdTime,
        searchTime: kPracticeEvalSearchTime,
        generation: gen,
      );
      if (gen != _generation || !ref.mounted) return;
      if (computed != null) {
        _cacheEval(computed);
        resolvedBaseline = computed;
        state = state.copyWith(baselineEval: computed);
      }

      if (resolvedBaseline != null && _isExactBestMove(userPosition, legalMove, resolvedBaseline)) {
        final knownReply = _knownReplyForMove(
          userPosition,
          legalMove,
          resolvedBaseline,
          newPosition,
        );
        _acceptOutOfBookMove(gen, knownReply: knownReply);
        return;
      }
    }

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
      if (newEval != null) _cacheEval(newEval);
    }

    if (resolvedBaseline == null || newEval == null) {
      _acceptOutOfBookMove(gen, knownReply: _parseBestMove(newPosition, newEval));
      return;
    }

    final diff = Eval.winningChancesPovDiff(userSide, newEval, resolvedBaseline);
    if (diff > kPracticeCorrectMovePovDiffThreshold) {
      _acceptOutOfBookMove(gen, knownReply: _parseBestMove(newPosition, newEval));
    } else {
      _rejectOutOfBookMove(preMovePath, userPosition, gen, waitBeforeRevert: false);
    }
  }

  void _acceptOutOfBookMove(int gen, {Move? knownReply}) {
    final position = state.currentPosition;
    if (position == null || position.isGameOver) {
      state = state.copyWith(
        phase: .gameOver,
        feedback: .good,
        hintUsed: false,
        hintSquare: null,
        bestMoveArrow: null,
        bestMoveSan: null,
        outcome: position?.outcome,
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
      _playOpponentMove(
        gen,
        delay: kPracticeReplyMinDelay,
        knownStockfishReply: knownReply,
        keepBannerFeedback: .good,
      ),
    );
  }

  void _rejectOutOfBookMove(
    UciPath preMovePath,
    Position userPosition,
    int gen, {
    required bool waitBeforeRevert,
  }) {
    state = state.copyWith(feedback: .incorrect);
    if (waitBeforeRevert) {
      _revertTimer?.cancel();
      _revertTimer = Timer(kPracticeRevertDelay, () {
        if (gen != _generation || !ref.mounted) return;
        _finishRejectOutOfBookMove(preMovePath, userPosition, gen);
      });
    } else {
      _finishRejectOutOfBookMove(preMovePath, userPosition, gen);
    }
  }

  void _finishRejectOutOfBookMove(UciPath preMovePath, Position userPosition, int gen) {
    _callbacks?.jumpToPath(preMovePath);
    state = state.copyWith(
      phase: .outOfBook,
      feedback: .incorrect,
      currentPly: state.currentPly - 1,
      currentPosition: userPosition,
    );
    if (!state.showEngineSpoilers &&
        _activeSearchFen != userPosition.fen &&
        _baselineFor(userPosition) == null) {
      unawaited(_warmAndPonder(userPosition, gen));
    }
  }

  void _playBestMoveAndAdvance(
    Position position,
    Move bestMove, {
    required bool countAsBookUserMove,
  }) {
    final callbacks = _callbacks;
    if (callbacks == null) return;

    final gen = ++_generation;
    _cancelActiveSearch();
    _pendingAction = null;

    final (newPosition, san) = position.makeSan(bestMove);
    callbacks.playMove(bestMove);
    final nextPly = state.currentPly + 1;
    final nextTotal = countAsBookUserMove ? state.totalUserBookPlies + 1 : state.totalUserBookPlies;

    if (newPosition.isGameOver) {
      state = state.copyWith(
        currentPly: nextPly,
        currentPosition: newPosition,
        totalUserBookPlies: nextTotal,
        phase: .gameOver,
        feedback: .sawBestMove,
        hintUsed: false,
        hintSquare: null,
        bestMoveArrow: bestMove,
        bestMoveSan: san,
        outcome: newPosition.outcome,
      );
      if (countAsBookUserMove) {
        unawaited(_recordCompletedBook(deviatedByExplorer: false));
      }
      return;
    }

    final finishedBookNow = countAsBookUserMove && nextPly >= state.bookMoves.length;
    final summary = finishedBookNow
        ? OpeningBookSummary(
            totalUserPlies: nextTotal,
            cleanPlies: state.cleanBookPlies,
            mistakes: state.mistakes,
            deviatedByExplorer: false,
          )
        : state.bookSummary;

    state = state.copyWith(
      currentPly: nextPly,
      currentPosition: newPosition,
      totalUserBookPlies: nextTotal,
      inBook: !finishedBookNow && state.inBook,
      bookSummary: summary,
      phase: .computerThinking,
      feedback: .sawBestMove,
      hintUsed: false,
      hintSquare: null,
      bestMoveArrow: bestMove,
      bestMoveSan: san,
    );

    if (finishedBookNow) {
      _currentPlyHadMistake = false;
      unawaited(_recordCompletedBook(deviatedByExplorer: false));
    } else if (countAsBookUserMove) {
      _currentPlyHadMistake = false;
    }

    unawaited(
      _playOpponentMove(
        gen,
        delay: kPracticeReplyMinDelay,
        keepBannerFeedback: finishedBookNow ? .outOfBookTransition : .sawBestMove,
      ),
    );
  }

  Future<void> _playOpponentMove(
    int gen, {
    required Duration delay,
    Move? knownStockfishReply,
    OpeningTrainerFeedback keepBannerFeedback = .none,
  }) async {
    final callbacks = _callbacks;
    final position = state.currentPosition ?? callbacks?.getCurrentPosition();
    if (callbacks == null || position == null) return;

    final startedAt = DateTime.now();
    if (position.isGameOver) {
      state = state.copyWith(phase: .gameOver, outcome: position.outcome);
      return;
    }

    Move? replyMove;
    var stillInBook = state.inBook;
    var deviatedByExplorer = false;

    if (state.inBook && state.currentPly < state.bookMoves.length) {
      final lineMove = _normalizeIfLegal(position, state.bookMoves[state.currentPly]);

      if (state.explorerSource != .off) {
        final explorerMove = await _pickExplorerReply(position, state.explorerSource);
        if (gen != _generation || !ref.mounted) return;
        if (explorerMove != null) {
          replyMove = explorerMove;
          if (lineMove == null || explorerMove.uci != lineMove.uci) {
            stillInBook = false;
            deviatedByExplorer = true;
          }
        }
      }

      replyMove ??= lineMove;
    }

    if (replyMove == null) {
      stillInBook = false;
      replyMove = knownStockfishReply ?? _parseBestMove(position, _cachedEvalFor(position));
      if (replyMove == null) {
        final eval = await _evaluatePosition(
          position,
          targetDepth: kPracticeEvalDepthThreshold,
          lowerDepthAfter: const Duration(milliseconds: 900),
          searchTime: kPracticeReplySearchTime,
          generation: gen,
        );
        if (gen != _generation || !ref.mounted) return;
        if (eval != null) _cacheEval(eval);
        replyMove = _parseBestMove(position, eval) ?? _fallbackLegalMove(position);
      }
    }

    final elapsed = DateTime.now().difference(startedAt);
    final remaining = delay - elapsed;
    if (remaining > Duration.zero) {
      await _delay(remaining);
      if (gen != _generation || !ref.mounted) return;
    }

    if (replyMove == null) {
      state = state.copyWith(phase: .gameOver, outcome: position.outcome);
      return;
    }

    final afterReply = position.playUnchecked(replyMove);
    callbacks.playMove(replyMove);
    final nextPly = state.currentPly + 1;

    if (afterReply.isGameOver) {
      _cancelActiveSearch();
      state = state.copyWith(
        currentPly: nextPly,
        currentPosition: afterReply,
        inBook: stillInBook,
        phase: .gameOver,
        feedback: keepBannerFeedback == .none ? .none : keepBannerFeedback,
        hintUsed: false,
        hintSquare: null,
        bestMoveArrow: null,
        bestMoveSan: null,
        outcome: afterReply.outcome,
      );
      if (state.totalUserBookPlies > 0 && !stillInBook) {
        unawaited(_recordCompletedBook(deviatedByExplorer: deviatedByExplorer));
      }
      return;
    }

    final finishedLineOnOpponentMove = stillInBook && nextPly >= state.bookMoves.length;
    final leftBookNow = deviatedByExplorer || finishedLineOnOpponentMove;
    final nextInBook = stillInBook && !leftBookNow;

    OpeningBookSummary? summary = state.bookSummary;
    if (leftBookNow && summary == null) {
      summary = OpeningBookSummary(
        totalUserPlies: state.totalUserBookPlies,
        cleanPlies: state.cleanBookPlies,
        mistakes: state.mistakes,
        deviatedByExplorer: deviatedByExplorer,
      );
      if (state.totalUserBookPlies > 0) {
        unawaited(_recordCompletedBook(deviatedByExplorer: deviatedByExplorer));
      }
    }

    final nextFeedback = deviatedByExplorer
        ? OpeningTrainerFeedback.explorerDeviation
        : finishedLineOnOpponentMove
        ? OpeningTrainerFeedback.outOfBookTransition
        : keepBannerFeedback;

    final preWarmed = nextInBook ? null : _cachedEvalFor(afterReply);
    state = state.copyWith(
      currentPly: nextPly,
      currentPosition: afterReply,
      inBook: nextInBook,
      bookSummary: summary,
      phase: nextInBook ? .inBook : .outOfBook,
      feedback: nextFeedback,
      hintUsed: false,
      hintSquare: null,
      bestMoveArrow: null,
      bestMoveSan: null,
      baselineEval: preWarmed,
    );

    if (state.showEngineSpoilers) {
      callbacks.onRequestEval();
    } else if (!nextInBook && _activeSearchFen != afterReply.fen) {
      unawaited(_warmAndPonder(afterReply, gen));
    }
  }

  Future<Move?> _topExplorerMove(Position position, OpeningExplorerSource source) async {
    final moves = await _loadExplorerMoves(position, source);
    if (moves == null || moves.isEmpty) return null;
    for (final bookMove in moves) {
      final parsed = Move.parse(bookMove.uci);
      if (parsed == null) continue;
      final legal = _normalizeIfLegal(position, parsed);
      if (legal != null) return legal;
    }
    return null;
  }

  Future<Move?> _pickExplorerReply(Position position, OpeningExplorerSource source) async {
    final moves = await _loadExplorerMoves(position, source);
    if (moves == null || moves.isEmpty) return null;
    final chosenUci = chooseWeighted(moves, _random);
    if (chosenUci == null) return null;
    final parsed = Move.parse(chosenUci);
    if (parsed == null) return null;
    return _normalizeIfLegal(position, parsed);
  }

  Future<List<BookMove>?> _loadExplorerMoves(
    Position position,
    OpeningExplorerSource source,
  ) async {
    final effectiveSource = source == .lichess && !ref.read(isLoggedInProvider)
        ? OpeningExplorerSource.masters
        : source;
    final cacheKey = '${effectiveSource.name}|${position.fen}';
    final cached = _explorerCache[cacheKey];
    if (cached != null) return cached;

    if (!ref.read(isDeviceOnlineProvider)) return null;

    try {
      final repo = ref.read(openingExplorerRepositoryProvider);
      final entry = effectiveSource == .masters
          ? await repo.getMasterDatabase(position.fen, withGames: false).timeout(_kExplorerTimeout)
          : await repo
                .getLichessDatabase(
                  position.fen,
                  variant: Variant.standard,
                  speeds: _kExplorerSpeeds,
                  ratings: _kExplorerRatings,
                  withGames: false,
                )
                .timeout(_kExplorerTimeout);
      final moves = shapeBookMoves(
        {for (final move in entry.moves) move.uci: move.games},
        cutoff: 0.05,
        max: 5,
      );
      _explorerCache[cacheKey] = moves;
      return moves;
    } catch (e) {
      _logger.info('Opening explorer reply fallback to book line: $e');
      return null;
    }
  }

  Future<void> _recordCompletedBook({required bool deviatedByExplorer}) async {
    final line = state.line;
    if (_progressRecorded || state.totalUserBookPlies <= 0 || line == null) return;
    _progressRecorded = true;
    final accuracy = (state.cleanBookPlies / state.totalUserBookPlies) * 100.0;
    await ref
        .read(openingTrainerProgressProvider.notifier)
        .recordAttempt(
          line: line,
          side: state.userSide,
          accuracy: accuracy,
          mistakes: state.mistakes,
        );
  }

  void _markCurrentPlyMistake() {
    _currentPlyHadMistake = true;
    state = state.copyWith(mistakes: state.mistakes + 1);
  }

  Future<void> _warmAndPonder(Position position, int gen) async {
    if (position.isGameOver || gen != _generation || !ref.mounted) return;
    final cached = _cachedEvalFor(position);
    if (cached != null && cached.depth >= kPracticeEvalDepthThreshold) {
      _fulfillPendingAction(position, cached);
      return;
    }

    final eval = await _evaluatePosition(
      position,
      targetDepth: kPracticeEvalDepthThreshold,
      lowerDepthAfter: kPracticeLowerDepthThresholdTime,
      searchTime: kPracticeEvalSearchTime,
      generation: gen,
      onIntermediate: (partial) {
        _cacheEval(partial);
        if (gen == _generation && ref.mounted) {
          state = state.copyWith(baselineEval: partial);
          if (partial.depth >= kPracticeMinActionDepth) {
            _fulfillPendingAction(position, partial);
          }
        }
      },
    );
    if (gen != _generation || !ref.mounted) return;
    if (eval != null) {
      _cacheEval(eval);
      state = state.copyWith(baselineEval: eval);
      _fulfillPendingAction(position, eval);
    } else if (_pendingAction != null) {
      _pendingAction = null;
      state = state.copyWith(phase: .outOfBook);
    }
  }

  void _fulfillPendingAction(Position position, ClientEval eval) {
    final action = _pendingAction;
    if (action == null) return;
    final bestMove = _parseBestMove(position, eval);
    if (bestMove == null) return;
    _pendingAction = null;
    if (action == .hint) {
      _applyHint(bestMove);
    } else {
      _playBestMoveAndAdvance(position, bestMove, countAsBookUserMove: false);
    }
  }

  void _applyHint(Move bestMove) {
    state = state.copyWith(
      phase: state.inBook ? .inBook : .outOfBook,
      hintUsed: true,
      hintSquare: bestMove is NormalMove ? bestMove.from : null,
      bestMoveArrow: null,
    );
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
      if (!completer.isCompleted) completer.complete(result);
    }

    _safetyTimer = Timer(searchTime + const Duration(milliseconds: 500), () {
      if (generation == _generation) evaluator.stop();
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
              _logger.warning('Opening trainer eval failed', error, stackTrace);
              finish(bestSoFar);
            },
            onDone: () => finish(bestSoFar),
          );
    } catch (e, st) {
      _logger.warning('Failed to start opening trainer eval', e, st);
      finish(bestSoFar);
    }

    return completer.future;
  }

  ClientEval? _baselineFor(Position position) {
    final current = state.baselineEval;
    if (current != null &&
        current.position.fen == position.fen &&
        current.depth >= kPracticeMinActionDepth) {
      return current;
    }
    final nodeEval = _callbacks?.getCurrentNodeEval();
    if (nodeEval != null &&
        nodeEval.position.fen == position.fen &&
        nodeEval.depth >= kPracticeMinActionDepth) {
      return nodeEval;
    }
    return _cachedEvalFor(position);
  }

  ClientEval? _cachedEvalFor(Position position) {
    final cached = _evalCache[position.fen];
    return cached != null && cached.depth >= kPracticeMinActionDepth ? cached : null;
  }

  void _cacheEval(ClientEval eval) {
    final fen = eval.position.fen;
    final existing = _evalCache[fen];
    if (existing == null || eval.depth >= existing.depth) {
      _evalCache[fen] = eval;
    }
  }

  bool _isExactBestMove(Position position, Move move, ClientEval eval) {
    final best = _parseBestMove(position, eval);
    return best != null && best.uci == move.uci;
  }

  Move? _knownReplyForMove(Position before, Move move, ClientEval beforeEval, Position after) {
    final best = _parseBestMove(before, beforeEval);
    if (best != null && best.uci == move.uci && beforeEval.pvs.isNotEmpty) {
      final pvMoves = beforeEval.pvs.first.moves;
      if (pvMoves.length >= 2) {
        final parsed = Move.parse(pvMoves[1]);
        if (parsed != null) {
          final normalized = _normalizeIfLegal(after, parsed);
          if (normalized != null) return normalized;
        }
      }
    }
    return _parseBestMove(after, _cachedEvalFor(after));
  }

  Move? _parseBestMove(Position position, ClientEval? eval) {
    final uci = eval?.bestMove;
    if (uci == null) return null;
    return _normalizeIfLegal(position, uci);
  }

  Move? _normalizeIfLegal(Position position, Move move) {
    if (position.isLegal(move)) return move;
    final normalized = position.normalizeMove(move);
    return position.isLegal(normalized) ? normalized : null;
  }

  Move? _fallbackLegalMove(Position position) {
    for (final entry in position.legalMoves.entries) {
      final dest = entry.value.first;
      if (dest != null) return NormalMove(from: entry.key, to: dest);
    }
    return null;
  }

  Future<void> _delay(Duration duration) {
    final completer = Completer<void>();
    _replyTimer?.cancel();
    _replyTimer = Timer(duration, () {
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }

  void _cancelActiveSearch({bool stopEvaluator = true}) {
    _safetyTimer?.cancel();
    _safetyTimer = null;
    _evalSub?.cancel();
    _evalSub = null;
    final completer = _activeEvalCompleter;
    _activeEvalCompleter = null;
    _activeSearchFen = null;
    if (completer != null && !completer.isCompleted) completer.complete(null);
    if (stopEvaluator && _evaluatorSubscription != null && ref.mounted) {
      ref.read(positionEvaluatorProvider(context).notifier).stop();
    }
  }

  void _cancelAsync({bool stopEvaluator = true}) {
    _revertTimer?.cancel();
    _revertTimer = null;
    _replyTimer?.cancel();
    _replyTimer = null;
    _cancelActiveSearch(stopEvaluator: stopEvaluator);
  }

  void _cleanup() {
    _generation++;
    _cancelAsync(stopEvaluator: false);
    _evaluatorSubscription?.close();
    _evaluatorSubscription = null;
  }
}
