import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';

SanMove sanMove(String san, String uci) => SanMove(san, Move.parse(uci)!);

void main() {
  group('SanMove.isIrreversible', () {
    test('piece moves are reversible, with or without check', () {
      expect(sanMove('Nf3', 'g1f3').isIrreversible(.standard), isFalse);
      expect(sanMove('Bb5+', 'f1b5').isIrreversible(.standard), isFalse);
      expect(sanMove('Qh5#', 'd1h5').isIrreversible(.standard), isFalse);
    });

    test('castling is irreversible', () {
      expect(sanMove('O-O', 'e1h1').isIrreversible(.standard), isTrue);
      expect(sanMove('O-O-O', 'e8a8').isIrreversible(.standard), isTrue);
      expect(sanMove('O-O+', 'e1h1').isIrreversible(.standard), isTrue);
      expect(sanMove('O-O', 'e1h1').isIrreversible(.chess960), isTrue);
      expect(sanMove('O-O', 'e1h1').isIrreversible(.crazyhouse), isTrue);
    });

    test('captures and pawn moves are irreversible', () {
      expect(sanMove('Nxe5', 'f3e5').isIrreversible(.standard), isTrue);
      expect(sanMove('e4', 'e2e4').isIrreversible(.standard), isTrue);
      expect(sanMove('exd5+', 'e4d5').isIrreversible(.standard), isTrue);
      expect(sanMove('e8=Q', 'e7e8q').isIrreversible(.standard), isTrue);
    });

    test('in crazyhouse, only castling is irreversible', () {
      expect(sanMove('Nxe5', 'f3e5').isIrreversible(.crazyhouse), isFalse);
      expect(sanMove('e4', 'e2e4').isIrreversible(.crazyhouse), isFalse);
      expect(sanMove('N@f3', 'N@f3').isIrreversible(.crazyhouse), isFalse);
      // Moves from scalachess' "from prod with captures and drops should 3fold" crazyhouse test.
      expect(sanMove('P@e7', 'P@e7').isIrreversible(.crazyhouse), isFalse);
      expect(sanMove('exf8=Q+', 'e7f8q').isIrreversible(.crazyhouse), isFalse);
      expect(sanMove('Bxf7+', 'd5f7').isIrreversible(.crazyhouse), isFalse);
    });

    test('in three-check, checks are irreversible', () {
      expect(sanMove('Bb5+', 'f1b5').isIrreversible(.threeCheck), isTrue);
      expect(sanMove('Nf3', 'g1f3').isIrreversible(.threeCheck), isFalse);
    });
  });
}
