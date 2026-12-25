import 'dart:async';
import 'dart:math';

import 'package:chessground/chessground.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_board_params.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_clock.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_game_controller.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_game_storage.dart';
import 'package:lichess_mobile/src/model/over_the_board/over_the_board_preferences.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/utils/chessboard.dart';
import 'package:lichess_mobile/src/utils/focus_detector.dart';
import 'package:lichess_mobile/src/utils/immersive_mode.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/string.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/game/game_player.dart';
import 'package:lichess_mobile/src/view/game/game_result_dialog.dart';
import 'package:lichess_mobile/src/view/over_the_board/configure_over_the_board_game.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/clock.dart';
import 'package:lichess_mobile/src/widgets/game_layout.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/yes_no_dialog.dart';
import 'package:material_ui/material_ui.dart';

class const OverTheBoardScreen({
  /// Optional initial FEN to start the game from a custom position.
  final String? initialFen,

  /// Initial variant to be preselected in the "New Game" dialog.
  final Variant? initialVariant,
  super.key,
}) extends StatelessWidget {
  static Route<void> buildRoute({Variant? initialVariant, String? initialFen}) {
    return buildScreenRoute(
      screen: OverTheBoardScreen(initialVariant: initialVariant, initialFen: initialFen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PlatformScaffold(
      extendBodyBehindAppBar: false,
      appBar: PlatformAppBar(
        title: Text(context.l10n.mobileOverTheBoard),
        actions: [
          SemanticIconButton(
            onPressed: () => showConfigureDisplaySettings(context),
            semanticsLabel: context.l10n.settingsSettings,
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: _Body(initialVariant: initialVariant ?? Variant.standard, initialFen: initialFen),
    );
  }
}

class const _Body({required final Variant initialVariant, final String? initialFen})
    extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState() extends ConsumerState<_Body> {
  final _boardKey = GlobalKey(debugLabel: 'boardOnOverTheBoardScreen');

  Side orientation = Side.white;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // If we have an initial FEN, always show the new game dialog
      if (widget.initialFen != null) {
        if (!mounted) return;
        showConfigureGameSheet(
          context,
          isDismissible: true,
          initialVariant: widget.initialVariant,
          initialFen: widget.initialFen,
        );
        return;
      }

      final ongoingGame = await ref.read(overTheBoardGameStorageProvider).fetchOngoingGame();
      if (ongoingGame != null && ongoingGame.game.steps.length > 1 && !ongoingGame.game.finished) {
        ref
            .read(overTheBoardGameControllerProvider.notifier)
            .loadOngoingGame(ongoingGame.game, ongoingGame.timeIncrement);

        ref
            .read(overTheBoardClockProvider.notifier)
            .setupClock(
              ongoingGame.timeIncrement,
              whiteTimeLeft: ongoingGame.whiteTimeLeft,
              blackTimeLeft: ongoingGame.blackTimeLeft,
            );
      } else {
        if (!mounted) return;
        showConfigureGameSheet(context, initialVariant: widget.initialVariant, isDismissible: true);
      }
    });
  }

  Future<void> _saveGameState() async {
    if (!context.mounted) return;
    ref.read(overTheBoardClockProvider.notifier).pause();
    final clockState = ref.read(overTheBoardClockProvider);
    final gameState = ref.read(overTheBoardGameControllerProvider);
    await ref
        .read(overTheBoardGameStorageProvider)
        .save(
          gameState.game,
          timeIncrement: clockState.timeIncrement,
          whiteTimeLeft: clockState.whiteTimeLeft,
          blackTimeLeft: clockState.blackTimeLeft,
        );
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(overTheBoardGameControllerProvider);
    final overTheBoardPrefs = ref.watch(overTheBoardPreferencesProvider);

    ref.listen(overTheBoardClockProvider.select((value) => value.flagSide), (previous, flagSide) {
      if (previous == null && flagSide != null) {
        ref.read(overTheBoardGameControllerProvider.notifier).onFlag(flagSide);
      }
    });

    ref.listen(overTheBoardGameControllerProvider, (previous, newGameState) {
      if (previous?.finished == false && newGameState.finished) {
        ref.read(overTheBoardClockProvider.notifier).pause();
        Timer(const Duration(milliseconds: 500), () {
          if (context.mounted) {
            showAdaptiveDialog<void>(
              context: context,
              builder: (context) => OverTheBoardGameResultDialog(
                game: newGameState.game,
                onRematch: () {
                  setState(() {
                    orientation = orientation.opposite;
                    ref.read(overTheBoardGameControllerProvider.notifier).rematch();
                    ref.read(overTheBoardClockProvider.notifier).restart();
                    Navigator.pop(context);
                  });
                },
                onAnalysis: (options) =>
                    Navigator.of(this.context).push(AnalysisScreen.buildRoute(options)),
              ),
              barrierDismissible: true,
            );
          }
        });
      }

      if (previous?.game.isThreefoldRepetition == false &&
          newGameState.game.isThreefoldRepetition == true) {
        Timer(const Duration(milliseconds: 500), () {
          if (context.mounted) {
            ref.read(overTheBoardClockProvider.notifier).pause();
            showAdaptiveDialog<void>(
              context: context,
              builder: (context) => YesNoDialog(
                title: Text(context.l10n.threefoldRepetition),
                content: Text(context.l10n.mobileAcceptDraw),
                onYes: () {
                  Navigator.pop(context);
                  ref.read(overTheBoardGameControllerProvider.notifier).draw();
                },
                onNo: () {
                  Navigator.pop(context);
                  ref.read(overTheBoardClockProvider.notifier).resume(previous!.turn);
                },
              ),
            );
          }
        });
      }
    });

    final blindfoldMode = overTheBoardPrefs.blindfoldMode;

    return WakelockWidget(
      child: PopScope(
        onPopInvokedWithResult: (_, _) async {
          await _saveGameState();
        },
        child: FocusDetector(
          onForegroundLost: _saveGameState,
          child: Column(
            children: [
              Expanded(
                child: SafeArea(
                  child: GameLayout(
                    key: _boardKey,
                    topTable: _Player(
                      side: orientation.opposite,
                      clockKey: const ValueKey('topClock'),
                    ),
                    topTableUpsideDown:
                        !overTheBoardPrefs.flipPiecesAfterMove || orientation != gameState.turn,
                    bottomTable: _Player(
                      side: orientation,
                      clockKey: const ValueKey('bottomClock'),
                    ),
                    bottomTableUpsideDown:
                        overTheBoardPrefs.flipPiecesAfterMove && orientation != gameState.turn,
                    orientation: orientation,
                    explosionSquares: gameState.stepCursor > 0
                        ? atomicExplosionSquares(
                            gameState.game.stepAt(gameState.stepCursor - 1).position,
                            gameState.lastMove,
                          )
                        : null,
                    boardParams: GameBoardParams.interactive(
                      variant: gameState.game.meta.variant,
                      position: gameState.currentPosition,
                      playerSide: gameState.game.finished
                          ? PlayerSide.none
                          : gameState.turn == Side.white
                          ? PlayerSide.white
                          : PlayerSide.black,
                      lastMove: gameState.lastMove,
                      onMove: (move, {viaDragAndDrop}) {
                        ref.read(overTheBoardGameControllerProvider.notifier).makeMove(move);
                      },
                    ),
                    moves: gameState.moves,
                    currentMoveIndex: gameState.stepCursor,
                    boardSettingsOverrides: BoardSettingsOverrides(
                      drawShape: const DrawShapeOptions(enable: false),
                      pieceOrientationBehavior: overTheBoardPrefs.flipPiecesAfterMove
                          ? PieceOrientationBehavior.sideToPlay
                          : PieceOrientationBehavior.opponentUpsideDown,
                      pieceAssets: overTheBoardPrefs.symmetricPieces
                          ? PieceSet.symmetric.assets
                          : null,
                      enablePremoves: false,
                      blindfoldMode: blindfoldMode,
                    ),
                    userActionsBar: _BottomBar(
                      onFlipBoard: () {
                        setState(() {
                          orientation = orientation.opposite;
                        });
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _BottomBar({required final VoidCallback onFlipBoard}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(overTheBoardGameControllerProvider);
    final clock = ref.watch(overTheBoardClockProvider);

    return BottomBar(
      cupertinoGlass: true,
      children: [
        BottomBarButton(
          label: context.l10n.menu,
          onTap: () {
            _showOtbGameMenu(context, ref);
          },
          icon: Icons.menu,
        ),
        if (!clock.timeIncrement.isInfinite)
          BottomBarButton(
            label: clock.active ? 'Pause' : 'Resume',
            onTap: gameState.finished
                ? null
                : () {
                    if (clock.active) {
                      ref.read(overTheBoardClockProvider.notifier).pause();
                    } else {
                      ref.read(overTheBoardClockProvider.notifier).resume(gameState.turn);
                    }
                  },
            icon: clock.active ? CupertinoIcons.pause : CupertinoIcons.play,
          ),
        BottomBarGroup(
          navigation: true,
          children: [
            BottomBarButton(
              label: 'Previous',
              onTap: gameState.canGoBack
                  ? () {
                      ref.read(overTheBoardGameControllerProvider.notifier).goBack();
                      if (clock.active) {
                        ref
                            .read(overTheBoardClockProvider.notifier)
                            .switchSide(
                              newSideToMove: gameState.turn.opposite,
                              addIncrement: false,
                            );
                      }
                    }
                  : null,
              icon: CupertinoIcons.chevron_back,
            ),
            BottomBarButton(
              label: 'Next',
              onTap: gameState.canGoForward
                  ? () {
                      ref.read(overTheBoardGameControllerProvider.notifier).goForward();
                      if (clock.active) {
                        ref
                            .read(overTheBoardClockProvider.notifier)
                            .switchSide(
                              newSideToMove: gameState.turn.opposite,
                              addIncrement: false,
                            );
                      }
                    }
                  : null,
              icon: CupertinoIcons.chevron_forward,
            ),
          ],
        ),
        BottomBarButton(
          label: 'Takeback',
          onTap: gameState.canGoBack
              ? () {
                  ref.read(overTheBoardGameControllerProvider.notifier).goBack();
                  if (clock.active) {
                    ref
                        .read(overTheBoardClockProvider.notifier)
                        .switchSide(newSideToMove: gameState.turn.opposite, addIncrement: false);
                  }
                }
              : null,
          icon: Icons.undo,
        ),
      ],
    );
  }

  Future<void> _showOtbGameMenu(BuildContext context, WidgetRef ref) {
    final gameState = ref.read(overTheBoardGameControllerProvider);
    return showAdaptiveActionSheet(
      context: context,
      actions: [
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.mobileNewGame),
          onPressed: () => showConfigureGameSheet(
            context,
            initialVariant: gameState.game.meta.variant,
            isDismissible: true,
          ),
        ),
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.analysis),
          onPressed: () {
            if (!gameState.game.finished) {
              ref.read(overTheBoardClockProvider.notifier).pause();
            }
            unawaited(
              Navigator.of(context)
                  .push(
                    AnalysisScreen.buildRoute(
                      AnalysisOptions.pgn(
                        id: const StringId('otb_game_analysis'),
                        orientation: Side.white,
                        initialMoveCursor: gameState.stepCursor,
                        pgn: gameState.game.makePgn(),
                        isComputerAnalysisAllowed: true,
                        variant: gameState.game.meta.variant,
                      ),
                    ),
                  )
                  .whenComplete(() {
                    final currentGame = ref.read(overTheBoardGameControllerProvider);
                    if (!currentGame.game.finished) {
                      ref.read(overTheBoardClockProvider.notifier).resume(currentGame.turn);
                    }
                  }),
            );
          },
        ),
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.flipBoard),
          onPressed: onFlipBoard,
        ),
        if (gameState.game.drawable)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.offerDraw),
            onPressed: () {
              final offerer = gameState.turn.name.capitalize();
              showAdaptiveDialog<void>(
                context: context,
                builder: (context) => YesNoDialog(
                  title: Text('${context.l10n.draw}?'),
                  content: Text('$offerer offers draw. Does opponent accept?'),
                  onYes: () {
                    Navigator.pop(context);
                    ref.read(overTheBoardGameControllerProvider.notifier).draw();
                  },
                  onNo: () => Navigator.pop(context),
                ),
              );
            },
          ),
        if (gameState.game.resignable)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.resign),
            onPressed: () {
              final offerer = gameState.turn.name.capitalize();
              showAdaptiveDialog<void>(
                context: context,
                builder: (context) => YesNoDialog(
                  title: Text('${context.l10n.resign}?'),
                  content: Text('Are you sure you want to resign as $offerer?'),
                  onYes: () {
                    Navigator.pop(context);
                    ref.read(overTheBoardGameControllerProvider.notifier).resign();
                  },
                  onNo: () => Navigator.pop(context),
                ),
              );
            },
          ),
      ],
    );
  }
}

class const _Player({required final Key clockKey, required final Side side})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(overTheBoardGameControllerProvider);
    final boardPreferences = ref.watch(boardPreferencesProvider);
    final timeIncrement = ref.watch(overTheBoardClockProvider.select((c) => c.timeIncrement));

    return GamePlayer(
      game: gameState.game,
      side: side,
      materialDiff: boardPreferences.materialDifferenceFormat.visible
          ? gameState.currentMaterialDiff(side)
          : null,
      materialDifferenceFormat: boardPreferences.materialDifferenceFormat,
      shouldLinkToUserProfile: false,
      clock: timeIncrement.isInfinite ? null : _OtbPlayerClock(side: side, clockKey: clockKey),
    );
  }
}

/// The clock of [side], self-watching so that a running clock rebuilds only itself.
class const _OtbPlayerClock({required final Side side, required final Key clockKey})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clock = ref.watch(overTheBoardClockProvider);
    final clockTenths =
        ref.watch(clockTenthsProvider).value ?? defaultAccountPreferences.clockTenths;

    return Clock(
      key: clockKey,
      timeLeft: Duration(milliseconds: max(0, clock.timeLeft(side)!.inMilliseconds)),
      active: clock.activeClock == side,
      emergencyThreshold: Duration(
        seconds: (clock.timeIncrement.time * 0.125).clamp(10, 60).toInt(),
      ),
      clockTenths: clockTenths,
    );
  }
}
