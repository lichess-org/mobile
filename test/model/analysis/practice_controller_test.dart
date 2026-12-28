import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:fake_async/fake_async.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/analysis/practice_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/engine/work.dart';

import '../../binding.dart';
import '../../test_container.dart';

const _testContext = EvaluationContext(
  id: StringId('practice_test'),
  variant: Variant.standard,
  initialPosition: Chess.initial,
);

class _FakePositionEvaluator(super.context) extends PositionEvaluator {
  final List<StreamController<EvalResult>> streams = [];
  final List<EvalWork> works = [];
  int stopCount = 0;

  @override
  EngineEvaluationState build() => PositionEvaluator.defaultState;

  @override
  Stream<EvalResult> evaluate(EvalWork work) {
    final controller = StreamController<EvalResult>.broadcast();
    streams.add(controller);
    works.add(work);
    return controller.stream.where((result) => result.$1 == work);
  }

  @override
  void stop() {
    stopCount++;
    super.stop();
  }

  void emitEval(
    int workIndex, {
    required Position position,
    required List<String> moves,
    int? cp = 30,
    int? mate,
    int depth = 12,
  }) {
    final work = works[workIndex];
    final eval = LocalEval(
      position: position,
      depth: depth,
      nodes: 100000,
      pvs: IList([PvData(moves: IList(moves), cp: cp, mate: mate)]),
      millis: 100,
      searchTime: const Duration(milliseconds: 100),
      threatMode: false,
      cp: cp,
      mate: mate,
    );
    streams[workIndex].add((work, eval));
  }
}

class _BoardHarness() {
  final List<Position> history = [Chess.initial];
  final List<Move> playedMoves = [];
  int exitCalls = 0;
  ClientEval? currentEval;

  Position get position => history.last;
  UciPath get path => UciPath.fromUciMoves(playedMoves.map((m) => m.uci));

  PracticeSessionCallbacks callbacks() => PracticeSessionCallbacks(
    playMove: (move) {
      playedMoves.add(move);
      history.add(history.last.playUnchecked(move));
    },
    undoLastMove: () {
      if (playedMoves.isNotEmpty) {
        playedMoves.removeLast();
        history.removeLast();
      }
    },
    getCurrentPosition: () => history.last,
    getCurrentPath: () => path,
    getCurrentNodeEval: () => currentEval,
    onExit: () => exitCalls++,
  );
}

