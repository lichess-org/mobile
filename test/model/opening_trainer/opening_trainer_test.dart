import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:fake_async/fake_async.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/engine/work.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer_repository.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_controller.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_models.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_progress.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_repository.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';

import '../../binding.dart';
import '../../test_container.dart';

const _sicilianNajdorf = OpeningLine(
  eco: 'B90',
  name: 'Sicilian Defense: Najdorf Variation',
  epd: 'rnbqkb1r/1p2pppp/p2p1n2/8/3NP3/2N5/PPP2PPP/R1BQKB1R w KQkq -',
  pgnMoves: '1. e4 c5 2. Nf3 d6 3. d4 cxd4 4. Nxd4 Nf6 5. Nc3 a6',
  uciMoves: 'e2e4 c7c5 g1f3 d7d6 d2d4 c5d4 f3d4 g8f6 b1c3 a7a6',
);

const _shortLine = OpeningLine(
  eco: 'C20',
  name: "King's Pawn Game: Wayward Queen Attack",
  epd: 'rnbqkbnr/pppp1ppp/8/4p2Q/4P3/8/PPPP1PPP/RNB1KBNR b KQkq -',
  pgnMoves: '1. e4 e5 2. Qh5',
  uciMoves: 'e2e4 e7e5 d1h5',
);

const _italianFamily = OpeningLine(
  eco: 'C50',
  name: 'Italian Game',
  epd: 'r1bqkbnr/pppp1ppp/2n5/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R b KQkq -',
  pgnMoves: '1. e4 e5 2. Nf3 Nc6 3. Bc4',
  uciMoves: 'e2e4 e7e5 g1f3 b8c6 f1c4',
);

/// Minimal in-memory move tree harness matching `AnalysisController` callbacks.
class _FakeBoardHost() {
  final Map<UciPath, List<Move>> paths = {UciPath.empty: <Move>[]};
  UciPath currentPath = UciPath.empty;
  int requestEvalCalls = 0;
  int exitCalls = 0;

  List<Move> get currentMoves => paths[currentPath] ?? const [];

  Position get currentPosition {
    Position pos = Chess.initial;
    for (final move in currentMoves) {
      pos = pos.playUnchecked(move);
    }
    return pos;
  }

  OpeningTrainerCallbacks callbacks() => OpeningTrainerCallbacks(
    playMove: (move) {
      final nextMoves = [...currentMoves, move];
      final nextPath = currentPath + UciCharPair.fromMove(move);
      paths[nextPath] = nextMoves;
      currentPath = nextPath;
    },
    jumpToPath: (path) {
      currentPath = paths.containsKey(path) ? path : UciPath.empty;
    },
    getCurrentPosition: () => currentPosition,
    getCurrentPath: () => currentPath,
    getMovesOnPath: (path) => (paths[path] ?? const <Move>[]).lock,
    getCurrentNodeEval: () => null,
    onRequestEval: () => requestEvalCalls++,
    onExit: () => exitCalls++,
  );
}

