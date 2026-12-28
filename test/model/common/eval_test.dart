import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';

void main() {
  group('Eval.evalString (centipawn formatting)', () {
    test('formats small positive cp with sign', () {
      expect(const ExternalEval(cp: 50, mate: null).evalString, '+0.5');
    });

    test('formats small negative cp with sign', () {
      expect(const ExternalEval(cp: -120, mate: null).evalString, '-1.2');
    });

    test('formats zero cp without sign', () {
      expect(const ExternalEval(cp: 0, mate: null).evalString, '0.0');
    });

    test('returns "-" when both cp and mate are null', () {
      expect(const ExternalEval(cp: null, mate: null).evalString, '-');
    });

    test('formats mate with leading #', () {
      expect(const ExternalEval(cp: null, mate: 3).evalString, '#3');
      expect(const ExternalEval(cp: null, mate: -2).evalString, '#-2');
    });

    test('clamps very large positive cp to +99.0', () {
      expect(const ExternalEval(cp: 20000, mate: null).evalString, '+99.0');
    });

    test('clamps very large negative cp to -99.0', () {
      expect(const ExternalEval(cp: -20000, mate: null).evalString, '-99.0');
    });

    test('does not clamp cp at exactly +/-9900 boundary', () {
      expect(const ExternalEval(cp: 9900, mate: null).evalString, '+99.0');
      expect(const ExternalEval(cp: -9900, mate: null).evalString, '-99.0');
    });

    test('clamping does not affect mate scores', () {
      expect(const ExternalEval(cp: null, mate: 200).evalString, '#200');
      expect(const ExternalEval(cp: null, mate: -150).evalString, '#-150');
    });
  });

  group('arrow shapes', () {
    const bestColor = Color(0x66003088);
    const otherColor = Color(0x664A4A4A);

    test('scales alternative move arrows progressively thinner by rank even when equal', () {
      final moves = <MoveWithWinningChances>[
        (move: Move.parse('e2e4')!, winningChances: 0.2),
        (move: Move.parse('d2d4')!, winningChances: 0.2),
        (move: Move.parse('c2c4')!, winningChances: 0.2),
        (move: Move.parse('g1f3')!, winningChances: 0.2),
        (move: Move.parse('b1c3')!, winningChances: 0.2),
      ].lock;

      final arrows = computeBestMoveShapes(
        moves,
        Side.white,
        PieceSet.merida.assets,
        bestMoveColor: bestColor,
        nextBestMovesColor: otherColor,
      ).whereType<Arrow>().toList();

      expect(arrows, hasLength(5));
      for (var i = 0; i < arrows.length - 1; i++) {
        expect(arrows[i].scale, greaterThan(arrows[i + 1].scale));
      }
      expect(arrows[0].scale, 1.0);
    });

    test('computeBestMovePvShapes draws follow-up moves only and stops on illegal moves', () {
      final pv = PvData(moves: const ['e2e4', 'e7e5', 'g1f3', 'b8c6'].lock);
      final arrows = computeBestMovePvShapes(
        pv,
        Chess.initial,
        PieceSet.merida.assets,
        bestMoveColor: bestColor,
        opponentReplyColor: otherColor,
      ).whereType<Arrow>().toList();

      // Default maxSteps = 3, skipping step 0 (e2e4) -> emits e7e5 and g1f3.
      expect(arrows, hasLength(2));
      expect(arrows[0].orig, Square.e7);
      expect(arrows[0].dest, Square.e5);
      expect(arrows[1].orig, Square.g1);
      expect(arrows[1].dest, Square.f3);
      expect(arrows[0].scale, greaterThan(arrows[1].scale));

      final illegalPv = PvData(moves: const ['e2e4', 'e2e5', 'g1f3'].lock);
      final truncated = computeBestMovePvShapes(
        illegalPv,
        Chess.initial,
        PieceSet.merida.assets,
        bestMoveColor: bestColor,
        opponentReplyColor: otherColor,
      );
      expect(truncated, isEmpty);
    });
  });
}
