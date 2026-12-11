import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/picture_in_picture.dart';
import 'package:lichess_mobile/src/model/game/game_picture_in_picture.dart';
import 'package:lichess_mobile/src/model/tv/tv_controller.dart';
import 'package:lichess_mobile/src/model/tv/tv_game_controller.dart';

/// Shows the TV game in the Picture in Picture window when the app goes to the background, while
/// the TV screen watches it.
///
/// Follows the TV source rather than a single game: when the channel (or the user) moves to the
/// next game, the window switches to it. That can't be left to the TV screen, which only creates
/// the next game's controller when it rebuilds, and Flutter doesn't build in the background.
///
/// Only a game that was live while it was watched: the window keeps showing it once it is over,
/// with the result, until the next one is loaded.
final tvPictureInPictureProvider = Provider.autoDispose.family<void, TvControllerParams>((
  Ref ref,
  TvControllerParams source,
) {
  final pip = ref.read(pictureInPictureProvider);
  final owner = Object();
  ProviderSubscription<TvGameState?>? gameSubscription;

  void followGame(TvGameControllerParams params) {
    var wasLive = false;
    gameSubscription?.close();
    gameSubscription = ref.listen<TvGameState?>(
      tvGameControllerProvider(params).select((s) => s.value),
      (_, state) {
        // Keeps showing the previous game while the next one loads.
        if (state == null) return;
        if (isLivePictureInPictureGame(state.game)) wasLive = true;
        pip.sync(
          owner,
          wasLive ? pictureInPictureBoardOf(state.game, orientation: state.orientation) : null,
          // Closed in the background: stops following the game, as the TV screen does when the
          // app goes to the background without the window.
          onDismissed: () {
            if (ref.mounted) ref.read(tvGameControllerProvider(params).notifier).onForegroundLost();
          },
        );
      },
      fireImmediately: true,
    );
  }

  ref.listen<TvGameControllerParams?>(tvControllerProvider(source).select((s) => s.value), (
    _,
    params,
  ) {
    if (params != null) followGame(params);
  }, fireImmediately: true);

  ref.onDispose(() => pip.sync(owner, null));
}, name: 'TvPictureInPictureProvider');