void main() {
  TestLichessBinding.ensureInitialized();

  late _FakePositionEvaluator fakeEvaluator;

  Future<ProviderContainer> makeTestContainer() => makeContainer(
    overrides: {
      positionEvaluatorProvider(_testContext): positionEvaluatorProvider(_testContext)
          .overrideWith(() => fakeEvaluator = _FakePositionEvaluator(_testContext)),
    },
  );

  ProviderContainer makeFakeAsyncContainer() => ProviderContainer(
    overrides: [
      engineBudgetProvider.overrideWithValue(const EngineBudget(maxMemoryInMb: 256, maxCores: 4)),
      positionEvaluatorProvider(_testContext)
          .overrideWith(() => fakeEvaluator = _FakePositionEvaluator(_testContext)),
    ],
  );

  test('Uses multiPv: 1 and ponders opponent reply after baseline completes', () async {
    final container = await makeTestContainer();
    final sub = container.listen(practiceControllerProvider(_testContext), (_, _) {});
    addTearDown(sub.close);

    final harness = _BoardHarness();
    final notifier = container.read(practiceControllerProvider(_testContext).notifier);
    notifier.start(harness.callbacks());

    expect(fakeEvaluator.works.length, 1);
    expect(fakeEvaluator.works[0].multiPv, 1);

    // Emit baseline eval at target depth (12 in debug).
    fakeEvaluator.emitEval(0, position: Chess.initial, moves: ['e2e4', 'e7e5']);
    await Future<void>.delayed(Duration.zero);

    // Engine immediately starts pondering the position after e2e4 with multiPv: 1.
    expect(fakeEvaluator.works.length, 2);
    expect(fakeEvaluator.works[1].multiPv, 1);
    expect(
      fakeEvaluator.works[1].position.fen,
      Chess.initial.playUnchecked(Move.parse('e2e4')!).fen,
    );
  });

  test('Get a hint circles only the piece origin and switches hintUsed on', () async {
    final container = await makeTestContainer();
    final sub = container.listen(practiceControllerProvider(_testContext), (_, _) {});
    addTearDown(sub.close);

    final harness = _BoardHarness();
    final notifier = container.read(practiceControllerProvider(_testContext).notifier);
    notifier.start(harness.callbacks());

    fakeEvaluator.emitEval(0, position: Chess.initial, moves: ['e2e4']);
    await Future<void>.delayed(Duration.zero);

    notifier.requestHint();

    expect(sub.read().hintUsed, isTrue);
    expect(sub.read().hintSquare, Square.e2);
    expect(sub.read().bestMoveArrow, isNull);
  });

  test('Get a hint waits while computing best move if no eval yet', () async {
    final container = await makeTestContainer();
    final sub = container.listen(practiceControllerProvider(_testContext), (_, _) {});
    addTearDown(sub.close);

    final harness = _BoardHarness();
    final notifier = container.read(practiceControllerProvider(_testContext).notifier);
    notifier.start(harness.callbacks());

    notifier.requestHint();
    expect(sub.read().phase, PracticePhase.computingBestMove);
    expect(sub.read().hintUsed, isFalse);

    fakeEvaluator.emitEval(0, position: Chess.initial, moves: ['d2d4'], cp: 25);
    await Future<void>.delayed(Duration.zero);

    expect(sub.read().phase, PracticePhase.waitingForUser);
    expect(sub.read().hintUsed, isTrue);
    expect(sub.read().hintSquare, Square.d2);
    expect(sub.read().bestMoveArrow, isNull);
  });

  test(
    'Alternative move reuses shallow baseline (no baseline re-search) and caches result',
    () async {
      final container = await makeTestContainer();
      final sub = container.listen(practiceControllerProvider(_testContext), (_, _) {});
      addTearDown(sub.close);

      final harness = _BoardHarness();
      final notifier = container.read(practiceControllerProvider(_testContext).notifier);
      notifier.start(harness.callbacks());

      // Emit shallow (depth 8, >= minDepth 6, < targetDepth 12) baseline eval.
      fakeEvaluator.emitEval(0, position: Chess.initial, moves: ['e2e4'], depth: 8);
      await Future<void>.delayed(Duration.zero);

      notifier.requestHint();
      expect(sub.read().hintUsed, isTrue);

      // User plays a bad move (g2g4). Should NOT re-search initial position.
      final badMove = Move.parse('g2g4')!;
      final moveFuture = notifier.onUserMove(badMove);
      await Future<void>.delayed(Duration.zero);

      expect(fakeEvaluator.works.length, 2);
      expect(fakeEvaluator.works[1].multiPv, 1);
      expect(fakeEvaluator.works[1].position.fen, Chess.initial.playUnchecked(badMove).fen);

      final afterBad = Chess.initial.playUnchecked(badMove);
      fakeEvaluator.emitEval(1, position: afterBad, moves: ['d7d5'], cp: -180);
      await moveFuture;

      expect(harness.playedMoves, isEmpty);
      expect(sub.read().phase, PracticePhase.waitingForUser);
      expect(sub.read().feedback, PracticeFeedback.incorrect);
      expect(sub.read().hintUsed, isTrue);
      expect(sub.read().hintSquare, Square.e2);
    },
  );

  test('Good alternative move reuses move-check bestMove as reply with zero extra search', () {
    fakeAsync((async) {
      final container = makeFakeAsyncContainer();
      final sub = container.listen(practiceControllerProvider(_testContext), (_, _) {});

      final harness = _BoardHarness();
      final notifier = container.read(practiceControllerProvider(_testContext).notifier);
      notifier.start(harness.callbacks());
      async.flushMicrotasks();

      fakeEvaluator.emitEval(0, position: Chess.initial, moves: ['e2e4'], cp: 30, depth: 8);
      async.flushMicrotasks();

      final altMove = Move.parse('d2d4')!;
      notifier.onUserMove(altMove);
      async.flushMicrotasks();

      final afterD4 = Chess.initial.playUnchecked(altMove);
      // Only 1 search (index 1) checks d2d4 and already gives reply d7d5.
      expect(fakeEvaluator.works.length, 2);
      fakeEvaluator.emitEval(1, position: afterD4, moves: ['d7d5'], cp: 25);
      async.flushMicrotasks();

      expect(sub.read().feedback, PracticeFeedback.good);
      expect(sub.read().phase, PracticePhase.computerThinking);

      // Next user position (after d4 d5) starts warming during the 1s visual pause!
      final afterD4D5 = afterD4.playUnchecked(Move.parse('d7d5')!);
      expect(fakeEvaluator.works.length, 3);
      expect(fakeEvaluator.works[2].position.fen, afterD4D5.fen);

      async.elapse(const Duration(milliseconds: 500));
      expect(harness.playedMoves, [altMove]);

      async.elapse(const Duration(milliseconds: 600));
      expect(harness.playedMoves, [altMove, Move.parse('d7d5')!]);
      expect(sub.read().phase, PracticePhase.waitingForUser);
      expect(sub.read().feedback, PracticeFeedback.good);
      expect(sub.read().hintUsed, isFalse);

      sub.close();
      container.dispose();
    });
  });

  test('Best move reuses pondered reply and warms next position during 1s pause', () {
    fakeAsync((async) {
      final container = makeFakeAsyncContainer();
      final sub = container.listen(practiceControllerProvider(_testContext), (_, _) {});

      final harness = _BoardHarness();
      final notifier = container.read(practiceControllerProvider(_testContext).notifier);
      notifier.start(harness.callbacks());
      async.flushMicrotasks();

      // Baseline finds e2e4 (PV also has e7e5).
      fakeEvaluator.emitEval(0, position: Chess.initial, moves: ['e2e4', 'e7e5'], cp: 30);
      async.flushMicrotasks();

      // Ponder search runs for after-e2e4 and prefers c7c5.
      final e4Move = Move.parse('e2e4')!;
      final afterE4 = Chess.initial.playUnchecked(e4Move);
      fakeEvaluator.emitEval(1, position: afterE4, moves: ['c7c5'], cp: 20);
      async.flushMicrotasks();

      notifier.onUserMove(e4Move);
      async.flushMicrotasks();

      expect(sub.read().feedback, PracticeFeedback.good);
      expect(sub.read().phase, PracticePhase.computerThinking);

      // Should reuse pondered c7c5 and warm after-e4-c5 during the 1s pause.
      final afterE4C5 = afterE4.playUnchecked(Move.parse('c7c5')!);
      expect(fakeEvaluator.works.length, 3);
      expect(fakeEvaluator.works[2].position.fen, afterE4C5.fen);

      async.elapse(const Duration(milliseconds: 1100));
      expect(harness.playedMoves, [e4Move, Move.parse('c7c5')!]);
      expect(sub.read().phase, PracticePhase.waitingForUser);
      expect(sub.read().feedback, PracticeFeedback.good);

      sub.close();
      container.dispose();
    });
  });

  test('See best move plays move with green arrow and reuses PV reply', () {
    fakeAsync((async) {
      final container = makeFakeAsyncContainer();
      final sub = container.listen(practiceControllerProvider(_testContext), (_, _) {});

      final harness = _BoardHarness();
      final notifier = container.read(practiceControllerProvider(_testContext).notifier);
      notifier.start(harness.callbacks());
      async.flushMicrotasks();

      fakeEvaluator.emitEval(0, position: Chess.initial, moves: ['e2e4', 'c7c5'], cp: 30);
      async.flushMicrotasks();

      notifier.requestHint();
      notifier.seeBestMove();
      async.flushMicrotasks();

      final bestMove = Move.parse('e2e4')!;
      expect(harness.playedMoves, [bestMove]);
      expect(sub.read().bestMoveArrow, bestMove);
      expect(sub.read().hintSquare, isNull);
      expect(sub.read().feedback, PracticeFeedback.sawBestMove);
      expect(sub.read().phase, PracticePhase.computerThinking);

      async.elapse(const Duration(milliseconds: 1100));

      expect(harness.playedMoves, [bestMove, Move.parse('c7c5')!]);
      expect(sub.read().bestMoveArrow, isNull);
      expect(sub.read().hintUsed, isFalse);
      expect(sub.read().feedback, PracticeFeedback.none);
      expect(sub.read().phase, PracticePhase.waitingForUser);

      sub.close();
      container.dispose();
    });
  });

  test('Stop resets state and notifies onExit callback', () async {
    final container = await makeTestContainer();
    final sub = container.listen(practiceControllerProvider(_testContext), (_, _) {});
    addTearDown(sub.close);

    final harness = _BoardHarness();
    final notifier = container.read(practiceControllerProvider(_testContext).notifier);
    notifier.start(harness.callbacks());

    notifier.stop();
    expect(sub.read().isActive, isFalse);
    expect(harness.exitCalls, 1);
  });
}
