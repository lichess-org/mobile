import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/widgets.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';

enum BoardGlyph() {
  good,
  fail,
  mate,
  stalemate;

  CustomShape shape(BuildContext context, Square square) => CustomShape(
    orig: square,
    scale: 0.5,
    child: FractionalTranslation(
      translation: const Offset(0.82, -0.84),
      child: Image.asset(
        'assets/images/board-glyphs/$name.webp',
        semanticLabel: switch (this) {
          .good => context.l10n.puzzleBestMove,
          .fail => context.l10n.puzzleNotTheMove,
          .mate => context.l10n.checkmate,
          .stalemate => context.l10n.stalemate,
        },
      ),
    ),
  );
}
