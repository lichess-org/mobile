import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_controller.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_progress.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_feedback_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Inline panel displayed below the board in `AnalysisScreen` while Opening Trainer mode is active.
///
/// Renders compact Opening Trainer controls and feedback above the optional [moveTreeWidget]
/// (`AnalysisTreeView`), which can be shown or hidden via the header icon or menu.
class const OpeningTrainerPanel({
  required final EvaluationContext evaluationContext,
  required final Widget moveTreeWidget,
  required final VoidCallback onExit,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trainer = ref.watch(openingTrainerControllerProvider(evaluationContext));
    final notifier = ref.read(openingTrainerControllerProvider(evaluationContext).notifier);
    final showMoveTree = ref.watch(openingTrainerShowMoveTreeProvider);
    final line = trainer.line;
    final isFavorite =
        line != null &&
        ref.watch(openingTrainerFavoritesProvider.select((favs) => favs.contains(line.id)));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final headerBg = isDark
        ? LichessColors.green.shade900.withValues(alpha: 0.75)
        : LichessColors.green.shade100;
    final headerFg = isDark ? Colors.white.withValues(alpha: 0.9) : LichessColors.green.shade900;

    final subtitle = trainer.inBook
        ? 'In book · ${trainer.currentPly}/${trainer.totalBookPlies}'
        : 'Out of book · Stockfish';
    final banner = _buildFeedbackBanner(context, trainer, isDark);

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 3.0),
          color: headerBg,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${line != null ? '${line.eco} ${line.familyName}' : 'Opening trainer'} · $subtitle',
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: TextStyle(color: headerFg, fontWeight: .w600, fontSize: 12.5),
                ),
              ),
              if (line != null)
                IconButton(
                  visualDensity: .compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                  tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
                  icon: Icon(
                    isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 18,
                    color: isFavorite ? Colors.amber : headerFg,
                  ),
                  onPressed: () => ref.read(openingTrainerFavoritesProvider.notifier).toggle(line),
                ),
              IconButton(
                visualDensity: .compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                tooltip: showMoveTree ? 'Hide move tree' : 'Show move tree',
                icon: Icon(
                  showMoveTree ? Icons.account_tree_rounded : Icons.account_tree_outlined,
                  size: 18,
                  color: showMoveTree ? headerFg : headerFg.withValues(alpha: 0.55),
                ),
                onPressed: () => ref.read(openingTrainerShowMoveTreeProvider.notifier).toggle(),
              ),
              IconButton(
                visualDensity: .compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                tooltip: trainer.showEngineSpoilers
                    ? 'Hide engine evaluation'
                    : 'Show engine evaluation',
                icon: Icon(
                  trainer.showEngineSpoilers
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 18,
                  color: headerFg,
                ),
                onPressed: notifier.toggleEngineSpoilers,
              ),
              InkWell(
                onTap: onExit,
                borderRadius: BorderRadius.circular(4.0),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 4.0),
                  child: Text(
                    'Exit',
                    style: TextStyle(color: headerFg, fontSize: 12.5, fontWeight: .w600),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (trainer.inBook)
          LinearProgressIndicator(
            value: trainer.totalBookPlies == 0
                ? 0
                : (trainer.currentPly / trainer.totalBookPlies).clamp(0.0, 1.0),
            minHeight: 3.0,
          )
        else if (trainer.phase == .evaluatingUserMove || trainer.phase == .computerThinking)
          const LinearProgressIndicator(minHeight: 3.0),
        ?banner,
        if (trainer.bookSummary != null && !trainer.inBook)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 5.0),
            color: isDark
                ? LichessColors.green.shade900.withValues(alpha: 0.35)
                : LichessColors.green.shade50,
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, size: 15, color: LichessColors.green),
                const SizedBox(width: 6.0),
                Expanded(
                  child: Text(
                    '${trainer.bookSummary!.deviatedByExplorer ? 'Explorer deviated' : 'Out of book'} · '
                    '${trainer.bookSummary!.roundedAccuracy}% clean · '
                    '${trainer.bookSummary!.mistakes} '
                    '${trainer.bookSummary!.mistakes == 1 ? 'mistake' : 'mistakes'}',
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: const TextStyle(fontSize: 11.5, fontWeight: .w600),
                  ),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10.0, 6.0, 6.0, 6.0),
          child: Row(
            children: [
              SizedBox(width: 24, height: 24, child: SideToPlayPiece(side: trainer.userSide)),
              const SizedBox(width: 8.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  mainAxisSize: .min,
                  children: [
                    Text(
                      _statusTitle(context, trainer),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: .w600),
                      maxLines: 1,
                      overflow: .ellipsis,
                    ),
                    Text(
                      'Mistakes: ${trainer.mistakes}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: trainer.mistakes > 0
                            ? LichessColors.red
                            : textShade(context, Styles.subtitleOpacity),
                        fontWeight: trainer.mistakes > 0 ? .w600 : .w400,
                      ),
                    ),
                  ],
                ),
              ),
              if (trainer.canUserMove)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    visualDensity: .compact,
                    padding: const EdgeInsets.symmetric(horizontal: 6.0),
                  ),
                  onPressed: trainer.hintUsed ? notifier.seeBestMove : notifier.requestHint,
                  icon: Icon(
                    trainer.hintUsed ? Icons.arrow_forward_rounded : CupertinoIcons.lightbulb,
                    size: 16,
                  ),
                  label: Text(
                    trainer.hintUsed ? 'See best' : 'Hint',
                    style: const TextStyle(fontSize: 12.0, fontWeight: .w600),
                  ),
                ),
              IconButton(
                visualDensity: .compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                tooltip: 'Take back',
                onPressed: trainer.canTakeBack ? notifier.takeBack : null,
                icon: const Icon(Icons.undo_rounded, size: 18),
              ),
              IconButton(
                visualDensity: .compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                tooltip: 'Replay line',
                onPressed: () => notifier.replay(swapSide: trainer.sideChoice == .both),
                icon: const Icon(Icons.refresh_rounded, size: 18),
              ),
            ],
          ),
        ),
        if (showMoveTree) ...[const Divider(height: 1.0), Expanded(child: moveTreeWidget)],
      ],
    );
  }

  String _statusTitle(BuildContext context, OpeningTrainerState trainer) {
    return switch (trainer.phase) {
      .gameOver => switch (trainer.outcome?.winner) {
        final winner? => '${winner == Side.white ? 'White' : 'Black'} wins',
        null => context.l10n.draw,
      },
      .evaluatingUserMove => context.l10n.evaluatingYourMove,
      .computerThinking => 'Opponent is playing…',
      .computingBestMove => 'Finding hint…',
      .inBook => trainer.isUserTurn ? 'Your turn (opening move)' : 'Opponent move…',
      .outOfBook =>
        trainer.isUserTurn ? context.l10n.yourTurn : 'Opponent turn (browse or take back)',
    };
  }

  Widget? _buildFeedbackBanner(BuildContext context, OpeningTrainerState trainer, bool isDark) {
    if (trainer.feedback == .none ||
        trainer.feedback == .outOfBookTransition ||
        trainer.feedback == .explorerDeviation) {
      return null;
    }

    final (accentColor, icon, label) = switch (trainer.feedback) {
      .good => (LichessColors.green, Icons.check, context.l10n.puzzleGoodMove),
      .incorrect => (LichessColors.red, Icons.close, context.l10n.youCanDoBetter),
      .sawBestMove => (
        LichessColors.green,
        Icons.arrow_forward,
        trainer.bestMoveSan != null ? 'Best move: ${trainer.bestMoveSan}' : 'Best move',
      ),
      _ => (LichessColors.green, Icons.check, ''),
    };

    final barBg = isDark ? const Color(0xFF1F1E1C) : ColorScheme.of(context).surfaceContainerHigh;

    return Container(
      decoration: BoxDecoration(
        color: barBg,
        border: Border(bottom: BorderSide(color: accentColor, width: 2.0)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: .stretch,
          children: [
            Container(
              width: 34.0,
              color: accentColor,
              alignment: .center,
              child: Icon(icon, color: Colors.white, size: 18.0),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                child: Text(
                  label,
                  style: TextStyle(color: accentColor, fontWeight: .bold, fontSize: 13.0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
