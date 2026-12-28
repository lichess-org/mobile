import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/practice_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/engine/work.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_repository.dart';
import 'package:meta/meta.dart';

enum MistakeDrillFeedback() {
  none,
  good,
  incorrect,
  sawBestMove,
}

@immutable
class const MistakeDrillArgs({
  required final UserId userId,
  required final IList<TutorMistakeItem> mistakes,
  final int initialIndex = 0,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MistakeDrillArgs &&
          other.userId == userId &&
          other.initialIndex == initialIndex &&
          other.mistakes.length == mistakes.length);

  @override
  int get hashCode => Object.hash(userId, initialIndex, mistakes.length);
}

@immutable
class const MistakeDrillState({
  required final IList<TutorMistakeItem> mistakes,
  required final int currentIndex,
  required final Position position,
  required final MistakeDrillFeedback feedback,
  required final bool isBusy,
  required final bool hintUsed,
  final Square? hintSquare,
  final Move? bestMoveArrow,
  final Move? lastMove,
  final ISet<String> masteredIds = const ISetConst({}),
}) {
  TutorMistakeItem get currentItem => mistakes[currentIndex];
  bool get isCurrentMastered => masteredIds.contains(currentItem.id);
  bool get canUserMove => !isBusy && feedback != .good && feedback != .sawBestMove;

  MistakeDrillState copyWith({
    int? currentIndex,
    Position? position,
    MistakeDrillFeedback? feedback,
    bool? isBusy,
    bool? hintUsed,
    Square? Function()? hintSquare,
    Move? Function()? bestMoveArrow,
    Move? Function()? lastMove,
    ISet<String>? masteredIds,
  }) => MistakeDrillState(
    mistakes: mistakes,
    currentIndex: currentIndex ?? this.currentIndex,
    position: position ?? this.position,
    feedback: feedback ?? this.feedback,
    isBusy: isBusy ?? this.isBusy,
    hintUsed: hintUsed ?? this.hintUsed,
    hintSquare: hintSquare != null ? hintSquare() : this.hintSquare,
    bestMoveArrow: bestMoveArrow != null ? bestMoveArrow() : this.bestMoveArrow,
    lastMove: lastMove != null ? lastMove() : this.lastMove,
    masteredIds: masteredIds ?? this.masteredIds,
  );
}

final mistakeDrillControllerProvider = NotifierProvider.autoDispose
    .family<MistakeDrillController, MistakeDrillState, MistakeDrillArgs>(
      MistakeDrillController.new,
      name: 'MistakeDrillControllerProvider',
    );

class MistakeDrillController(final MistakeDrillArgs args) extends Notifier<MistakeDrillState> {
  ProviderSubscription<EngineEvaluationState>? _evaluatorSub;
  Timer? _revertTimer;
  int _generation = 0;

  @override
  MistakeDrillState build() {
    ref.onDispose(() {
      _generation++;
      _revertTimer?.cancel();
      _evaluatorSub?.close();
      _evaluatorSub = null;
    });
    final startIdx = args.initialIndex.clamp(0, args.mistakes.length - 1);
    return MistakeDrillState(
      mistakes: args.mistakes,
      currentIndex: startIdx,
      position: _parseFen(args.mistakes[startIdx].fen),
      feedback: .none,
      isBusy: false,
      hintUsed: false,
    );
  }

