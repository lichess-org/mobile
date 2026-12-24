import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:collection/collection.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/account/ongoing_games_notifier.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/game/game_board_params.dart';
import 'package:lichess_mobile/src/model/game/game_controller.dart';
import 'package:lichess_mobile/src/model/game/game_live_activity_controller.dart';
import 'package:lichess_mobile/src/model/game/game_preferences.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/user/user_repository_providers.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/chessboard.dart';
import 'package:lichess_mobile/src/utils/focus_detector.dart';
import 'package:lichess_mobile/src/utils/immersive_mode.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/chat/chat_screen.dart';
import 'package:lichess_mobile/src/view/game/correspondence_clock_widget.dart';
import 'package:lichess_mobile/src/view/game/game_loading_board.dart';
import 'package:lichess_mobile/src/view/game/game_player.dart';
import 'package:lichess_mobile/src/view/game/game_result_dialog.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/view/game/game_settings.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_screen.dart';
import 'package:lichess_mobile/src/view/user/report_user_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/clock.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/game_layout.dart';
import 'package:lichess_mobile/src/widgets/move_list.dart';
import 'package:lichess_mobile/src/widgets/platform_alert_dialog.dart';
import 'package:lichess_mobile/src/widgets/yes_no_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

typedef LoadingParam = ({Variant variant, String? fen, Move? lastMove, Side? orientation});

/// Delay before the game end dialog is shown after a (non-bullet) game finishes.
const kGameEndDialogDelay = Duration(milliseconds: 400);

/// Game body for the [GameScreen].
///
/// This widget is responsible for displaying the board, the clocks, the players,
/// and the bottom bar.
///
/// It also listens to the game state and shows dialogs when necessary.
///
/// Handles the immersive mode through focus detection, and the pop scope to
/// prevent the user from going back to the previous screen.
class const GameBody({
  required final GameFullId gameId,
  final LoadingParam? loadingPosition,

  /// [GlobalKey] for the white clock.
  ///
  /// This parameter is mandatory because the clock state needs to be preserved
  /// when the orientation changes on tablet.
  required final GlobalKey whiteClockKey,

  /// [GlobalKey] for the black clock.
  ///
  /// This parameter is mandatory because the clock state needs to be preserved
  /// when the orientation changes on tablet.
  required final GlobalKey blackClockKey,

  /// Callback to load a new game. Used when the game is finished and the user
  /// wants to play a rematch, or when switching through games in correspondence
  /// chess.
  required final void Function(GameFullId id) onLoadGameCallback,

  /// Callback to load a new opponent.
  required final void Function(PlayableGame game) onNewOpponentCallback,

  /// [GlobalKey] for the board.
  ///
  /// Used to set gestures exclusion on android.
  required final GlobalKey boardKey,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrlProvider = gameControllerProvider(gameId);

    ref.listen(
      ctrlProvider,
      (prev, state) => _stateListener(prev, state, context: context, ref: ref),
    );

    // Keeps the game's iOS Live Activity in sync while the game screen is open.
    ref.watch(gameLiveActivityControllerProvider(gameId));

    // Only watch the coarse async phase here so a move (which changes the
    // GameState value but not the phase) does NOT rebuild the whole body. The
    // playable shell, board, players and move list are driven by [_PlayableGameBoard]
    // and its self-watching children instead.
    switch (ref.watch(ctrlProvider.select(_gamePhaseOf))) {
      case _GamePhase.error:
        final state = ref.read(ctrlProvider);
        debugPrint(
          'SEVERE: [GameBody] could not load game data; ${state.error}\n${state.stackTrace}',
        );
        return const LoadGameError('Sorry, we could not load the game. Please try again later.');
      case _GamePhase.data:
        return _PlayableGameBoard(
          gameId: gameId,
          whiteClockKey: whiteClockKey,
          blackClockKey: blackClockKey,
          boardKey: boardKey,
          onLoadGameCallback: onLoadGameCallback,
          onNewOpponentCallback: onNewOpponentCallback,
        );
      case _GamePhase.refreshing:
        final value = ref.read(ctrlProvider).requireValue;
        return StandaloneGameLoadingContent(
          loadingParam: (
            variant: value.game.meta.variant,
            fen: value.game.lastPosition.fen,
            lastMove: value.game.moveAt(value.stepCursor),
            orientation: value.game.youAre,
          ),
          userActionsBar: _GameBottomBar(
            id: gameId,
            onLoadGameCallback: onLoadGameCallback,
            onNewOpponentCallback: onNewOpponentCallback,
          ),
        );
      case _GamePhase.loading:
        return StandaloneGameLoadingContent(
          loadingParam: loadingPosition,
          userActionsBar: _GameBottomBar(
            id: gameId,
            onLoadGameCallback: onLoadGameCallback,
            onNewOpponentCallback: onNewOpponentCallback,
          ),
        );
    }
  }

  void _stateListener(
    AsyncValue<GameState>? prev,
    AsyncValue<GameState> state, {
    required BuildContext context,
    required WidgetRef ref,
  }) {
    if (state.hasValue) {
      if (!state.requireValue.game.playable) {
        WakelockPlus.disable();
      }
      if (prev?.value?.isZenModeActive == true && state.requireValue.isZenModeActive == false) {
        if (context.mounted) {
          // when Zen mode is disabled, reload chat data
          ref
              .read(gameControllerProvider(gameId).notifier)
              .onToggleChat(state.requireValue.chatOptions != null);
        }
      }

      final game = state.requireValue.game;

      // If the game is no longer playable, show the game end dialog.
      // We want to show it only once, whether the game is already finished on
      // first load or not.
      if ((prev?.hasValue != true || prev!.requireValue.game.playable == true) &&
          game.playable == false) {
        Timer(
          // already finished or bullet: show the dialog immediately
          (prev?.hasValue != true && game.playable == false) ||
                  (game.meta.speed == Speed.bullet || game.meta.speed == Speed.ultraBullet)
              ? Duration.zero
              : kGameEndDialogDelay,
          () {
            if (context.mounted) {
              showAdaptiveDialog<void>(
                context: context,
                builder: (_) => GameResultDialog(
                  id: gameId,
                  onNewOpponentCallback: onNewOpponentCallback,
                  onBackToTournamentCallback: (id) => _backToTournament(context, id),
                  onAnalysisCallback: (options) =>
                      Navigator.of(context).push(AnalysisScreen.buildRoute(options)),
                ),
                barrierDismissible: true,
              );
            }
          },
        );
      }
    }

    if (prev?.hasValue == true && state.hasValue) {
      if (state.requireValue.redirectGameId != null) {
        // Be sure to pop any dialogs and sheets that might be on top of the game screen: the
        // dialogs are on the root navigator, the sheets on the game screen's.
        Navigator.of(context, rootNavigator: true).popUntil((route) => route is! PopupRoute);
        Navigator.of(context).popUntil((route) => route is! PopupRoute);
        onLoadGameCallback(state.requireValue.redirectGameId!);
      }
    }
  }
}