class _FakeExplorerRepository() implements OpeningExplorerRepository {
  @override
  Future<OpeningExplorerEntry> getMasterDatabase(
    String fen, {
    DateTime? since,
    DateTime? until,
    bool withGames = true,
    Future<void>? abortTrigger,
  }) async {
    return const OpeningExplorerEntry(
      white: 100,
      draws: 100,
      black: 100,
      moves: IListConst([
        OpeningMove(uci: 'b8c6', san: 'Nc6', white: 60, draws: 50, black: 40, averageRating: 2500),
        OpeningMove(uci: 'g8f6', san: 'Nf6', white: 20, draws: 20, black: 10, averageRating: 2500),
      ]),
      topGames: IListConst([]),
      recentGames: IListConst([]),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePositionEvaluator(super.context) extends PositionEvaluator {
  final List<StreamController<EvalResult>> streams = [];
  final List<EvalWork> works = [];

  @override
  EngineEvaluationState build() => PositionEvaluator.defaultState;

  @override
  Stream<EvalResult> evaluate(EvalWork work) {
    final controller = StreamController<EvalResult>.broadcast();
    streams.add(controller);
    works.add(work);
    return controller.stream.where((result) => result.$1 == work);
  }

  void emitEval(
    int workIndex, {
    required Position position,
    required List<String> moves,
    int? cp = 20,
    int depth = 12,
  }) {
    final work = works[workIndex];
    final eval = LocalEval(
      position: position,
      depth: depth,
      nodes: 50000,
      pvs: IList([PvData(moves: IList(moves), cp: cp)]),
      millis: 80,
      searchTime: const Duration(milliseconds: 80),
      threatMode: false,
      cp: cp,
    );
    streams[workIndex].add((work, eval));
  }
}

void main() {
  TestLichessBinding.ensureInitialized();

  group('OpeningLine & repository helpers', () {
    test('parses family, variation, ply count, and suggested side', () {
      expect(_sicilianNajdorf.familyName, 'Sicilian Defense');
      expect(_sicilianNajdorf.variationName, 'Najdorf Variation');
      expect(_sicilianNajdorf.plyCount, 10);
      expect(_sicilianNajdorf.suggestedSide, Side.black);

      expect(_shortLine.plyCount, 3);
      expect(_shortLine.suggestedSide, Side.white);

      expect(_italianFamily.familyName, 'Italian Game');
      expect(_italianFamily.variationName, isNull);
    });

    test('exports minimal PGN with ECO and Opening headers', () {
      final pgn = _italianFamily.toPgn();
      expect(pgn, contains('[ECO "C50"]'));
      expect(pgn, contains('[Opening "Italian Game"]'));
      expect(pgn, contains('1. e4 e5 2. Nf3 Nc6 3. Bc4'));
    });

    test('parses legal moves from starting position', () {
      final moves = _shortLine.parseMoves();
      expect(moves.map((m) => m.uci).toList(), ['e2e4', 'e7e5', 'd1h5']);
    });

    test('groups families and matches lines by EPD, exact name, and family fallback', () {
      final lines = [_sicilianNajdorf, _shortLine, _italianFamily].lock;
      final families = groupOpeningFamilies(lines);
      expect(families.length, 3);
      expect(families.map((f) => f.name).toList(), [
        'Italian Game',
        "King's Pawn Game",
        'Sicilian Defense',
      ]);

      expect(
        matchOpeningLine(lines: lines, openingName: 'Italian Game: Giuoco Piano'),
        _italianFamily,
      );
      expect(
        matchOpeningLine(lines: lines, openingName: 'Sicilian Defense: Najdorf Variation'),
        _sicilianNajdorf,
      );
      expect(matchOpeningLine(lines: lines, fen: '${_shortLine.epd} 1 2'), _shortLine);
    });
  });

  group('OpeningLineProgress spaced repetition', () {
    test('advances intervals 1d -> 3d -> 7d -> 14d on clean runs and resets on mistake', () {
      final t0 = DateTime.utc(2026, 1, 1);
      var p = OpeningLineProgress.initial(accuracy: 100, mistakes: 0, now: t0);
      expect(p.attempts, 1);
      expect(p.cleanStreak, 1);
      expect(p.intervalDays, 1);
      expect(p.isDue(t0.add(const Duration(hours: 23))), isFalse);
      expect(p.isDue(t0.add(const Duration(days: 1))), isTrue);

      final t1 = t0.add(const Duration(days: 1));
      p = p.recordAttempt(accuracy: 100, mistakes: 0, now: t1);
      expect(p.intervalDays, 3);
      expect(p.cleanStreak, 2);

      final t2 = t1.add(const Duration(days: 3));
      p = p.recordAttempt(accuracy: 100, mistakes: 0, now: t2);
      expect(p.intervalDays, 7);
      expect(p.cleanStreak, 3);

      final t3 = t2.add(const Duration(days: 7));
      p = p.recordAttempt(accuracy: 100, mistakes: 0, now: t3);
      expect(p.intervalDays, 14);
      expect(p.cleanStreak, 4);

      final t4 = t3.add(const Duration(days: 14));
      p = p.recordAttempt(accuracy: 50, mistakes: 1, now: t4);
      expect(p.intervalDays, 1);
      expect(p.cleanStreak, 0);
      expect(p.bestAccuracy, 100);
      expect(p.attempts, 5);
    });

    test('round-trips through JSON', () {
      final now = DateTime.utc(2026, 6, 15, 12);
      final original = OpeningLineProgress.initial(accuracy: 80, mistakes: 1, now: now);
      final decoded = OpeningLineProgress.fromJson(original.toJson());
      expect(decoded.attempts, original.attempts);
      expect(decoded.bestAccuracy, original.bestAccuracy);
      expect(decoded.cleanStreak, original.cleanStreak);
      expect(decoded.intervalIndex, original.intervalIndex);
      expect(decoded.nextDue, original.nextDue);
    });
  });

  group('OpeningTrainerController (inline AnalysisScreen mode)', () {
    test(
      'reverts wrong in-book move, handles hint, transitions out of book, and takes back into book',
      () {
        fakeAsync((async) {
          final evalContext = openingTrainerEvalContext(_shortLine);
          final host = _FakeBoardHost();
          late _FakePositionEvaluator fakeEvaluator;
          final container = ProviderContainer(
            overrides: [
              engineBudgetProvider.overrideWithValue(
                const EngineBudget(maxMemoryInMb: 256, maxCores: 4),
              ),
              positionEvaluatorProvider(evalContext)
                  .overrideWith(() => fakeEvaluator = _FakePositionEvaluator(evalContext)),
            ],
          );
          addTearDown(container.dispose);

          final provider = openingTrainerControllerProvider(evalContext);
          final sub = container.listen(provider, (_, _) {});
          addTearDown(sub.close);

          container
              .read(provider.notifier)
              .start(
                const OpeningTrainerArgs(line: _shortLine, side: Side.white),
                host.callbacks(),
              );

          expect(container.read(provider).isActive, isTrue);
          expect(container.read(provider).showEngineSpoilers, isFalse);

          // Wrong move reverts after brief delay.
          container.read(provider.notifier).onUserMove(Move.parse('d2d4')!);
          async.elapse(const Duration(milliseconds: 50));
          expect(container.read(provider).mistakes, 1);
          expect(container.read(provider).feedback, OpeningTrainerFeedback.incorrect);

          async.elapse(const Duration(milliseconds: 500));
          expect(container.read(provider).currentPly, 0);
          expect(container.read(provider).phase, OpeningTrainerPhase.inBook);

          // Hint circles e2 without arrow.
          container.read(provider.notifier).requestHint();
          expect(container.read(provider).hintUsed, isTrue);
          expect(container.read(provider).hintSquare, Square.e2);
          expect(container.read(provider).bestMoveArrow, isNull);

          // Correct move e4 plays and opponent replies e5.
          container.read(provider.notifier).onUserMove(Move.parse('e2e4')!);
          expect(container.read(provider).currentPly, 1);
          expect(container.read(provider).feedback, OpeningTrainerFeedback.good);

          async.elapse(const Duration(milliseconds: 1100));
          expect(container.read(provider).currentPly, 2);
          expect(container.read(provider).inBook, isTrue);

          // Final book move Qh5 completes the line and transitions to Stockfish mode.
          container.read(provider.notifier).onUserMove(Move.parse('d1h5')!);
          expect(container.read(provider).inBook, isFalse);
          expect(container.read(provider).bookSummary, isNotNull);
          expect(container.read(provider).bookSummary!.totalUserPlies, 2);
          expect(container.read(provider).bookSummary!.cleanPlies, 1);
          expect(container.read(provider).bookSummary!.mistakes, 1);
          expect(container.read(provider).bookSummary!.roundedAccuracy, 50);

          // Progress is persisted in openingTrainerProgressProvider.
          final saved = container
              .read(openingTrainerProgressProvider.notifier)
              .forLine(_shortLine, Side.white);
          expect(saved, isNotNull);
          expect(saved!.attempts, 1);
          expect(saved.bestAccuracy, 50.0);
          expect(saved.cleanStreak, 0);

          // Stockfish is invoked for the opponent's first out-of-book reply.
          async.elapse(const Duration(milliseconds: 50));
          expect(fakeEvaluator.works, isNotEmpty);
          fakeEvaluator.emitEval(
            0,
            position: container.read(provider).currentPosition!,
            moves: const ['b8c6'],
          );
          async.elapse(const Duration(milliseconds: 1100));
          expect(container.read(provider).phase, OpeningTrainerPhase.outOfBook);
          expect(container.read(provider).currentPly, 4);
          expect(host.currentMoves.last.uci, 'b8c6');

          // Taking back steps 2 plies to White's previous turn (ply 2), re-enters book mode,
          // keeps the move tree intact, and preserves recorded mistakes.
          final treeSizeBeforeTakeBack = host.paths.length;
          container.read(provider.notifier).takeBack();
          expect(container.read(provider).currentPly, 2);
          expect(container.read(provider).inBook, isTrue);
          expect(container.read(provider).phase, OpeningTrainerPhase.inBook);
          expect(container.read(provider).mistakes, 1);
          expect(host.paths.length, treeSizeBeforeTakeBack);

          // Toggling engine spoilers flips state and requests analysis evaluation.
          container.read(provider.notifier).toggleEngineSpoilers();
          expect(container.read(provider).showEngineSpoilers, isTrue);
          expect(host.requestEvalCalls, 1);

          // Stopping exits cleanly and notifies host.
          container.read(provider.notifier).stop();
          expect(container.read(provider).isActive, isFalse);
          expect(host.exitCalls, 1);
        });
      },
    );

    test('restarts from ply 0 in book when launched from a completed line', () {
      final evalContext = openingTrainerEvalContext(_shortLine);
      final host = _FakeBoardHost();
      final container = ProviderContainer(
        overrides: [
          engineBudgetProvider.overrideWithValue(
            const EngineBudget(maxMemoryInMb: 256, maxCores: 4),
          ),
          positionEvaluatorProvider(evalContext)
              .overrideWith(() => _FakePositionEvaluator(evalContext)),
        ],
      );
      addTearDown(container.dispose);

      // Move host to the exact end of _shortLine (ply 3).
      final callbacks = host.callbacks();
      for (final move in _shortLine.parseMoves()) {
        callbacks.playMove(move);
      }
      expect(host.currentMoves.length, 3);

      final provider = openingTrainerControllerProvider(evalContext);
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);

      container
          .read(provider.notifier)
          .start(
            const OpeningTrainerArgs(line: _shortLine, side: Side.white),
            callbacks,
            startFromCurrentPath: true,
          );

      // Should restart at ply 0 in book mode and hint e2 (the opening line move).
      expect(container.read(provider).currentPly, 0);
      expect(container.read(provider).inBook, isTrue);
      expect(container.read(provider).phase, OpeningTrainerPhase.inBook);

      container.read(provider.notifier).requestHint();
      expect(container.read(provider).hintUsed, isTrue);
      expect(container.read(provider).hintSquare, Square.e2);

      // Using "See best" while in book should advance without incrementing mistakes.
      container.read(provider.notifier).seeBestMove();
      expect(container.read(provider).currentPly, 1);
      expect(container.read(provider).mistakes, 0);
      expect(container.read(provider).cleanBookPlies, 0);
    });

    test('uses top Explorer move for hint before Stockfish when out of exact line', () {
      fakeAsync((async) {
        final evalContext = openingTrainerEvalContext(_shortLine);
        final host = _FakeBoardHost();
        late _FakePositionEvaluator fakeEvaluator;
        final container = ProviderContainer(
          overrides: [
            isDeviceOnlineProvider.overrideWithValue(true),
            engineBudgetProvider.overrideWithValue(
              const EngineBudget(maxMemoryInMb: 256, maxCores: 4),
            ),
            positionEvaluatorProvider(evalContext)
                .overrideWith(() => fakeEvaluator = _FakePositionEvaluator(evalContext)),
            openingExplorerRepositoryProvider.overrideWithValue(_FakeExplorerRepository()),
          ],
        );
        addTearDown(container.dispose);

        final callbacks = host.callbacks();
        final provider = openingTrainerControllerProvider(evalContext);
        final sub = container.listen(provider, (_, _) {});
        addTearDown(sub.close);

        // Start as Black with Masters DB enabled, let opponent's opening move be overridden by
        // manually moving to a deviated position (1. e4 e5 2. Nf3) where _shortLine is over/diverged.
        container
            .read(provider.notifier)
            .start(
              const OpeningTrainerArgs(
                line: _shortLine,
                side: Side.black,
                explorerSource: .masters,
              ),
              callbacks,
            );
        callbacks.playMove(Move.parse('e2e4')!);
        callbacks.playMove(Move.parse('e7e5')!);
        callbacks.playMove(Move.parse('g1f3')!);
        container.read(provider.notifier).syncWithCurrentPath();
        expect(container.read(provider).inBook, isFalse);
        fakeEvaluator.works.clear();

        // Request hint: should pick top Explorer move b8c6 (square b8) without calling Stockfish.
        container.read(provider.notifier).requestHint();
        async.elapse(const Duration(milliseconds: 50));
        expect(container.read(provider).hintUsed, isTrue);
        expect(container.read(provider).hintSquare, Square.b8);

        // See best move should play b8c6 without calling Stockfish for Black's hint/move.
        container.read(provider.notifier).seeBestMove();
        async.elapse(const Duration(milliseconds: 50));
        expect(host.currentMoves.last.uci, 'b8c6');
        expect(fakeEvaluator.works.every((w) => w.initialPosition.turn == Side.white), isTrue);
      });
    });

    test('persists progress via openingTrainerProgressProvider', () async {
      final container = await makeContainer();
      final notifier = container.read(openingTrainerProgressProvider.notifier);
      await notifier.resetAll();

      final now = DateTime.utc(2026, 12, 1);
      await notifier.recordAttempt(
        line: _shortLine,
        side: Side.white,
        accuracy: 100,
        mistakes: 0,
        now: now,
      );

      final saved = notifier.forLine(_shortLine, Side.white);
      expect(saved, isNotNull);
      expect(saved!.cleanStreak, 1);
      expect(saved.intervalDays, 1);
      expect(notifier.isLineDue(_shortLine, now.add(const Duration(days: 2))), isTrue);
    });

    test('toggles and persists favorite openings', () async {
      final container = await makeContainer();
      final notifier = container.read(openingTrainerFavoritesProvider.notifier);
      await notifier.clearAll();

      expect(notifier.isFavorite(_shortLine), isFalse);
      await notifier.toggle(_shortLine);
      expect(notifier.isFavorite(_shortLine), isTrue);
      expect(container.read(openingTrainerFavoritesProvider).contains(_shortLine.id), isTrue);

      final container2 = await makeContainer();
      expect(container2.read(openingTrainerFavoritesProvider).contains(_shortLine.id), isTrue);

      await container2.read(openingTrainerFavoritesProvider.notifier).toggle(_shortLine);
      expect(container2.read(openingTrainerFavoritesProvider).contains(_shortLine.id), isFalse);
    });

    test('toggles and persists move tree visibility preference', () async {
      final container = await makeContainer();
      expect(container.read(openingTrainerShowMoveTreeProvider), isTrue);

      await container.read(openingTrainerShowMoveTreeProvider.notifier).toggle();
      expect(container.read(openingTrainerShowMoveTreeProvider), isFalse);

      final container2 = await makeContainer();
      expect(container2.read(openingTrainerShowMoveTreeProvider), isFalse);

      await container2.read(openingTrainerShowMoveTreeProvider.notifier).toggle();
      expect(container2.read(openingTrainerShowMoveTreeProvider), isTrue);
    });
  });
}
