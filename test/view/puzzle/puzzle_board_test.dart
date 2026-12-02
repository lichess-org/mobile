import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_angle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_controller.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/service/puzzle_service.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_board.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';
import 'example_data.dart';

void main() {
  for (final (name, pgn, pov, uci, expected) in [
    ('checkmate', 'f3 e5 g4', Side.black, 'd8h4', {Square.h4: '✓', Square.e1: '#'}),
    (
      'stalemate',
      'e3 a5 Qh5 Ra6 Qxa5 h5 Qxc7 Rah6 h4 f6 Qxd7+ Kf7 Qxb7 Qd3 Qxb8 Qh7 Qxc8 Kg6',
      Side.white,
      'c8e6',
      {Square.e6: '✓', Square.e1: '🔒', Square.g6: '🔒'},
    ),
    ('castling', 'e4 e5 Nf3 Nf6 Be2 Be7', Side.white, 'e1h1', {Square.g1: '✓'}),
  ]) {
    testWidgets('Board annotations follow $name through replay', (tester) async {
      final context = PuzzleContext(
        puzzle: puzzle.copyWith(
          game: puzzle.game.copyWith(pgn: pgn),
          puzzle: puzzle.puzzle.copyWith(
            solution: IList([uci]),
            initialPly: pgn.split(' ').length - 1,
          ),
        ),
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        userId: null,
        isPuzzleStreak: true,
      );
      final app = await makeTestProviderScopeApp(
        tester,
        home: Center(
          child: PuzzleBoard(
            initialPuzzleContext: context,
            orientation: pov,
            size: 320,
            settings: const ChessboardSettings(),
          ),
        ),
      );
      await tester.pumpWidget(app);
      await tester.pump(const Duration(seconds: 1));
      final board = find.byType(Chessboard);
      Map<Square, String> symbols() =>
          tester.widget<Chessboard>(board).annotations.map((sq, a) => MapEntry(sq, a.symbol));
      expect(symbols(), isEmpty);
      await playMove(tester, uci.substring(0, 2), uci.substring(2), orientation: pov);
      expect(symbols(), expected);

      final controller = ProviderScope.containerOf(tester.element(board))
          .read(puzzleControllerProvider(context).notifier);
      controller.userPrevious();
      await tester.pump();
      expect(symbols(), isEmpty);
      controller.userNext();
      await tester.pump();
      expect(symbols(), expected);
    });
  }
}
