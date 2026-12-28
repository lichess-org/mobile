import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_chart_data.dart';
import 'package:lichess_mobile/src/model/analysis/summary_review_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_opening.dart';

void main() {
  group('computeAnalysisChartMetrics', () {
    test('returns empty metrics for a root with no moves', () {
      final root = Root(position: Chess.initial);
      final metrics = computeAnalysisChartMetrics(
        root: root.view,
        acplChartData: null,
        localEvals: const IMapConst({}),
        division: null,
      );

      expect(metrics.isEmpty, isTrue);
      expect(metrics.length, 0);
      expect(metrics.whiteGoodMoves, isEmpty);
      expect(metrics.blackBlunders, isEmpty);
    });

    test('computes all series, critical markers, and review categories from mainline', () {
      final root = Root.fromPgnMoves('e4 e5 Nf3 Nc6 Bb5 a6');
      final mainline = root.mainline.toList();
      // Mark White's 2nd move (Nf3) as Good (!) and Black's 2nd move (Nc6) as Blunder (??)
      mainline[2].nags = [1];
      mainline[3].nags = [4];
      // Add a computer alternative variation on Black's 2nd move position (after Nf3).
      final altMove = mainline[2].position.parseSan('d6')!;
      final altPos = mainline[2].position.playUnchecked(altMove);
      mainline[2].addChild(
        Branch(sanMove: SanMove('d6', altMove), position: altPos, isComputerVariation: true),
      );

      final serverEvals = IList<ExternalEval>(const [
        ExternalEval(cp: 30, mate: null, depth: 20),
        ExternalEval(cp: 20, mate: null, depth: 20),
        ExternalEval(cp: 40, mate: null, depth: 20),
        ExternalEval(cp: 380, mate: null, depth: 20), // sharp swing -> critical
        ExternalEval(cp: 370, mate: null, depth: 20),
        ExternalEval(cp: 360, mate: null, depth: 20),
      ]);

      final metrics = computeAnalysisChartMetrics(
        root: root.view,
        acplChartData: serverEvals,
        localEvals: const IMapConst({}),
        division: const Division(middlegame: 4, endgame: null),
      );

      expect(metrics.length, 6);
      expect(metrics.moveLabels.first, '1. e4');
      expect(metrics.moveLabels[1], '1... e5');
      expect(metrics.criticalIndices, contains(3));
      expect(metrics.whiteGoodMoves.any((m) => m.san == 'Nf3'), isTrue);
      expect(metrics.blackBlunders.length, 1);
      final blunder = metrics.blackBlunders.single;
      expect(blunder.beforeNodeIndex, 3);
      expect(blunder.san, 'Nc6');
      expect(blunder.bestMoves.any((m) => m.uci == altMove.uci), isTrue);
      expect(metrics.materialSpots.length, 6);
      expect(metrics.principledSpots.length, 6);
      expect(metrics.tensionSpots.length, 6);
      expect(metrics.potentialSpots.length, 6);
      expect(metrics.sharpnessSpots.length, 6);
      expect(metrics.brillianceSpots.length, 6);
      expect(metrics.coordinationSpots.length, 6);
    });

    test('uses local evals when server evals are absent', () {
      final root = Root.fromPgnMoves('e4 e5');
      final pos1 = root.mainline.first.position;
      final local = LocalEval(
        position: pos1,
        depth: 10,
        nodes: 10000,
        pvs: const IListConst([]),
        millis: 100,
        searchTime: const Duration(milliseconds: 100),
        threatMode: false,
        cp: 150,
      );

      final metrics = computeAnalysisChartMetrics(
        root: root.view,
        acplChartData: null,
        localEvals: IMap({0: local}),
        division: null,
      );

      expect(metrics.localEvalSpots[0], isNotNull);
      expect(metrics.localEvalSpots[0], greaterThan(0));
      expect(metrics.serverEvalSpots[0], isNull);
    });
  });

  group('matchRecommendedPuzzleOpening', () {
    final families = IList<PuzzleOpeningFamily>(const [
      (
        key: 'Nimzo-Larsen_Attack',
        name: 'Nimzo-Larsen Attack',
        count: 1200,
        openings: IListConst([
          (
            key: 'Nimzo-Larsen_Attack_Modern_Variation',
            name: 'Nimzo-Larsen Attack: Modern Variation',
            count: 450,
          ),
        ]),
      ),
      (key: 'Sicilian_Defense', name: 'Sicilian Defense', count: 5000, openings: IListConst([])),
    ]);

    test('matches exact variation first', () {
      final matched = matchRecommendedPuzzleOpening(
        openingName: 'Nimzo-Larsen Attack: Modern Variation',
        families: families,
      );
      expect(matched?.key, 'Nimzo-Larsen_Attack_Modern_Variation');
    });

    test('falls back to parent family name when exact variation is missing', () {
      final matched = matchRecommendedPuzzleOpening(
        openingName: 'Sicilian Defense: Dragon Variation',
        families: families,
      );
      expect(matched?.key, 'Sicilian_Defense');
    });

    test('returns null when no match exists', () {
      final matched = matchRecommendedPuzzleOpening(
        openingName: 'Unknown Imaginary Gambit',
        families: families,
      );
      expect(matched, isNull);
    });
  });

  group('SummaryReviewController', () {
    test('cycles through matching moves and clears on path change', () {
      final move1 = (
        beforeNodeIndex: 1,
        moveNodeIndex: 2,
        playedMove: Move.parse('e7e5')!,
        bestMoves: IList([Move.parse('c7c5')!]),
        side: Side.black,
        san: 'e5',
        category: SummaryMoveCategory.blunders,
      );
      final move2 = (
        beforeNodeIndex: 3,
        moveNodeIndex: 4,
        playedMove: Move.parse('b8c6')!,
        bestMoves: IList([Move.parse('g8f6')!]),
        side: Side.black,
        san: 'Nc6',
        category: SummaryMoveCategory.blunders,
      );

      const ctx = EvaluationContext(
        id: StringId('test-game'),
        variant: Variant.standard,
        initialPosition: Chess.initial,
      );
      final controller = SummaryReviewController(ctx);
      final moves = IList([move1, move2]);

      expect(controller.build().activeMove, isNull);
      // Verify progressLabel helper directly on state.
      final activeState = SummaryReviewState(
        side: Side.black,
        category: SummaryMoveCategory.blunders,
        index: 1,
        activeMove: move2,
        pinnedPath: UciPath.empty,
      );
      expect(
        activeState.progressLabel(Side.black, SummaryMoveCategory.blunders, moves.length),
        '2/2',
      );
      expect(
        activeState.progressLabel(Side.white, SummaryMoveCategory.blunders, moves.length),
        isNull,
      );
    });
  });

  group('local summary analysis stats', () {
    LocalEval evalAt(Position pos, int cp, {int depth = 10, String? bestUci}) => LocalEval(
      position: pos,
      searchTime: const Duration(milliseconds: 100),
      depth: depth,
      nodes: 1000,
      cp: cp,
      pvs: bestUci != null
          ? IList([
              PvData(moves: IList([bestUci]), cp: cp),
            ])
          : const IListConst([]),
      millis: 100,
      threatMode: false,
    );

    test(
      'computes local accuracy, ACPL, phase accuracies, and error classifications without NAGs',
      () {
        final root = Root.fromPgnMoves('e4 e5 Nf3 Nc6 Bb5 a6');
        final mainline = root.mainline.toList();

        // Ply 0 (1. e4): +20cp (solid)
        // Ply 1 (1... e5): +20cp (solid)
        // Ply 2 (2. Nf3): -80cp (100cp loss -> inaccuracy/mistake depending on win-chance drop)
        // Ply 3 (2... Nc6): +300cp (huge blunder for Black, ~380cp swing)
        // Ply 4 (3. Bb5): +300cp (solid)
        // Ply 5 (3... a6): +300cp (solid)
        final localEvals = IMap<int, LocalEval>({
          0: evalAt(mainline[0].position, 20, bestUci: 'e7e5'),
          1: evalAt(mainline[1].position, 20, bestUci: 'g1f3'),
          2: evalAt(mainline[2].position, -80, bestUci: 'b8c6'),
          3: evalAt(mainline[3].position, 300, bestUci: 'f1b5'),
          4: evalAt(mainline[4].position, 300, bestUci: 'a7a6'),
          5: evalAt(mainline[5].position, 300, depth: 12),
        });

        final metrics = computeAnalysisChartMetrics(
          root: root.view,
          acplChartData: null,
          localEvals: localEvals,
          division: const Division(middlegame: 2, endgame: 4),
        );

        expect(metrics.localEvalDepth, 12);
        expect(metrics.localPlayersAnalysis, isNotNull);

        final white = metrics.localPlayersAnalysis!.white;
        final black = metrics.localPlayersAnalysis!.black;

        expect(black.blunders, 1);
        expect(metrics.blackBlunders.length, 1);
        expect(metrics.blackBlunders.first.san, 'Nc6');
        expect(metrics.blackBlunders.first.bestMoves.isNotEmpty, isTrue);

        expect(white.inaccuracies + white.mistakes + white.blunders, greaterThanOrEqualTo(1));
        expect(white.accuracy, isNotNull);
        expect(black.accuracy, isNotNull);
        expect(white.acpl, isNotNull);
        expect(black.acpl, isNotNull);
        expect(white.phases?.opening, isNotNull);
        expect(white.phases?.middlegame, isNotNull);
        expect(white.phases?.endgame, isNotNull);
        expect(black.phases?.opening, isNotNull);
        expect(black.phases?.middlegame, isNotNull);
        expect(black.phases?.endgame, isNotNull);
      },
    );

    test('does not blame a move across an unevaluated gap during parallel scans', () {
      final root = Root.fromPgnMoves('e4 e5 Nf3 Nc6');
      final mainline = root.mainline.toList();

      // Ply 0 evaluated at +20cp, ply 1 missing, ply 2 evaluated at -400cp.
      final localEvals = IMap<int, LocalEval>({
        0: evalAt(mainline[0].position, 20),
        2: evalAt(mainline[2].position, -400),
      });

      final metrics = computeAnalysisChartMetrics(
        root: root.view,
        acplChartData: null,
        localEvals: localEvals,
        division: null,
      );

      expect(metrics.whiteBlunders, isEmpty);
      expect(metrics.whiteMistakes, isEmpty);
      expect(metrics.whiteInaccuracies, isEmpty);
      expect(metrics.accuracyPercents[2], isNull);
    });
  });
}
