import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/offline_computer/offline_computer_game_controller.dart';
import 'package:lichess_mobile/src/model/offline_computer/offline_computer_game_storage.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:material_ui/material_ui.dart';

/// Displays recently played offline computer games.
///
/// Unfinished games are sorted to the top, followed by finished games
class const OfflineComputerRecentGamesScreen({super.key}) extends ConsumerWidget {
  static Route<void> buildRoute() {
    return buildScreenRoute(screen: const OfflineComputerRecentGamesScreen());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedGamesAsync = ref.watch(offlineComputerRecentGamesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.recentGames)),
      body: savedGamesAsync.when(
        data: (games) {
          if (games.isEmpty) {
            return Center(
              child: Text(
                context.l10n.none,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              ),
            );
          }

          final sortedGames = [...games]
            ..sort((a, b) {
              final aUnfinished = a.game.status == GameStatus.started;
              final bUnfinished = b.game.status == GameStatus.started;

              if (aUnfinished != bUnfinished) {
                return aUnfinished ? -1 : 1;
              }

              return b.game.meta.createdAt.compareTo(a.game.meta.createdAt);
            });

          return ListView.builder(
            itemCount: sortedGames.length,
            itemBuilder: (context, index) {
              final savedGame = sortedGames[index];

              return ListTile(
                leading: Icon(
                  Perf.fromVariantAndSpeed(
                    savedGame.game.meta.variant,
                    savedGame.timeIncrement.isInfinite
                        ? Speed.classical
                        : Speed.fromTimeIncrement(savedGame.timeIncrement),
                  ).icon,
                ),
                title: RichText(
                  text: TextSpan(
                    children: [
                      const TextSpan(
                        text: 'BOT ',
                        style: TextStyle(fontWeight: FontWeight.bold, color: LichessColors.fancy),
                      ),
                      TextSpan(
                        text: savedGame.game.enginePlayer.user?.name ?? 'Computer',
                        style: DefaultTextStyle.of(context).style
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                subtitle: Text(relativeDate(context.l10n, savedGame.game.meta.createdAt)),
                trailing: Text(
                  savedGame.game.winner == null
                      ? savedGame.game.status == GameStatus.started
                            ? '*'
                            : '½'
                      : savedGame.game.winner == savedGame.game.playerSide
                      ? '▲'
                      : '▼',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: savedGame.game.winner == null
                        ? textShade(context, Styles.subtitleOpacity)
                        : savedGame.game.winner == savedGame.game.playerSide
                        ? context.lichessColors.green
                        : context.lichessColors.red,
                  ),
                ),
                onTap: () {
                  ref.read(offlineComputerGameControllerProvider.notifier).loadGame(savedGame);

                  Navigator.pop(context);
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => const Center(child: Text('Failed to load recent games.')),
      ),
    );
  }
}