/// Coarse rendering phase for the [GameBody], derived from the controller's
/// [AsyncValue]. Used so that per-move state changes (which stay in the [data]
/// phase) do not rebuild the whole body.
enum _GamePhase() {
  loading,
  data,
  refreshing,
  error,
}

_GamePhase _gamePhaseOf(AsyncValue<GameState> state) => switch (state) {
  AsyncError() => _GamePhase.error,
  AsyncData(isRefreshing: true) => _GamePhase.refreshing,
  AsyncData() => _GamePhase.data,
  _ => _GamePhase.loading,
};

/// The playable game shell for the high-performance path.
///
/// Owns the [ChessboardController] and drives it directly via [ref.listen] on a
/// narrow position selector, so a move repaints the board's [CustomPainter]
/// without rebuilding this widget. The shell itself (orientation, board settings,
/// player table slots) only rebuilds on rare changes (board flip, zen toggle,
/// game-end). Player tables, the move list and the bottom bar are self-watching
/// children that rebuild independently.
class const _PlayableGameBoard({
  required final GameFullId gameId,
  required final GlobalKey whiteClockKey,
  required final GlobalKey blackClockKey,
  required final GlobalKey boardKey,
  required final void Function(GameFullId id) onLoadGameCallback,
  required final void Function(PlayableGame game) onNewOpponentCallback,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_PlayableGameBoard> createState() => _PlayableGameBoardState();
}

class _PlayableGameBoardState() extends ConsumerState<_PlayableGameBoard> {
  late final ChessboardController _controller;

  /// Ply of the position currently shown on the board. Used to tell a forward
  /// move (opponent move) from a position revert (takeback), so a queued premove
  /// is only ever played on the former.
  late int _lastPly;

  late final _ctrlProvider = gameControllerProvider(widget.gameId);

  @override
  void initState() {
    super.initState();
    final state = ref.read(_ctrlProvider).requireValue;
    final boardPrefs = ref.read(boardPreferencesProvider);
    _lastPly = state.currentPosition.ply;
    _controller = ChessboardController(
      game: buildGameData(
        fen: state.currentPosition.fen,
        variant: state.game.meta.variant,
        position: state.currentPosition,
        playerSide: _playerSide(state),
        lastMove: state.game.moveAt(state.stepCursor),
        castlingMethod: boardPrefs.castlingMethod,
        boardHighlights: boardPrefs.boardHighlights,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  PlayerSide _playerSide(GameState state) {
    if (!state.game.playable || state.isReplaying) return PlayerSide.none;
    return (state.game.youAre ?? Side.white) == Side.white ? PlayerSide.white : PlayerSide.black;
  }

  /// Pushes the current controller position from the latest [GameState], without
  /// rebuilding this widget. Called from [ref.listen] whenever the position-relevant
  /// slice of the state changes.
  void _applyBoardUpdate() {
    final state = ref.read(_ctrlProvider).value;
    if (state == null) return;
    final boardPrefs = ref.read(boardPreferencesProvider);
    final fen = state.currentPosition.fen;
    final newPly = state.currentPosition.ply;
    final lastMove = state.game.moveAt(state.stepCursor);
    final gameData = buildGameData(
      fen: fen,
      variant: state.game.meta.variant,
      position: state.currentPosition,
      playerSide: _playerSide(state),
      lastMove: lastMove,
      castlingMethod: boardPrefs.castlingMethod,
      boardHighlights: boardPrefs.boardHighlights,
    );

    final fenChanged = fen != _controller.fen;
    // A revert (e.g. takeback, or a reconnection that rolled the line back)
    // shortens the game line. A premove must never be played in that case.
    final isRevert = newPly < _lastPly;
    _lastPly = newPly;

    if (state.isReplaying) {
      // History navigation — animate and clear premove on position change.
      _controller.updatePosition(gameData, resetPremove: fenChanged);
      return;
    }

    if (!fenChanged) {
      // Only game metadata changed (e.g. playable went false).
      _controller.updatePosition(gameData);
      return;
    }

    if (isRevert) {
      // Position was rolled back: clear any queued premove instead of playing it.
      _controller.updatePosition(gameData, resetPremove: true);
      return;
    }

    // A move was added to the game (a live opponent move, or one that arrived
    // during a reconnection): advance the board and play any queued premove.
    _controller.updatePosition(gameData);
    final explosion = state.stepCursor > 0
        ? atomicExplosionSquares(
            state.game.positionAt(state.stepCursor - 1),
            state.game.moveAt(state.stepCursor),
          )
        : null;
    if (explosion != null) _controller.triggerExplosion(explosion);

    // Only play a queued premove when the opponent just moved, i.e. it is now
    // our turn. This mirrors lila's `playedColor !== d.player.color` gate: a
    // forward line change can also come from our own (optimistically applied)
    // move, and attempting the premove then would validate it against a
    // position where it isn't our turn and wrongly discard it.
    if (state.currentPosition.turn == state.game.youAre) {
      tryExecutePremove(
        _controller,
        state.currentPosition,
        (move) => ref.read(_ctrlProvider.notifier).userMove(move, isPremove: true),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Drive the board controller on position changes without rebuilding.
    ref.listen(
      _ctrlProvider.select((s) {
        final state = s.value;
        if (state == null) return null;
        return (
          fen: state.currentPosition.fen,
          lastMoveUci: state.game.moveAt(state.stepCursor)?.uci,
          isReplaying: state.isReplaying,
          playable: state.game.playable,
        );
      }),
      (prev, next) {
        if (next != null) _applyBoardUpdate();
      },
    );

    final boardPrefs = ref.watch(boardPreferencesProvider);
    final blindfoldMode = ref.watch(
      gamePreferencesProvider.select((p) => p.blindfoldMode ?? false),
    );
    final isBoardTurned = ref.watch(isBoardTurnedProvider);

    // Shell-affecting slice: only rebuilds the layout on rare changes.
    final shell = ref.watch(_ctrlProvider.select(_shellOf));
    if (shell == null) return const SizedBox.shrink();

    final orientation = variantBoardOrientation(
      variant: shell.variant,
      youAre: shell.youAre,
      isBoardTurned: isBoardTurned,
    );

    final topPlayerIsBlack =
        shell.youAre == Side.white && !isBoardTurned || shell.youAre == Side.black && isBoardTurned;
    final topSide = topPlayerIsBlack ? Side.black : Side.white;
    final bottomSide = topPlayerIsBlack ? Side.white : Side.black;

    final animationDuration = shell.hasPieceAnimation
        ? boardPrefs.pieceAnimationDuration
        : Duration.zero;

    return FocusDetector(
      onFocusRegained: () {
        if (context.mounted) {
          ref.read(_ctrlProvider.notifier).onFocusRegained();
        }
      },
      onForegroundLost: () {
        if (context.mounted) {
          ref.read(_ctrlProvider.notifier).onForegroundLost();
        }
      },
      child: WakelockWidget(
        shouldEnableOnFocusGained: () => shell.playable,
        child: GameLayout(
          boardKey: widget.boardKey,
          controllerParams: ControllerBoardParams(
            controller: _controller,
            variant: shell.variant,
            pockets: shell.pockets,
            onMove: (move, {viaDragAndDrop}) {
              ref.read(_ctrlProvider.notifier).userMove(move, viaDragAndDrop: viaDragAndDrop);
            },
          ),
          boardSettingsOverrides: BoardSettingsOverrides(
            animationDuration: animationDuration,
            autoQueenPromotion: shell.canAutoQueen,
            autoQueenPromotionOnPremove: shell.canAutoQueenOnPremove,
            blindfoldMode: blindfoldMode,
            enablePremoves: shell.canPremove && boardPrefs.premoves,
          ),
          orientation: orientation,
          topTable: _GamePlayerTable(
            gameId: widget.gameId,
            side: topSide,
            clockKey: topSide == Side.white ? widget.whiteClockKey : widget.blackClockKey,
          ),
          bottomTable: _GamePlayerTable(
            gameId: widget.gameId,
            side: bottomSide,
            clockKey: bottomSide == Side.white ? widget.whiteClockKey : widget.blackClockKey,
            // The claim-win countdown / choices are the user's action, so they
            // are shown in the bottom table only.
            showOpponentLeftCountdown: true,
          ),
          moveListBuilder: (type) => _GameMoveList(gameId: widget.gameId, type: type),
          zenMode: shell.zen,
          userActionsBar: _GameBottomBar(
            id: widget.gameId,
            onLoadGameCallback: widget.onLoadGameCallback,
            onNewOpponentCallback: widget.onNewOpponentCallback,
          ),
        ),
      ),
    );
  }
}

/// Rare-changing fields that affect the [_PlayableGameBoard] shell layout.
typedef _ShellData = ({
  Variant variant,
  Side youAre,
  bool hasPieceAnimation,
  bool zen,
  bool playable,
  bool canPremove,
  bool canAutoQueen,
  bool canAutoQueenOnPremove,
  // Crazyhouse pockets (null for other variants). [Pockets] has value equality,
  // so this both supplies the pocket counts and drives the shell to rebuild on
  // each move in Crazyhouse, while other variants keep the build-once shell.
  Pockets? pockets,
});

_ShellData? _shellOf(AsyncValue<GameState> state) {
  final s = state.value;
  if (s == null) return null;
  return (
    variant: s.game.meta.variant,
    youAre: s.game.youAre ?? Side.white,
    hasPieceAnimation: s.hasPieceAnimation,
    zen: s.isZenModeActive,
    playable: s.game.playable,
    canPremove: s.canPremove,
    canAutoQueen: s.canAutoQueen,
    canAutoQueenOnPremove: s.canAutoQueenOnPremove,
    pockets: s.currentPosition.pockets,
  );
}

/// A self-watching player table (clock, name, material diff) for one [side].
///
/// Lives inside the [_PlayableGameBoard] shell and rebuilds independently on the
/// state it actually needs, so it does not force the shell or board to rebuild.
class const _GamePlayerTable({
  required final GameFullId gameId,
  required final Side side,
  required final GlobalKey clockKey,

  /// Whether this table displays the claim-win countdown and choices when the
  /// opponent has left. Only the bottom table (the user's) sets this.
  final bool showOpponentLeftCountdown = false,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrlProvider = gameControllerProvider(gameId);

    // Narrow watch: only the slice this table renders. In particular it excludes
    // spectator-count and other unrelated state churn (nbWatchers, watcherNames,
    // redirectGameId, …) so a spectator joining/leaving no longer rebuilds the
    // player tables. [liveClock]'s notifiers are stable across emissions, so it
    // doesn't trigger spurious rebuilds either.
    final data = ref.watch(
      ctrlProvider.select((s) {
        final state = s.value;
        if (state == null) return null;
        return (
          game: state.game,
          gameFullId: state.gameFullId,
          stepCursor: state.stepCursor,
          timeToMove: state.timeToMove,
          canGoForward: state.canGoForward,
          isZenModeActive: state.isZenModeActive,
          moveToConfirm: state.moveToConfirm,
          liveClock: state.liveClock,
          activeClockSide: state.activeClockSide,
          // Only computed for the bottom table, so the top table stays stable.
          canShowClaimWinCountdown: showOpponentLeftCountdown && state.canShowClaimWinCountdown,
          canClaimWin: showOpponentLeftCountdown && state.game.canClaimWin,
          opponentLeftCountdown: showOpponentLeftCountdown ? state.opponentLeftCountdown : null,
        );
      }),
    );
    if (data == null) return const SizedBox.shrink();

    final boardPrefs = ref.watch(boardPreferencesProvider);
    final clockTenths =
        ref.watch(clockTenthsProvider).value ?? defaultAccountPreferences.clockTenths;

    final game = data.game;
    final youAre = game.youAre ?? Side.white;
    final mePlaying = youAre == side;

    final matchupData = game.white.user != null && game.black.user != null
        ? ref
              .watch(
                crosstableProvider((
                  userId1: game.white.user!.id,
                  userId2: game.black.user!.id,
                  matchup: true,
                )),
              )
              .value
              ?.matchup
        : null;

    final sideUser = side == Side.white ? game.white.user : game.black.user;

    final showOpponentLeft = data.canShowClaimWinCountdown && data.opponentLeftCountdown != null;

    return GamePlayer(
      game: game,
      side: side,
      socketUri: GameController.socketUri(data.gameFullId),
      matchupScore: matchupData?.users[sideUser!.id],
      materialDiff: boardPrefs.materialDifferenceFormat.visible
          ? game.materialDiffAt(data.stepCursor, side)
          : null,
      materialDifferenceFormat: boardPrefs.materialDifferenceFormat,
      timeToMove: game.sideToMove == side ? data.timeToMove : null,
      mePlaying: mePlaying,
      canGoForward: data.canGoForward,
      zenMode: data.isZenModeActive,
      clockPosition: boardPrefs.clockPosition,
      confirmMoveCallbacks: mePlaying && data.moveToConfirm != null
          ? (
              confirm: () {
                ref.read(ctrlProvider.notifier).confirmMove();
              },
              cancel: () {
                ref.read(ctrlProvider.notifier).cancelMove();
              },
            )
          : null,
      opponentLeftCallbacks: showOpponentLeft
          ? (
              countdown: data.opponentLeftCountdown!,
              canClaim: data.canClaimWin,
              onClaimWin: () {
                ref.read(ctrlProvider.notifier).forceResign();
              },
              onClaimDraw: () {
                ref.read(ctrlProvider.notifier).forceDraw();
              },
            )
          : null,
      clock: data.liveClock != null
          ? RepaintBoundary(
              child: ValueListenableBuilder(
                key: clockKey,
                valueListenable: side == Side.white ? data.liveClock!.white : data.liveClock!.black,
                builder: (context, value, _) {
                  return Clock(
                    key: ValueKey('${side.name}-clock'),
                    timeLeft: value,
                    active: data.activeClockSide == side,
                    emergencyThreshold: game.meta.clock?.emergency,
                    clockTenths: clockTenths,
                  );
                },
              ),
            )
          : game.correspondenceClock != null && game.lastPosition.fullmoves > 1
          ? CorrespondenceClock(
              duration: side == Side.white
                  ? game.correspondenceClock!.white
                  : game.correspondenceClock!.black,
              active: data.activeClockSide == side,
              resetId: game.correspondenceClock!.resetId,
              onFlag: () => ref.read(ctrlProvider.notifier).onFlag(),
            )
          : null,
    );
  }
}

/// A self-watching move list, driven by the game controller so move updates do
/// not force the [GameLayout] shell to rebuild.
class const _GameMoveList({required final GameFullId gameId, required final MoveListType type})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrlProvider = gameControllerProvider(gameId);
    final data = ref.watch(
      ctrlProvider.select((s) {
        final state = s.value;
        return state == null ? null : (steps: state.game.steps, cursor: state.stepCursor);
      }),
    );
    if (data == null) return const SizedBox.shrink();

    return MoveList(
      type: type,
      slicedMoves: data.steps
          .skip(1)
          .indexed
          .map((e) => MapEntry(e.$1, e.$2.sanMove!.san))
          .slices(2),
      currentMoveIndex: data.cursor,
      onSelectMove: (moveIndex) {
        ref.read(ctrlProvider.notifier).cursorAt(moveIndex);
      },
    );
  }
}

class const _GameBottomBar({
  required final GameFullId id,
  required final void Function(GameFullId id) onLoadGameCallback,
  required final void Function(PlayableGame game) onNewOpponentCallback,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ongoingGames = ref.watch(ongoingGamesProvider);
    final gamePrefs = ref.watch(gamePreferencesProvider);
    final boardPreferences = ref.watch(boardPreferencesProvider);
    final kidModeAsync = ref.watch(kidModeProvider);

    // Narrow watch: only the discrete flags this bar renders, so the heavy
    // menu/resign/draw/chat buttons do not rebuild on every move (the per-move
    // prev/next state is isolated in [_MoveNavButton]). Spectator-count and
    // other unrelated state churn no longer rebuilds the bar either.
    final data = ref.watch(
      gameControllerProvider(id).select((s) {
        final gameState = s.value;
        if (gameState == null) return null;
        final game = gameState.game;
        return (
          canBerserk: gameState.canBerserk,
          hasBerserked: gameState.hasBerserked,
          playable: game.playable,
          finished: game.finished,
          resignable: game.resignable,
          offeringDraw: game.opponent?.offeringDraw == true,
          offeringRematch: gameState.canOfferRematch && game.opponent?.offeringRematch == true,
          isThreefoldRepetition: game.isThreefoldRepetition == true,
          proposingTakeback: game.opponent?.proposingTakeback == true,
          isCorrespondence: game.meta.speed == Speed.correspondence,
          numPremoveLines: game.correspondenceForecast?.length,
          chatOptions: gameState.chatOptions,
          chatAvailable: gameState.chatState != null,
        );
      }),
    );

    if (data == null) return const BottomBar.empty(cupertinoGlass: true);

    final canShowChat =
        gamePrefs.enableChat == true &&
        data.chatOptions != null &&
        data.chatAvailable &&
        kidModeAsync.value == false;
    final numPremoveLines = data.numPremoveLines;
    final showNextGame =
        data.playable &&
        data.isCorrespondence &&
        !data.offeringDraw &&
        !data.isThreefoldRepetition &&
        !data.proposingTakeback;

    return BottomBar(
      cupertinoGlass: true,
      children: [
        BottomBarButton(
          label: context.l10n.menu,
          onTap: () {
            _showGameMenu(context, ref);
          },
          icon: Icons.menu,
        ),
        BottomBarGroup(
          children: [
            if (data.canBerserk)
              BottomBarButton(
                label: context.l10n.arenaBerserk,
                onTap: data.canBerserk && !data.hasBerserked
                    ? ref.read(gameControllerProvider(id).notifier).berserk
                    : null,
                icon: LichessIcons.body_cut,
              ),
            if (data.playable && data.offeringDraw)
              BottomBarButton(
                label: context.l10n.yourOpponentOffersADraw,
                highlighted: true,
                onTap: () {
                  showAdaptiveDialog<void>(
                    context: context,
                    builder: (context) => _GameNegotiationDialog(
                      title: Text(context.l10n.yourOpponentOffersADraw),
                      onAccept: () {
                        ref.read(gameControllerProvider(id).notifier).offerOrAcceptDraw();
                      },
                      onDecline: () {
                        ref.read(gameControllerProvider(id).notifier).cancelOrDeclineDraw();
                      },
                    ),
                    barrierDismissible: true,
                  );
                },
                icon: Icons.handshake_outlined,
              )
            else if (data.playable && data.isThreefoldRepetition)
              BottomBarButton(
                label: context.l10n.threefoldRepetition,
                highlighted: true,
                onTap: () {
                  showAdaptiveDialog<void>(
                    context: context,
                    builder: (context) => _ThreefoldDialog(id: id),
                    barrierDismissible: true,
                  );
                },
                icon: Icons.handshake_outlined,
              )
            else if (data.playable && data.proposingTakeback)
              BottomBarButton(
                label: context.l10n.yourOpponentProposesATakeback,
                highlighted: true,
                onTap: () {
                  showAdaptiveDialog<void>(
                    context: context,
                    builder: (context) => _GameNegotiationDialog(
                      title: Text(context.l10n.yourOpponentProposesATakeback),
                      onAccept: () {
                        ref.read(gameControllerProvider(id).notifier).acceptTakeback();
                      },
                      onDecline: () {
                        ref.read(gameControllerProvider(id).notifier).cancelOrDeclineTakeback();
                      },
                    ),
                    barrierDismissible: true,
                  );
                },
                icon: CupertinoIcons.arrowshape_turn_up_left,
              )
            else if (showNextGame)
              BottomBarButton(
                label: context.l10n.analysis,
                icon: Icons.biotech,
                badgeLabel: (numPremoveLines ?? 0) > 0 ? numPremoveLines.toString() : null,
                onTap: () {
                  final analysisOptions = ref
                      .read(gameControllerProvider(id))
                      .requireValue
                      .analysisOptions;
                  Navigator.of(context).push(AnalysisScreen.buildRoute(analysisOptions));
                },
              )
            else if (data.finished)
              BottomBarButton(
                label: context.l10n.mobileShowResult,
                highlighted: data.offeringRematch,
                onTap: () {
                  showAdaptiveDialog<void>(
                    context: context,
                    builder: (_) => GameResultDialog(
                      id: id,
                      onNewOpponentCallback: onNewOpponentCallback,
                      onBackToTournamentCallback: (tournamentId) =>
                          _backToTournament(context, tournamentId),
                      onAnalysisCallback: (options) =>
                          Navigator.of(context).push(AnalysisScreen.buildRoute(options)),
                    ),
                    barrierDismissible: true,
                  );
                },
                icon: Icons.info_outline,
              )
            else
              BottomBarButton(
                label: context.l10n.resign,
                onTap: data.resignable
                    ? boardPreferences.confirmResignAndDraw
                          ? () => _showConfirmDialog(
                              context,
                              description: Text(context.l10n.resignTheGame),
                              onConfirm: () {
                                ref.read(gameControllerProvider(id).notifier).resignGame();
                              },
                            )
                          : () {
                              ref.read(gameControllerProvider(id).notifier).resignGame();
                            }
                    : null,
                icon: Icons.flag_outlined,
              ),
            if (canShowChat) ChatBottomBarButton(options: data.chatOptions!),
            if (showNextGame)
              BottomBarButton(
                label: 'Go to the next game',
                icon: Icons.skip_next,
                onTap: ongoingGames.maybeWhen(
                  data: (games) {
                    final gamesWithMyTurn = games.where((g) => g.isMyTurn).toList();
                    if (gamesWithMyTurn.isEmpty) return null;
                    final currentIndex = gamesWithMyTurn.indexWhere((g) => g.fullId == id);
                    // If the current game is the only one where it's my turn, disable.
                    if (currentIndex != -1 && gamesWithMyTurn.length == 1) return null;
                    final nextIndex = (currentIndex + 1) % gamesWithMyTurn.length;
                    return () => onLoadGameCallback(gamesWithMyTurn[nextIndex].fullId);
                  },
                  orElse: () => null,
                ),
              ),
          ],
        ),
        BottomBarGroup(
          navigation: true,
          children: [
            _MoveNavButton(id: id, forward: false),
            _MoveNavButton(id: id, forward: true),
          ],
        ),
      ],
    );
  }

  Future<void> _showGameMenu(BuildContext context, WidgetRef ref) {
    final gameState = ref.read(gameControllerProvider(id)).requireValue;
    final boardPreferences = ref.read(boardPreferencesProvider);
    final reporter = ref.read(authControllerProvider)?.user.id;
    return showAdaptiveActionSheet(
      context: context,
      actions: [
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.settingsSettings),
          onPressed: () => showAdaptiveBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => GameSettings(id: id),
          ),
        ),
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.flipBoard),
          onPressed: () {
            ref.read(isBoardTurnedProvider.notifier).toggle();
          },
        ),
        if (gameState.game.abortable)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.abortGame),
            onPressed: () {
              ref.read(gameControllerProvider(id).notifier).abortGame();
            },
          ),
        if (gameState.game.meta.clock != null && gameState.game.canGiveTime)
          BottomSheetAction(
            makeLabel: (context) => Text(
              context.l10n.giveNbSeconds(gameState.game.meta.clock!.moreTime?.inSeconds ?? 15),
            ),
            onPressed: () {
              ref.read(gameControllerProvider(id).notifier).moreTime();
            },
          ),
        if (gameState.game.canTakeback)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.takeback),
            onPressed: () {
              ref.read(gameControllerProvider(id).notifier).offerTakeback();
            },
          ),
        if (gameState.game.me?.proposingTakeback == true)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.mobileCancelTakebackOffer),
            isDestructiveAction: true,
            onPressed: () {
              ref.read(gameControllerProvider(id).notifier).cancelOrDeclineTakeback();
            },
          ),
        if (gameState.canOfferDraw)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.offerDraw),
            onPressed: boardPreferences.confirmResignAndDraw
                ? () => _showConfirmDialog(
                    context,
                    description: Text(context.l10n.offerDraw),
                    onConfirm: () {
                      ref.read(gameControllerProvider(id).notifier).offerOrAcceptDraw();
                    },
                  )
                : () {
                    ref.read(gameControllerProvider(id).notifier).offerOrAcceptDraw();
                  },
          ),
        if (gameState.game.resignable)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.resign),
            onPressed: boardPreferences.confirmResignAndDraw
                ? () => _showConfirmDialog(
                    context,
                    description: Text(context.l10n.resignTheGame),
                    onConfirm: () {
                      ref.read(gameControllerProvider(id).notifier).resignGame();
                    },
                  )
                : () {
                    ref.read(gameControllerProvider(id).notifier).resignGame();
                  },
          ),
        if (gameState.game.canClaimWin) ...[
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.forceDraw),
            dismissOnPress: true,
            onPressed: () {
              ref.read(gameControllerProvider(id).notifier).forceDraw();
            },
          ),
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.forceResignation),
            dismissOnPress: true,
            onPressed: () {
              ref.read(gameControllerProvider(id).notifier).forceResign();
            },
          ),
        ],
        if (gameState.game.me?.offeringRematch == true)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.cancelRematchOffer),
            dismissOnPress: true,
            isDestructiveAction: true,
            onPressed: () {
              ref.read(gameControllerProvider(id).notifier).declineRematch();
            },
          )
        else if (gameState.correspondenceRematchId != null)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.cancelRematchOffer),
            dismissOnPress: true,
            isDestructiveAction: true,
            onPressed: () async {
              // dismissOnPress unmounts this context before the request
              // completes, so capture the snackbar presenter now.
              final snackBar = SnackBarPresenter.of(context);
              try {
                await ref.read(gameControllerProvider(id).notifier).cancelRematchChallenge();
              } catch (_) {
                snackBar.show('Could not cancel the rematch challenge');
              }
            },
          )
        else if (gameState.canOfferRematch && gameState.game.opponent?.offeringRematch == true) ...[
          BottomSheetAction(
            makeLabel: (context) => const Text('Accept rematch'),
            dismissOnPress: true,
            onPressed: () {
              ref.read(gameControllerProvider(id).notifier).proposeOrAcceptRematch();
            },
          ),
          BottomSheetAction(
            makeLabel: (context) => const Text('Decline rematch'),
            dismissOnPress: true,
            isDestructiveAction: true,
            onPressed: () {
              ref.read(gameControllerProvider(id).notifier).declineRematch();
            },
          ),
        ] else if (gameState.canOfferRematch && gameState.game.opponent?.onGame == true)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.rematch),
            dismissOnPress: true,
            onPressed: () {
              ref.read(gameControllerProvider(id).notifier).proposeOrAcceptRematch();
            },
          )
        // Offline opponent in a clockless game: persistent challenge, not a socket offer.
        else if (gameState.canOfferRematch &&
            gameState.game.clock == null &&
            gameState.game.me?.user != null &&
            gameState.game.opponent?.user != null)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.rematch),
            dismissOnPress: true,
            onPressed: () async {
              // dismissOnPress unmounts this context before the request
              // completes, so capture the snackbar presenter now.
              final snackBar = SnackBarPresenter.of(context);
              try {
                await ref.read(gameControllerProvider(id).notifier).challengeRematch();
              } catch (_) {
                snackBar.show('Could not send the rematch challenge');
              }
            },
          ),
        if (gameState.canGetNewOpponent)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.newOpponent),
            onPressed: () => onNewOpponentCallback(gameState.game),
          ),
        if (gameState.tournament != null)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.backToTournament),
            // While the game is played, the tournament screen goes on top so that popping it
            // returns to the game: popping back to the tournament would leave no way back to it.
            onPressed: () => gameState.game.playable
                ? Navigator.of(context).push(TournamentScreen.buildRoute(gameState.tournament!.id))
                : _backToTournament(context, gameState.tournament!.id),
          ),
        if (gameState.game.playable && gameState.game.meta.speed == Speed.correspondence ||
            gameState.game.finished)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.analysis),
            onPressed: () {
              Navigator.of(context).push(AnalysisScreen.buildRoute(gameState.analysisOptions));
            },
          ),
        if (gameState.game.opponent?.user case final opponent?
            when gameState.game.finished &&
                gameState.game.me?.user?.id == reporter &&
                ReportUserScreen.canReport(reporter, opponent.id))
          BottomSheetAction(
            makeLabel: (_) => const Text('Report opponent'),
            onPressed: () {
              if (context.mounted && ref.read(authControllerProvider)?.user.id == reporter) {
                Navigator.of(context)
                    .push(ReportUserScreen.buildRoute(opponent, gameId: id.gameId));
              }
            },
          ),
      ],
    );
  }

  Future<void> _showConfirmDialog(
    BuildContext context, {
    required Widget description,
    required VoidCallback onConfirm,
  }) async {
    final result = await showAdaptiveDialog<bool>(
      context: context,
      builder: (context) => YesNoDialog(
        title: Text(context.l10n.mobileAreYouSure),
        content: description,
        onYes: () {
          return Navigator.of(context).pop(true);
        },
        onNo: () => Navigator.of(context).pop(false),
      ),
    );
    if (result == true) {
      onConfirm();
    }
  }
}