  /// Evaluates the user's attempted move against the original best move and Stockfish.
  Future<void> onUserMove(NormalMove move) async {
    if (!state.canUserMove) return;
    final item = state.currentItem;
    final basePos = _parseFen(item.fen);
    if (!basePos.isLegal(move)) return;

    final playedPos = basePos.playUnchecked(move);
    final playedUci = move.uci;

    // Fast path: exact match with saved best move.
    if (item.bestUci != null && playedUci == item.bestUci) {
      _markSuccess(move, playedPos);
      return;
    }

    // Fast path: repeating the exact same blunder from the game.
    if (playedUci == item.playedUci) {
      _markIncorrect(move, playedPos, basePos);
      return;
    }

    // Otherwise grade with Stockfish using the fork's Practice threshold (-0.04).
    final gen = ++_generation;
    state = state.copyWith(isBusy: true, position: playedPos, lastMove: () => move);

    final ctx = EvaluationContext(
      id: StringId('mistake-drill-${item.id}'),
      variant: Variant.standard,
      initialPosition: basePos,
    );
    _evaluatorSub?.close();
    _evaluatorSub = ref.listen(positionEvaluatorProvider(ctx), (_, _) {});
    final evaluator = ref.read(positionEvaluatorProvider(ctx).notifier);
    final budget = ref.read(engineBudgetProvider);

    try {
      final baseline = await _evalPos(
        evaluator: evaluator,
        id: ctx.id,
        position: basePos,
        threads: budget.analysisThreads(1),
      );
      if (!ref.mounted || gen != _generation) return;

      final after = await _evalPos(
        evaluator: evaluator,
        id: ctx.id,
        position: playedPos,
        threads: budget.analysisThreads(1),
      );
      if (!ref.mounted || gen != _generation) return;

      if (baseline != null && after != null) {
        final diff = Eval.winningChancesPovDiff(basePos.turn, after, baseline);
        if (diff >= kPracticeCorrectMovePovDiffThreshold) {
          _markSuccess(move, playedPos);
        } else {
          _markIncorrect(move, playedPos, basePos);
        }
      } else {
        // Fallback when engine unavailable: compare against saved best move.
        _markIncorrect(move, playedPos, basePos);
      }
    } finally {
      evaluator.stop();
      if (ref.mounted && gen == _generation) {
        state = state.copyWith(isBusy: false);
      }
    }
  }

  /// Shows a green circle on the piece origin square (matching Practice/Opening Trainer UX).
  Future<void> requestHint() async {
    if (!state.canUserMove) return;
    final item = state.currentItem;
    final best = await _resolveBestMove(item);
    if (!ref.mounted || best is! NormalMove) return;
    state = state.copyWith(hintUsed: true, hintSquare: () => best.from);
  }

  /// Plays and highlights the best move with a green arrow.
  Future<void> seeBestMove() async {
    if (!state.canUserMove) return;
    final item = state.currentItem;
    final basePos = _parseFen(item.fen);
    final best = await _resolveBestMove(item);
    if (!ref.mounted || best == null || !basePos.isLegal(best)) return;
    final nextPos = basePos.playUnchecked(best);
    state = state.copyWith(
      position: nextPos,
      lastMove: () => best,
      bestMoveArrow: () => best,
      hintSquare: () => null,
      feedback: .sawBestMove,
      hintUsed: true,
    );
    unawaited(
      ref
          .read(tutorRepositoryProvider)
          .recordMistakeAttempt(userId: args.userId.value, mistakeId: item.id, mastered: false),
    );
  }

  void goToIndex(int index) {
    if (index < 0 || index >= state.mistakes.length) return;
    _generation++;
    _revertTimer?.cancel();
    state = state.copyWith(
      currentIndex: index,
      position: _parseFen(state.mistakes[index].fen),
      feedback: .none,
      isBusy: false,
      hintUsed: false,
      hintSquare: () => null,
      bestMoveArrow: () => null,
      lastMove: () => null,
    );
  }

  void next() {
    if (state.currentIndex + 1 < state.mistakes.length) {
      goToIndex(state.currentIndex + 1);
    }
  }

  void prev() {
    if (state.currentIndex > 0) {
      goToIndex(state.currentIndex - 1);
    }
  }

  void retry() => goToIndex(state.currentIndex);

