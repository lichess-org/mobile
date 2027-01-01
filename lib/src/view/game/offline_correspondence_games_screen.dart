import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/correspondence/correspondence_game_storage.dart';
import 'package:lichess_mobile/src/model/correspondence/offline_correspondence_game.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/l10n.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/correspondence/offline_correspondence_game_screen.dart';
import 'package:lichess_mobile/src/widgets/board_preview.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:material_ui/material_ui.dart';

class const OfflineCorrespondenceGamesScreen({super.key}) extends ConsumerWidget {
  static Route<dynamic> buildRoute() {
    return buildScreenRoute(screen: const OfflineCorrespondenceGamesScreen());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offlineGames = ref.watch(offlineOngoingCorrespondenceGamesProvider);
    return PlatformScaffold(
      appBar: PlatformAppBar(
        title: offlineGames.maybeWhen(
          data: (data) => Text(context.l10n.nbGamesInPlay(data.length)),
          orElse: () => const SizedBox.shrink(),
        ),
      ),
      body: const _Body(),
    );
  }
}

class const _Body() extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offlineGames = ref.watch(offlineOngoingCorrespondenceGamesProvider);
    return offlineGames.maybeWhen(
      data: (data) => ListView(
        children: [
          const SizedBox(height: 8.0),
          ...data.map(
            (game) => OfflineCorrespondenceGamePreview(game: game.$2, lastModified: game.$1),
          ),
        ],
      ),
      orElse: () => const SizedBox.shrink(),
    );
  }
}

class const OfflineCorrespondenceGamePreview({
  required final OfflineCorrespondenceGame game,
  required final DateTime lastModified,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SmallBoardPreview(
      orientation: game.orientation,
      lastMove: game.lastMove,
      fen: game.lastPosition.fen,
      description: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          UserFullNameWidget(user: game.opponent!.user, style: Styles.boardPreviewTitle),
          if (game.myTimeLeft(lastModified) != null)
            Text(relativeDate(context.l10n, DateTime.now().add(game.myTimeLeft(lastModified)!))),
          Icon(
            game.perf.iconFor(game.variant),
            size: 32,
            color: DefaultTextStyle.of(context).style.color,
          ),
        ],
      ),
      onTap: () {
        Navigator.of(context).pushHidingTabBar(
          OfflineCorrespondenceGameScreen.buildRoute(initialGame: (lastModified, game)),
        );
      },
    );
  }
}