/// A single self-watching move-navigation button (previous or next) for the
/// game bottom bar.
///
/// Isolated from [_GameBottomBar] so that the per-move changes it depends on
/// (cursor position, blink hint) repaint only this button instead of rebuilding
/// the whole bar on every move.
class const _MoveNavButton({required final GameFullId id, required final bool forward})
    extends ConsumerWidget {
  void _move(WidgetRef ref) {
    final notifier = ref.read(gameControllerProvider(id).notifier);
    if (forward) {
      notifier.cursorForward();
    } else {
      notifier.cursorBackward();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!forward) {
      final canGoBackward = ref.watch(
        gameControllerProvider(id).select((s) => s.value?.canGoBackward ?? false),
      );
      return RepeatButton(
        onLongPress: canGoBackward ? () => _move(ref) : null,
        child: BottomBarButton(
          onTap: canGoBackward ? () => _move(ref) : null,
          label: 'Previous',
          icon: CupertinoIcons.chevron_back,
          showTooltip: false,
        ),
      );
    }

    final (canGoForward, blink) = ref.watch(
      gameControllerProvider(id).select((s) {
        final state = s.value;
        if (state == null) return (false, false);
        return (
          state.canGoForward,
          state.game.playable &&
              state.stepCursor != state.game.steps.length - 1 &&
              state.game.sideToMove == state.game.youAre,
        );
      }),
    );
    return RepeatButton(
      onLongPress: canGoForward ? () => _move(ref) : null,
      child: BottomBarButton(
        onTap: canGoForward ? () => _move(ref) : null,
        label: context.l10n.next,
        icon: CupertinoIcons.chevron_forward,
        showTooltip: false,
        blink: blink,
      ),
    );
  }
}