  Future<void> toggleMastered() async {
    final id = state.currentItem.id;
    final mastered = !state.isCurrentMastered;
    await ref
        .read(tutorRepositoryProvider)
        .recordMistakeAttempt(userId: args.userId.value, mistakeId: id, mastered: mastered);
    if (!ref.mounted) return;
    state = state.copyWith(
      masteredIds: mastered ? state.masteredIds.add(id) : state.masteredIds.remove(id),
    );
  }

  void _markSuccess(NormalMove move, Position playedPos) {
    final id = state.currentItem.id;
    final mastered = !state.hintUsed;
    state = state.copyWith(
      position: playedPos,
      lastMove: () => move,
      feedback: .good,
      isBusy: false,
      hintSquare: () => null,
      bestMoveArrow: () => move,
      masteredIds: mastered ? state.masteredIds.add(id) : state.masteredIds,
    );
    unawaited(
      ref
          .read(tutorRepositoryProvider)
          .recordMistakeAttempt(userId: args.userId.value, mistakeId: id, mastered: mastered),
    );
  }

  void _markIncorrect(NormalMove move, Position playedPos, Position basePos) {
    final id = state.currentItem.id;
    state = state.copyWith(
      position: playedPos,
      lastMove: () => move,
      feedback: .incorrect,
      isBusy: false,
    );
    unawaited(
      ref
          .read(tutorRepositoryProvider)
          .recordMistakeAttempt(userId: args.userId.value, mistakeId: id, mastered: false),
    );
    _revertTimer?.cancel();
    _revertTimer = Timer(kPracticeRevertDelay, () {
      if (!ref.mounted) return;
      state = state.copyWith(position: basePos, lastMove: () => null);
    });
  }

  Future<Move?> _resolveBestMove(TutorMistakeItem item) async {
    final basePos = _parseFen(item.fen);
    if (item.bestUci != null) {
      final parsed = Move.parse(item.bestUci!);
      if (parsed != null && basePos.isLegal(parsed)) return parsed;
    }
    final ctx = EvaluationContext(
      id: StringId('mistake-hint-${item.id}'),
      variant: Variant.standard,
      initialPosition: basePos,
    );
    _evaluatorSub?.close();
    _evaluatorSub = ref.listen(positionEvaluatorProvider(ctx), (_, _) {});
    final evaluator = ref.read(positionEvaluatorProvider(ctx).notifier);
    final budget = ref.read(engineBudgetProvider);
    try {
      final eval = await _evalPos(
        evaluator: evaluator,
        id: ctx.id,
        position: basePos,
        threads: budget.analysisThreads(1),
      );
      return eval?.bestMove;
    } finally {
      evaluator.stop();
    }
  }

  Future<LocalEval?> _evalPos({
    required PositionEvaluator evaluator,
    required StringId id,
    required Position position,
    required int threads,
  }) async {
    final work = EvalWork(
      id: id,
      variant: Variant.standard,
      threads: threads,
      searchTime: const Duration(milliseconds: 1800),
      multiPv: 1,
      threatMode: false,
      initialPosition: position,
      steps: const IListConst([]),
    );
    final completer = Completer<LocalEval?>();
    LocalEval? latest;
    StreamSubscription<EvalResult>? sub;
    final timer = Timer(const Duration(milliseconds: 2200), () {
      if (!completer.isCompleted) {
        evaluator.stop();
        completer.complete(latest);
      }
    });
    sub = evaluator
        .evaluate(work)
        .listen(
          (r) {
            latest = r.$2;
            if (r.$2.depth >= 10 && !completer.isCompleted) {
              evaluator.stop();
              completer.complete(latest);
            }
          },
          onError: (_) {
            if (!completer.isCompleted) completer.complete(latest);
          },
          onDone: () {
            if (!completer.isCompleted) completer.complete(latest);
          },
        );
    final res = await completer.future;
    timer.cancel();
    await sub.cancel();
    return res;
  }

  Position _parseFen(String fen) {
    try {
      return Chess.fromSetup(Setup.parseFen(fen));
    } catch (_) {
      return Chess.initial;
    }
  }
}
