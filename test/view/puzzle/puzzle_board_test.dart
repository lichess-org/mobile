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
    ('checkmate', 'f3 e5 g4', Side.black, 'd8h4', {Square.h4: 'good', Square.e1: 'mate'}),
    (
      'stalemate',
      'e3 a5 Qh5 Ra6 Qxa5 h5 Qxc7 Rah6 h4 f6 Qxd7+ Kf7 Qxb7 Qd3 Qxb8 Qh7 Qxc8 Kg6',
      Side.white,
      'c8e6',
      {Square.e6: 'good', Square.e1: 'stalemate', Square.g6: 'stalemate'},
    ),
    ('castling', 'e4 e5 Nf3 Nf6 Be2 Be7', Side.white, 'e1h1', {Square.g1: 'good'}),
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
      void expectGlyphs(Map<Square, String> glyphs) {
        final boardRect = tester.getRect(board);
        final squareSize = boardRect.width / 8;
        expect(
          tester.widget<Chessboard>(board).shapes.whereType<CustomShape>(),
          hasLength(glyphs.length),
        );
        for (final MapEntry(:key, :value) in glyphs.entries) {
          final images = find.image(AssetImage('assets/images/board-glyphs/$value.webp'));
          final squareCenter = squareOffset(key, boardRect, orientation: pov);
          expect(
            [for (var i = 0; i < images.evaluate().length; i++) tester.getCenter(images.at(i))],
            contains(offsetMoreOrLessEquals(squareCenter + const Offset(0.41, -0.42) * squareSize)),
          );
        }
      }

      expectGlyphs({});
      await playMove(tester, uci.substring(0, 2), uci.substring(2), orientation: pov);
      expectGlyphs(expected);

      final controller = ProviderScope.containerOf(tester.element(board))
          .read(puzzleControllerProvider(context).notifier);
      controller.userPrevious();
      await tester.pump();
      expectGlyphs({});
      controller.userNext();
      await tester.pump();
      expectGlyphs(expected);
    });
  }
}
