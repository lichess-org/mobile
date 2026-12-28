import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/analysis/tactical_overlays.dart';

void main() {
  const allOn = (undefended: true, pinned: true, checkableKing: true, trapped: true);
  const allOff = (undefended: false, pinned: false, checkableKing: false, trapped: false);

  group('computeTacticalOverlays', () {
    test('returns empty map when all flags are off', () {
      const pos = Chess.initial;
      final badges = computeTacticalOverlayBadges(pos, allOff);
      expect(badges, isEmpty);
    });

    test('detects undefended pieces including pawns for both sides', () {
      final pos = Chess.fromSetup(Setup.parseFen('4k3/8/8/3p4/4P3/8/8/4K3 w - - 0 1'));
      final result = computeTacticalOverlays(pos, (
        undefended: true,
        pinned: false,
        checkableKing: false,
        trapped: false,
      ));

      expect(result.undefended, containsAll([Square.e4, Square.d5]));
      expect(result.undefended, isNot(contains(Square.e1)));
      expect(result.undefended, isNot(contains(Square.e8)));
    });

    test('detects absolute pin to king', () {
      // White rook on e1 pins black knight on e5 to the king on e8.
      final pos = Chess.fromSetup(Setup.parseFen('4k3/8/8/4n3/8/8/8/4R2K w - - 0 1'));
      final result = computeTacticalOverlays(pos, (
        undefended: false,
        pinned: true,
        checkableKing: false,
        trapped: false,
      ));

      expect(result.pinned, contains(Square.e5));
    });

    test('detects relative pin to higher-value piece', () {
      // White bishop on b5 pins black knight on d7 to black queen on e8 (Wait: b5-c6-d7-e8).
      final pos = Chess.fromSetup(Setup.parseFen('k3q3/3n4/8/1B6/8/8/8/4K3 w - - 0 1'));
      final result = computeTacticalOverlays(pos, (
        undefended: false,
        pinned: true,
        checkableKing: false,
        trapped: false,
      ));

      expect(result.pinned, contains(Square.d7));
    });

    test('detects checkable king via direct check and discovered check', () {
      // White rook on a1 can check black king on e8 via a8 or e1.
      final directPos = Chess.fromSetup(Setup.parseFen('4k3/8/8/8/8/8/8/R6K w - - 0 1'));
      final direct = computeTacticalOverlays(directPos, (
        undefended: false,
        pinned: false,
        checkableKing: true,
        trapped: false,
      ));
      expect(direct.checkableKing, contains(Square.e8));
      expect(direct.checkableKing, isNot(contains(Square.h1)));

      // White knight on e4 moving reveals check from white rook on e1 to black king on e8.
      final discoveredPos = Chess.fromSetup(Setup.parseFen('4k3/8/8/8/4N3/8/8/4R2K w - - 0 1'));
      final discovered = computeTacticalOverlays(discoveredPos, (
        undefended: false,
        pinned: false,
        checkableKing: true,
        trapped: false,
      ));
      expect(discovered.checkableKing, contains(Square.e8));
    });

    test('detects trapped pieces including pieces with zero safe legal moves', () {
      // White knight on h8: f7 is attacked by g8 king (undefended by white) and g6 by f7 pawn.
      final pos = Chess.fromSetup(Setup.parseFen('6kN/5pp1/8/8/8/8/8/4K3 w - - 0 1'));
      final result = computeTacticalOverlays(pos, (
        undefended: false,
        pinned: false,
        checkableKing: false,
        trapped: true,
      ));

      expect(result.trapped, contains(Square.h8));
    });

    test('prioritizes Checkable king > Pinned > Trapped > Undefended on overlap', () {
      // Black knight on e5 is both undefended and pinned to the king on e8.
      final pos = Chess.fromSetup(Setup.parseFen('4k3/8/8/4n3/8/8/8/4R2K w - - 0 1'));
      final badges = computeTacticalOverlayBadges(pos, allOn);

      expect(badges[Square.e5], TacticalOverlayKind.pinned);
      expect(badges[Square.e8], TacticalOverlayKind.checkableKing);
    });
  });
}
