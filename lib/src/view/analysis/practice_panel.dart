import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/practice_controller.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_feedback_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Inline panel displayed below the board during "Practice with computer" mode, matching the
/// Lichess web practice UI.
class const PracticePanel({
  required final EvaluationContext evaluationContext,
  required final VoidCallback onExit,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final practice = ref.watch(practiceControllerProvider(evaluationContext));
    final notifier = ref.read(practiceControllerProvider(evaluationContext).notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    final headerBg = isDark
        ? LichessColors.green.shade900.withValues(alpha: 0.75)
        : LichessColors.green.shade100;
    final headerFg = isDark ? Colors.white.withValues(alpha: 0.9) : LichessColors.green.shade900;

    final side = practice.userSide ?? Side.white;
    final statusText = switch (practice.phase) {
      .gameOver => switch (practice.outcome?.winner) {
        final winner? => '${winner == Side.white ? 'White' : 'Black'} wins',
        null => context.l10n.draw,
      },
      .evaluatingUserMove => context.l10n.evaluatingYourMove,
      .computerThinking => 'Thinking…',
      .computingBestMove => 'Finding hint…',
      .waitingForUser => context.l10n.yourTurn,
    };

    final showActionLink =
        practice.phase == .waitingForUser || practice.phase == .computingBestMove;
    final actionLabel = practice.hintUsed ? 'See best move' : 'Get a hint';
    final onActionTap = practice.phase == .waitingForUser
        ? (practice.hintUsed ? notifier.seeBestMove : notifier.requestHint)
        : null;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
            color: headerBg,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Practice with computer',
                    style: TextStyle(color: headerFg, fontWeight: FontWeight.w500, fontSize: 13.0),
                  ),
                ),
                InkWell(
                  onTap: onExit,
                  borderRadius: BorderRadius.circular(4.0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                    child: Text(
                      'Exit',
                      style: TextStyle(
                        color: headerFg,
                        fontSize: 13.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SideToPlayPiece(side: side),
                    const SizedBox(width: 16.0),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            statusText,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (showActionLink)
                            GestureDetector(
                              onTap: onActionTap,
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 4.0, bottom: 4.0, right: 8.0),
                                child: Text(
                                  actionLabel,
                                  style: TextStyle(
                                    color: onActionTap != null
                                        ? context.lichessColors.primary
                                        : Theme.of(context).disabledColor,
                                    fontSize: 15.0,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            )
                          else if (practice.phase == .evaluatingUserMove ||
                              practice.phase == .computerThinking)
                            const Padding(
                              padding: EdgeInsets.only(top: 8.0),
                              child: SizedBox(
                                width: 120.0,
                                child: LinearProgressIndicator(minHeight: 3.0),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (practice.feedback != .none) ...[
            Builder(
              builder: (context) {
                final (accentColor, icon, label) = switch (practice.feedback) {
                  .good => (LichessColors.green, Icons.check, context.l10n.puzzleGoodMove),
                  .incorrect => (LichessColors.red, Icons.close, context.l10n.youCanDoBetter),
                  .sawBestMove => (
                    LichessColors.green,
                    Icons.arrow_forward,
                    practice.bestMoveSan != null
                        ? 'Best move: ${practice.bestMoveSan}'
                        : 'Best move',
                  ),
                  .none => (LichessColors.green, Icons.check, ''),
                };
                final barBg = isDark
                    ? const Color(0xFF1F1E1C)
                    : ColorScheme.of(context).surfaceContainerHigh;

                return Container(
                  decoration: BoxDecoration(
                    color: barBg,
                    border: Border(bottom: BorderSide(color: accentColor, width: 3.0)),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          width: 44.0,
                          color: accentColor,
                          alignment: Alignment.center,
                          child: Icon(icon, color: Colors.white, size: 24.0),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                            child: Text(
                              label,
                              style: TextStyle(
                                color: accentColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 15.0,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
