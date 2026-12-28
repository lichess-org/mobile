import 'package:chessground/chessground.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/tutor/mistake_drill_controller.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/practice/practice_board_layout.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

/// Dedicated inline Mistake & Blunder Drill Queue reusing [PracticeBoardLayout].
class const MistakeDrillScreen({required final MistakeDrillArgs args, super.key})
    extends ConsumerWidget {
  static Route<dynamic> buildRoute(MistakeDrillArgs args) {
    return buildScreenRoute(screen: MistakeDrillScreen(args: args));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mistakeDrillControllerProvider(args));
    final controller = ref.read(mistakeDrillControllerProvider(args).notifier);
    final item = state.currentItem;

    final shapes = <Shape>{
      if (state.hintSquare != null) Circle(color: ShapeColor.green.color, orig: state.hintSquare!),
      if (state.bestMoveArrow is NormalMove)
        Arrow(
          color: ShapeColor.green.color,
          orig: (state.bestMoveArrow! as NormalMove).from,
          dest: (state.bestMoveArrow! as NormalMove).to,
        ),
    }.lock;

    return PlatformScaffold(
      appBar: PlatformAppBar(
        title: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .center,
          children: [
            Text(
              'Mistake Drill (${state.currentIndex + 1}/${state.mistakes.length})',
              style: const TextStyle(fontSize: 15, fontWeight: .w600),
            ),
            Text(
              item.openingName ?? '${item.phase.label} · ${item.severity}',
              maxLines: 1,
              overflow: .ellipsis,
              style: TextStyle(fontSize: 12, color: textShade(context, Styles.subtitleOpacity)),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: state.isCurrentMastered ? 'Unmark mastered' : 'Mark mastered',
            icon: Icon(
              state.isCurrentMastered ? Icons.check_circle_rounded : Icons.check_circle_outline,
              color: state.isCurrentMastered ? LichessColors.green : null,
            ),
            onPressed: controller.toggleMastered,
          ),
        ],
      ),
      body: PracticeBoardLayout(
        orientation: item.side,
        position: state.position,
        playerSide: state.canUserMove
            ? (item.side == Side.white ? PlayerSide.white : PlayerSide.black)
            : PlayerSide.none,
        lastMove: state.lastMove,
        onMove: controller.onUserMove,
        shapes: shapes,
        isBusy: state.isBusy,
        moves: null,
        table: _DrillInfoPanel(
          state: state,
          item: item,
          onOpenGame: () async {
            final game = await ref.read(gameRepositoryProvider).getGame(GameId(item.gameId));
            if (!context.mounted) return;
            Navigator.of(context).push(
              AnalysisScreen.buildRoute(
                AnalysisOptions.archivedGame(
                  orientation: item.side,
                  gameId: game.id,
                  initialMoveCursor: item.ply - 1,
                ),
              ),
            );
          },
        ),
        bottomBar: BottomBar(
          cupertinoGlass: true,
          children: [
            BottomBarButton(
              label: 'Prev',
              icon: Icons.chevron_left,
              onTap: state.currentIndex > 0 ? controller.prev : null,
            ),
            BottomBarButton(
              label: state.hintUsed ? 'Best' : 'Hint',
              icon: state.hintUsed ? Icons.arrow_forward_rounded : CupertinoIcons.lightbulb,
              highlighted: state.hintUsed,
              onTap: state.canUserMove
                  ? (state.hintUsed ? controller.seeBestMove : controller.requestHint)
                  : controller.retry,
            ),
            BottomBarButton(
              label: 'Next',
              icon: Icons.chevron_right,
              onTap: state.currentIndex + 1 < state.mistakes.length ? controller.next : null,
            ),
          ],
        ),
      ),
    );
  }
}

class const _DrillInfoPanel({
  required final MistakeDrillState state,
  required final TutorMistakeItem item,
  required final VoidCallback onOpenGame,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (bannerColor, bannerIcon, bannerTitle, bannerSub) = switch (state.feedback) {
      .good => (
        LichessColors.green,
        Icons.check_circle_rounded,
        'Best move!',
        'Stronger than ${item.playedSan} (saved ${(item.winChanceDrop * 100).toStringAsFixed(0)}% win chance).',
      ),
      .incorrect => (
        LichessColors.red,
        Icons.cancel_rounded,
        'You can do better',
        'Try finding a stronger move than ${item.playedSan}.',
      ),
      .sawBestMove => (
        LichessColors.primary,
        Icons.lightbulb_rounded,
        item.bestSan != null ? 'Best was ${item.bestSan}' : 'Best move shown',
        'Game move was ${item.playedSan} (${item.severity}).',
      ),
      .none => (
        LichessColors.primary,
        Icons.psychology_outlined,
        'Find a better move for ${item.side == Side.white ? "White" : "Black"}',
        'Played in game: ${item.playedSan} (move ${(item.ply + 1) ~/ 2}, ${item.phase.label}).',
      ),
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bannerColor.withValues(alpha: isDark ? 0.25 : 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: bannerColor.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                Icon(bannerIcon, color: bannerColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(bannerTitle, style: const TextStyle(fontWeight: .w700, fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(bannerSub, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Chip(label: Text(item.severity.toUpperCase())),
              Chip(label: Text(item.pieceMoved.label)),
              Chip(label: Text(item.phase.label)),
              if (item.cpLoss != null) Chip(label: Text('-${item.cpLoss} cp')),
              if (item.isTimeTrouble) const Chip(label: Text('Time trouble')),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: .centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.open_in_new, size: 16),
              label: Text('Open full game ${item.gameId}'),
              onPressed: onOpenGame,
            ),
          ),
        ],
      ),
    );
  }
}