class const _GameNegotiationDialog({
  required final Widget title,
  required final VoidCallback onAccept,
  required final VoidCallback onDecline,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    void decline() {
      Navigator.of(context).pop();
      onDecline();
    }

    void accept() {
      Navigator.of(context).pop();
      onAccept();
    }

    return PlatformAlertDialog(
      content: title,
      actions: [
        PlatformDialogAction(onPressed: accept, child: Text(context.l10n.accept)),
        PlatformDialogAction(onPressed: decline, child: Text(context.l10n.decline)),
      ],
    );
  }
}

class const _ThreefoldDialog({required final GameFullId id}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = Text(context.l10n.threefoldRepetition);

    void decline() {
      Navigator.of(context).pop();
    }

    void accept() {
      Navigator.of(context).pop();
      ref.read(gameControllerProvider(id).notifier).claimDraw();
    }

    return PlatformAlertDialog(
      content: content,
      actions: [
        PlatformDialogAction(onPressed: accept, child: Text(context.l10n.claimADraw)),
        PlatformDialogAction(onPressed: decline, child: Text(context.l10n.cancel)),
      ],
    );
  }
}

/// Navigates back to the tournament of the game shown with [context].
///
/// If we came from the tournament screen (the usual case: we were on the tournament, the game was
/// pushed on top and we played it), it is still in the navigation stack, so we pop back to it.
/// Otherwise (e.g. the game was opened from the home recent games list) there is no tournament
/// screen to go back to, so we push a fresh one.
void _backToTournament(BuildContext context, TournamentId tournamentId) {
  final navigator = Navigator.of(context);
  if (routeStackObserverOf(navigator)
          ?.containsRoute(TournamentScreen.routeName, arguments: tournamentId.value) ??
      false) {
    navigator.popUntil(
      (route) =>
          route.settings.name == TournamentScreen.routeName &&
          route.settings.arguments == tournamentId.value,
    );
  } else {
    navigator.pushHidingTabBar(TournamentScreen.buildRoute(tournamentId));
  }
}
