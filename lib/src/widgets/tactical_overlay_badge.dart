import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:lichess_mobile/src/model/analysis/tactical_overlays.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

const _checkableKingBlue = Color(0xFF1565C0);
const _pinnedGrey = Color(0xFF333333);

/// Wraps a [TacticalOverlayBadge] in a top-right corner [CustomShape] matching [BoardGlyph].
CustomShape tacticalOverlayShape(Square square, TacticalOverlayKind kind) => CustomShape(
  orig: square,
  scale: 0.44,
  child: FractionalTranslation(
    translation: const Offset(0.75, -0.75),
    child: TacticalOverlayBadge(kind: kind),
  ),
);

/// Circular badge icon matching the Lichess desktop tactical overlay indicators.
///
/// Uses `material_symbols_icons` glyphs inside a shadowed circle. When [size] is omitted, it fills
/// the parent constraints (such as a [CustomShape] on the chessboard).
class const TacticalOverlayBadge({
  required final TacticalOverlayKind kind,
  final double? size,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final (backgroundColor, icon, weight) = switch (kind) {
      .trapped => (LichessColors.blunder, Symbols.lock_rounded, 500.0),
      .checkableKing => (_checkableKingBlue, Symbols.add_2_rounded, 700.0),
      .pinned => (_pinnedGrey, Symbols.keep_rounded, 500.0),
      .undefended => (LichessColors.blunder, Symbols.gpp_bad_rounded, 500.0),
    };

    final semanticLabel = switch (kind) {
      .trapped => 'Trapped piece',
      .checkableKing => 'Checkable king',
      .pinned => 'Pinned piece',
      .undefended => 'Undefended piece',
    };

    final badge = DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: .circle,
        boxShadow: const [BoxShadow(color: Color(0x4D000000), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: FittedBox(
          child: Icon(
            icon,
            color: Colors.white,
            fill: 1,
            weight: weight,
            semanticLabel: semanticLabel,
          ),
        ),
      ),
    );

    if (size != null) {
      return SizedBox.square(dimension: size, child: badge);
    }
    return badge;
  }
}
