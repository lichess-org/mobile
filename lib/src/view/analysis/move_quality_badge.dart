import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/move_quality.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer_repository.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Display properties for [MoveQuality] in the analysis board badge.
extension MoveQualityDisplay on MoveQuality {
  IconData get icon => switch (this) {
    .blunder => Icons.cancel,
    .missedWin => Icons.trending_down,
    .mistake => Icons.error,
    .inaccuracy => Icons.help,
    .book => Icons.menu_book,
    .good => Icons.check_circle,
    .excellent => Icons.star,
    .strong => Icons.bolt,
    .best => Icons.verified,
    .brilliant => Icons.auto_awesome,
  };

  Color get color => switch (this) {
    .blunder => LichessColors.blunder,
    .missedWin => const Color(0xFFD64F00),
    .mistake => LichessColors.mistake,
    .inaccuracy => LichessColors.inaccuracy,
    .book => const Color(0xFF757575),
    .good => const Color(0xFF7CB342),
    .excellent => const Color(0xFF26A69A),
    .strong => LichessColors.secondary,
    .best => const Color(0xFF2E7D32),
    .brilliant => LichessColors.brag,
  };
}

/// A pill badge showing the quality of a move, for the top-right corner of
/// the analysis board.
class const MoveQualityBadge({super.key, required final MoveQuality quality})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: quality.label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        decoration: BoxDecoration(
          color: quality.color,
          borderRadius: BorderRadius.circular(12.0),
          boxShadow: const [
            BoxShadow(color: Color(0x66000000), blurRadius: 4.0, offset: Offset(0, 1)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(quality.icon, size: 14.0, color: Colors.white),
            const SizedBox(width: 4.0),
            Text(
              quality.label,
              style: const TextStyle(
                fontSize: 12.0,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Computes the quality of the move at [currentPath] in [root] and shows it
/// as a [MoveQualityBadge], or nothing when the move cannot be judged yet.
///
/// Book moves are detected from the opening explorer for the parent position.
class const MoveQualityBadgeForPosition({
  super.key,
  required final ViewRoot root,
  required final UciPath currentPath,
  required final Variant variant,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (currentPath.isEmpty) return const SizedBox.shrink();

    final branches = root.branchesOn(currentPath).toList();
    if (branches.isEmpty) return const SizedBox.shrink();
    final branch = branches.last;
    final parentBranch = branches.length >= 2 ? branches[branches.length - 2] : null;
    final parentPosition = parentBranch?.position ?? root.position;
    final playedMove = branch.sanMove.move;

    final explorerAsync = ref.watch(
      openingExplorerProvider((fen: parentPosition.fen, variant: variant)),
    );
    final isBook = isBookMoveFromExplorer(explorerAsync.value?.entry, playedMove);

    final quality = qualityForPath(root: root, path: currentPath, isBookMove: isBook);
    if (quality == null) return const SizedBox.shrink();

    return MoveQualityBadge(quality: quality);
  }
}
