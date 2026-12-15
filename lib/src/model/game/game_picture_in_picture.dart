import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/picture_in_picture.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/game/game_controller.dart';
import 'package:lichess_mobile/src/model/game/game_live_activity.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/model/game/player.dart';

/// Shows the game in the Picture in Picture window when the app goes to the background, while the
/// game screen watches it.
///
/// Only a real-time game that was playable while the screen was open: the window keeps showing it
/// once it is over, with the result.
final gamePictureInPictureProvider = Provider.autoDispose.family<void, GameFullId>((
  Ref ref,
  GameFullId gameFullId,
) {
  final pip = ref.read(pictureInPictureProvider);
  final owner = Object();
  var wasLive = false;

  ref.listen<PlayableGame?>(gameControllerProvider(gameFullId).select((s) => s.value?.game), (
    _,
    game,
  ) {
    if (game != null && isLivePictureInPictureGame(game)) wasLive = true;
    pip.sync(
      owner,
      game != null && wasLive
          ? pictureInPictureBoardOf(game, orientation: game.youAre ?? Side.white)
          : null,
    );
  }, fireImmediately: true);

  ref.onDispose(() => pip.sync(owner, null));
}, name: 'GamePictureInPictureProvider');

/// Whether [game] is a live real-time game, worth following in the Picture in Picture window.
bool isLivePictureInPictureGame(PlayableGame game) =>
    game.playable && game.clock != null && game.meta.speed != Speed.correspondence;

/// The Picture in Picture board of [game], seen from [orientation].
PictureInPictureBoard pictureInPictureBoardOf(PlayableGame game, {required Side orientation}) {
  final lastPosition = game.lastPosition;
  final clock = game.clock;
  final scores = game.playable || game.aborted ? null : PictureInPictureBoard.scoresOf(game.winner);

  PictureInPicturePlayer player(Player player, Side side) => PictureInPicturePlayer(
    name: player.user?.name ?? player.name ?? 'Anonymous',
    title: player.user?.title,
    clock: clock?.forSide(side),
    score: side == Side.white ? scores?.white : scores?.black,
  );

  return PictureInPictureBoard(
    fen: GameLiveActivityState.boardFen(lastPosition),
    lastMove: game.lastMove?.uci,
    orientation: orientation,
    white: player(game.white, Side.white),
    black: player(game.black, Side.black),
    // Same rule as the game clock: it starts once both players have moved.
    activeClock: game.playable && clock != null && lastPosition.fullmoves > 1
        ? lastPosition.turn
        : null,
    clockAt: clock?.at ?? DateTime.now(),
  );
}
