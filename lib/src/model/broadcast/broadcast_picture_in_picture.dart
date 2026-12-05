import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_analysis_controller.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_round_controller.dart';
import 'package:lichess_mobile/src/model/common/picture_in_picture.dart';

/// Shows the broadcast game in the Picture in Picture window when the app goes to the background,
/// while the broadcast game screen watches it.
///
/// Shows the live position, whatever move the user is looking at on the screen, from the screen's
/// point of view. Only a game that was ongoing while the screen was open: the window keeps showing
/// it once it is over, with the result.
final broadcastPictureInPictureProvider = Provider.autoDispose
    .family<void, BroadcastAnalysisControllerParams>((
      Ref ref,
      BroadcastAnalysisControllerParams params,
    ) {
      final pip = ref.read(pictureInPictureProvider);
      final owner = Object();
      var wasLive = false;

      void sync() {
        final game = ref
            .read(broadcastRoundControllerProvider(params.roundId))
            .value
            ?.games[params.gameId];
        final pov = ref.read(broadcastAnalysisControllerProvider(params)).value?.pov;
        if (game != null && game.isOngoing) wasLive = true;
        pip.sync(
          owner,
          game != null && wasLive ? _boardOf(game, orientation: pov ?? Side.white) : null,
        );
      }

      ref.listen<BroadcastGame?>(
        broadcastRoundControllerProvider(params.roundId)
            .select((s) => s.value?.games[params.gameId]),
        (_, _) => sync(),
        fireImmediately: true,
      );
      ref.listen<Side?>(
        broadcastAnalysisControllerProvider(params).select((s) => s.value?.pov),
        (_, _) => sync(),
      );

      ref.onDispose(() => pip.sync(owner, null));
    }, name: 'BroadcastPictureInPictureProvider');

PictureInPictureBoard _boardOf(BroadcastGame game, {required Side orientation}) {
  final scores = switch (game.status) {
    BroadcastResult.whiteWins => PictureInPictureBoard.scoresOf(Side.white),
    BroadcastResult.blackWins => PictureInPictureBoard.scoresOf(Side.black),
    BroadcastResult.draw => PictureInPictureBoard.scoresOf(null),
    BroadcastResult.whiteHalfWins => (white: '½', black: '0'),
    BroadcastResult.blackHalfWins => (white: '0', black: '½'),
    BroadcastResult.canceled ||
    BroadcastResult.newOrOngoing ||
    BroadcastResult.noResultPgnTag => null,
  };

  PictureInPicturePlayer player(Side side) {
    final playerWithClock = game.players[side];
    final player = playerWithClock?.player;
    return PictureInPicturePlayer(
      name: player?.name ?? '?',
      title: player?.title,
      clock: playerWithClock?.clock,
      score: side == Side.white ? scores?.white : scores?.black,
    );
  }

  return PictureInPictureBoard(
    fen: game.fen,
    lastMove: game.lastMove?.uci,
    orientation: orientation,
    white: player(Side.white),
    black: player(Side.black),
    activeClock: game.isOngoing ? game.sideToMove : null,
    clockAt: game.updatedClockAt,
  );
}
