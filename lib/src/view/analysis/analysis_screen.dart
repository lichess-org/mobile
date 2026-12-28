import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_preferences.dart';
import 'package:lichess_mobile/src/model/analysis/practice_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_controller.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_models.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_progress.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_repository.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/focus_detector.dart';
import 'package:lichess_mobile/src/utils/immersive_mode.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_actions.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_layout.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_player_widget.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_settings_screen.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_share_screen.dart';
import 'package:lichess_mobile/src/view/analysis/board_size_toggle_button.dart';
import 'package:lichess_mobile/src/view/analysis/conditional_premoves.dart';
import 'package:lichess_mobile/src/view/analysis/game_analysis_board.dart';
import 'package:lichess_mobile/src/view/analysis/practice_panel.dart';
import 'package:lichess_mobile/src/view/analysis/retro_screen.dart';
import 'package:lichess_mobile/src/view/analysis/server_analysis.dart';
import 'package:lichess_mobile/src/view/analysis/tree_view.dart';
import 'package:lichess_mobile/src/view/engine/engine_button.dart';
import 'package:lichess_mobile/src/view/engine/engine_gauge.dart';
import 'package:lichess_mobile/src/view/engine/engine_lines.dart';
import 'package:lichess_mobile/src/view/explorer/explorer_view.dart';
import 'package:lichess_mobile/src/view/game/exported_game_title.dart';
import 'package:lichess_mobile/src/view/game/game_common_widgets.dart';
import 'package:lichess_mobile/src/view/opening_trainer/opening_trainer_panel.dart';
import 'package:lichess_mobile/src/view/study/add_pgn_to_study_screen.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_screen.dart';
import 'package:lichess_mobile/src/view/user/user_or_profile_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/adaptive_choice_picker.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/move_times_chart.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_context_menu_button.dart';
import 'package:lichess_mobile/src/widgets/recommended_puzzle_training.dart';
import 'package:lichess_mobile/src/widgets/user.dart';
import 'package:lichess_mobile/src/widgets/variant_app_bar_title.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

final _logger = Logger('AnalysisScreen');

/// The fields of [AnalysisState] shown by [_AnalysisScreen] and its app bar.
typedef _AnalysisScreenData = ({
  ExportedGame? archivedGame,
  Variant variant,
  Side pov,
  bool isComputerAnalysisAllowed,
  bool hasChartClocks,
  EvaluationContext evaluationContext,
});

class const AnalysisScreen({
  required final AnalysisOptions options,
  final OpeningTrainerArgs? initialOpeningTrainer,
  super.key,
}) extends StatelessWidget {
  static Route<dynamic> buildRoute(AnalysisOptions options) {
    return buildScreenRoute(screen: AnalysisScreen(options: options));
  }

  /// Opens [AnalysisScreen] configured for an [OpeningLine].
  ///
  /// When [OpeningTrainerArgs.startInPreview] is `true`, the full opening line is loaded into the
  /// move tree with the trainer inactive; otherwise inline Opening Trainer mode starts immediately.
  static Route<dynamic> buildOpeningTrainerRoute(OpeningTrainerArgs args) {
    final options = AnalysisOptions.pgn(
      id: openingTrainerContextId(args.line),
      orientation: args.side,
      initialMoveCursor: 0,
      pgn: args.startInPreview ? args.line.toPgn() : '',
      variant: Variant.standard,
      isComputerAnalysisAllowed: true,
    );
    return buildScreenRoute(
      screen: AnalysisScreen(
        options: options,
        initialOpeningTrainer: args.startInPreview ? null : args,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _AnalysisScreen(options: options, initialOpeningTrainer: initialOpeningTrainer);
  }
}

class const _AnalysisScreen({
  required final AnalysisOptions options,
  final OpeningTrainerArgs? initialOpeningTrainer,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState() extends ConsumerState<_AnalysisScreen> {
  @override
  Widget build(BuildContext context) {
    final ctrlProvider = analysisControllerProvider(widget.options);
    // Only the fields shown by the screen and its app bar: the screen is not rebuilt on every move,
    // which would also redraw the pinned bar buttons on iOS 26.
    final asyncState = ref.watch(
      ctrlProvider.select(
        (s) => switch (s) {
          AsyncData(value: final state) => AsyncData<_AnalysisScreenData>((
            archivedGame: state.archivedGame,
            variant: state.variant,
            pov: state.pov,
            isComputerAnalysisAllowed: state.isComputerAnalysisAllowed,
            hasChartClocks: state.chartClocks.isNotEmpty,
            evaluationContext: state.evaluationContext,
          )),
          AsyncError(:final error, :final stackTrace) => AsyncError<_AnalysisScreenData>(
            error,
            stackTrace,
          ),
          _ => const AsyncLoading<_AnalysisScreenData>(),
        },
      ),
    );

    final value = asyncState.value;
    final isOpeningTrainerActive =
        value != null &&
        ref.watch(
          openingTrainerControllerProvider(value.evaluationContext).select((t) => t.isActive),
        );
    if (asyncState case AsyncError(:final error, :final stackTrace)) {
      _logger.severe('Cannot load analysis:', error, stackTrace);
    }
    final shareActions = value != null
        ? _shareMenuActions(
            archivedGame: value.archivedGame,
            pov: value.pov,
            isComputerAnalysisAllowed: value.isComputerAnalysisAllowed,
          )
        : const <ContextMenuAction>[];

    // The same tree in every state, so that the scaffold and its app bar are updated, not replaced,
    // once the analysis is loaded.
    return WakelockWidget(
      child: PlatformScaffold(
        extendBodyBehindAppBar: false,
        resizeToAvoidBottomInset: false,
        appBar: PlatformAppBar(
          compactButtons: true,
          title: isOpeningTrainerActive
              ? const Text('Opening Trainer')
              : switch (value?.archivedGame) {
                  final archivedGame? => ExportedGameTitle(
                    meta: archivedGame.meta,
                    lastMoveAt: archivedGame.data.lastMoveAt,
                    isImport: archivedGame.source.isImport,
                    importDate: archivedGame.data.importDate,
                    isTournament: archivedGame.data.arenaTournamentId != null,
                  ),
                  null when value != null => VariantAppBarTitle(
                    variant: value.variant,
                    title: context.l10n.analysis,
                  ),
                  null => const ExportedGameTitleLoading(),
                },
          actions: [
            if (value != null)
              ContextMenuIconButton(
                icon: const Icon(Icons.more_horiz),
                semanticsLabel: context.l10n.menu,
                actions: [
                  if (value.archivedGame case final archivedGame?)
                    ContextMenuAction(
                      icon: archivedGame.data.bookmarked == true
                          ? Icons.bookmark_remove_outlined
                          : Icons.bookmark_add_outlined,
                      label: archivedGame.data.bookmarked == true
                          ? context.l10n.mobileRemoveBookmark
                          : context.l10n.bookmarkThisGame,
                      onPressed: () => ref.read(ctrlProvider.notifier).toggleBookmark(),
                    ),
                  if (shareActions.isNotEmpty)
                    ContextMenuAction(
                      icon: Theme.of(context).platform == TargetPlatform.iOS
                          ? Icons.ios_share_outlined
                          : Icons.share_outlined,
                      label: context.l10n.mobileShare,
                      onPressed: null,
                      submenu: shareActions,
                    ),
                ],
              ),
          ],
        ),
        body: switch (asyncState) {
          AsyncData(:final value) => _TabbedBody(
            options: widget.options,
            initialOpeningTrainer: widget.initialOpeningTrainer,
            // Move times can only be shown for games played with a clock.
            showMoveTimes: value.hasChartClocks,
          ),
          AsyncError() => FullScreenRetryRequest(onRetry: () => ref.invalidate(ctrlProvider)),
          _ => const Center(child: CircularProgressIndicator.adaptive()),
        },
      ),
    );
  }

  List<ContextMenuAction> _shareMenuActions({
    required ExportedGame? archivedGame,
    required Side pov,
    required bool isComputerAnalysisAllowed,
  }) {
    return [
      // Share the original game from the server: URL, GIF and PGN downloads.
      if (archivedGame != null)
        ...makeFinishedGameShareMenuActions(
          context,
          ref,
          gameId: archivedGame.id,
          orientation: pov,
          finished: archivedGame.finished,
        ),
      // share position as FEN can be used to quickly analyze a position, so engine must be allowed to access
      if (isComputerAnalysisAllowed)
        ContextMenuAction(
          label: context.l10n.mobileSharePositionAsFEN,
          onPressed: () {
            final currentState = ref.read(analysisControllerProvider(widget.options)).requireValue;
            launchShareDialog(context, ShareParams(text: currentState.currentPosition.fen));
          },
        ),
      // Shares the current PGN, including local analysis and edited tags. Can be
      // used to quickly analyze a position, so the engine must be allowed to access.
      if (isComputerAnalysisAllowed)
        ContextMenuAction(
          label: context.l10n.mobileShareLocalAnalysisPgn,
          onPressed: () {
            Navigator.of(context).push(AnalysisShareScreen.buildRoute(options: widget.options));
          },
        ),
    ];
  }
}

OpeningTrainerCallbacks _makeOpeningTrainerCallbacks(WidgetRef ref, AnalysisOptions options) {
  final ctrlProvider = analysisControllerProvider(options);
  final notifier = ref.read(ctrlProvider.notifier);
  return OpeningTrainerCallbacks(
    playMove: notifier.onUserMove,
    jumpToPath: notifier.userJump,
    getCurrentPosition: () => ref.read(ctrlProvider).value?.currentPosition,
    getCurrentPath: () => ref.read(ctrlProvider).requireValue.currentPath,
    getMovesOnPath: notifier.movesOnPath,
    getCurrentNodeEval: () => ref.read(ctrlProvider).value?.currentNode.eval,
    onRequestEval: notifier.requestEval,
    onExit: notifier.requestEval,
  );
}

({String? eco, String? openingName}) _resolvedOpeningInfo(
  AnalysisState state,
  OpeningTrainerState? trainer,
) {
  final line = trainer?.isActive == true ? trainer!.line : null;
  final name =
      line?.name ??
      state.currentNode.opening?.name ??
      state.currentBranchOpening?.name ??
      state.contextOpening?.name ??
      state.archivedGame?.data.opening?.name ??
      state.pgnHeaders['Opening'];
  final eco =
      line?.eco ??
      state.currentNode.opening?.eco ??
      state.currentBranchOpening?.eco ??
      state.contextOpening?.eco ??
      state.archivedGame?.data.opening?.eco ??
      state.pgnHeaders['ECO'];
  return (eco: eco, openingName: name);
}

({String pgn, String? suggestedName}) _exportStudyData(
  WidgetRef ref,
  AnalysisOptions options,
  AnalysisState state,
  OpeningTrainerState? trainer,
) {
  final info = _resolvedOpeningInfo(state, trainer);
  final pgn = ref
      .read(analysisControllerProvider(options).notifier)
      .makeExportPgnWithOpening(eco: info.eco, openingName: info.openingName);
  final suggestedName = switch ((info.eco, info.openingName)) {
    (final eco?, final name?) when eco.isNotEmpty && name.isNotEmpty => '$eco $name',
    (_, final name?) when name.isNotEmpty => name,
    _ => null,
  };
  return (pgn: pgn, suggestedName: suggestedName);
}

/// Owns the tab list and its controller.
///
/// Which tabs are available depends on the loaded game, so the list can only be built once the
/// analysis state is available.
class const _TabbedBody({
  required final AnalysisOptions options,
  final OpeningTrainerArgs? initialOpeningTrainer,
  required final bool showMoveTimes,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_TabbedBody> createState() => _TabbedBodyState();
}

class _TabbedBodyState() extends ConsumerState<_TabbedBody> with SingleTickerProviderStateMixin {
  late final List<AnalysisTab> tabs;
  late final TabController _tabController;

  /// Whether the board is small, once switched with the bottom bar button; not persisted.
  bool? _smallBoard;
  bool _trainerAutoStarted = false;

  @override
  void initState() {
    super.initState();

    tabs = [
      AnalysisTab.explorer,
      AnalysisTab.moves,
      if (widget.options case ArchivedGame()) AnalysisTab.summary,
      if (widget.showMoveTimes) AnalysisTab.moveTimes,
      if (widget.options case ActiveCorrespondenceGame()) AnalysisTab.conditionalPremoves,
    ];

    _tabController = TabController(
      vsync: this,
      initialIndex: tabs.indexOf(AnalysisTab.moves),
      length: tabs.length,
    );

    final trainerArgs = widget.initialOpeningTrainer;
    if (trainerArgs != null && !_trainerAutoStarted) {
      _trainerAutoStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final state = ref.read(analysisControllerProvider(widget.options)).value;
        if (state == null) return;
        ref
            .read(openingTrainerControllerProvider(state.evaluationContext).notifier)
            .start(trainerArgs, _makeOpeningTrainerCallbacks(ref, widget.options));
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final smallBoard = _smallBoard ?? isSmallBoardByDefault(context);
    return _Body(
      options: widget.options,
      controller: _tabController,
      tabs: tabs,
      smallBoard: smallBoard,
      onToggleSmallBoard: () => setState(() => _smallBoard = !smallBoard),
    );
  }
}

class const _Body({
  required final AnalysisOptions options,
  required final TabController controller,
  required final List<AnalysisTab> tabs,
  required final bool smallBoard,
  required final VoidCallback onToggleSmallBoard,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysisPrefs = ref.watch(analysisPreferencesProvider);
    final enginePrefs = ref.watch(engineEvaluationPreferencesProvider);
    final showEvaluationGauge = analysisPrefs.showEvaluationGauge;
    final numEvalLines = enginePrefs.numEvalLines;

    final ctrlProvider = analysisControllerProvider(options);
    final analysisState = ref.watch(ctrlProvider).requireValue;

    final isEngineAvailable = analysisState.isEngineAvailable(enginePrefs);
    final isPracticeActive = ref.watch(
      practiceControllerProvider(analysisState.evaluationContext).select((p) => p.isActive),
    );
    final trainerState = ref.watch(
      openingTrainerControllerProvider(analysisState.evaluationContext),
    );
    final isTrainerActive = trainerState.isActive;
    final hideSpoilers = isPracticeActive || (isTrainerActive && !trainerState.showEngineSpoilers);
    final currentNode = analysisState.currentNode;
    final pov = analysisState.pov;

    ref.listen<int>(ctrlProvider.select((s) => s.value?.currentPosition.ply ?? 0), (prev, next) {
      if (prev == next) return;
      final ctx = analysisState.evaluationContext;
      final trainer = ref.read(openingTrainerControllerProvider(ctx));
      if (!trainer.isActive || trainer.isBusy) return;
      final pos = ref.read(ctrlProvider).value?.currentPosition;
      if (pos != null && trainer.currentPosition?.fen != pos.fen) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            ref.read(openingTrainerControllerProvider(ctx).notifier).syncWithCurrentPath();
          }
        });
      }
    });

    Widget? boardFooter;
    Widget? boardHeader;
    if (analysisState.archivedGame != null) {
      final hasClock =
          analysisState.isOnMainline &&
          analysisState.currentPosition.ply < analysisState.archivedGame!.steps.length;
      final footerPlayer = analysisState.archivedGame!.playerOf(pov);
      final headerPlayer = analysisState.archivedGame!.playerOf(pov.opposite);
      final footerClock = hasClock
          ? analysisState.archivedGame!.archivedClockOf(pov, analysisState.currentPosition.ply)
          : null;
      final headerClock = hasClock
          ? analysisState.archivedGame!.archivedClockOf(
              pov.opposite,
              analysisState.currentPosition.ply,
            )
          : null;
      final resultString = analysisState.pgnHeaders.get('Result');
      final result = resultString != null
          ? AnalysisGameResult.resultFromPgnResult(resultString)
          : null;
      boardFooter = AnalysisPlayerWidget(
        playerNameWidget: _PlayerName(player: footerPlayer),
        clock: footerClock,
        isSideToMove: analysisState.currentPosition.turn == pov,
        result: result,
        side: pov,
      );
      boardHeader = AnalysisPlayerWidget(
        playerNameWidget: _PlayerName(player: headerPlayer),
        clock: headerClock,
        isSideToMove: analysisState.currentPosition.turn == pov.opposite,
        result: result,
        side: pov.opposite,
      );
    } else if (options case Pgn()) {
      final playerWidgets = playerWidgetsFromPgnHeaders(
        pgnHeaders: analysisState.pgnHeaders,
        sideToMove: analysisState.currentPosition.turn,
        whiteClock: analysisState.currentPosition.turn == Side.white
            ? analysisState.clocks?.parentClock
            : analysisState.clocks?.clock,
        blackClock: analysisState.currentPosition.turn == Side.black
            ? analysisState.clocks?.parentClock
            : analysisState.clocks?.clock,
      );

      (boardFooter, boardHeader) = pov == Side.white
          ? (playerWidgets.white, playerWidgets.black)
          : (playerWidgets.black, playerWidgets.white);
    }

    return FocusDetector(
      onFocusRegained: () {
        if (context.mounted) {
          ref.read(analysisControllerProvider(options).notifier).onFocusRegained();
        }
      },
      child: AnalysisLayout(
        tabs: tabs,
        tabController: controller,
        pov: pov,
        sideToMove: analysisState.currentPosition.turn,
        boardBuilder: (context, boardSize, borderRadius) =>
            GameAnalysisBoard(options: options, boardSize: boardSize, boardRadius: borderRadius),
        smallBoard: smallBoard,
        boardHeader: boardHeader,
        boardFooter: boardFooter,
        engineGaugeBuilder:
            !hideSpoilers && showEvaluationGauge && analysisState.hasAvailableEval(enginePrefs)
            ? (context) {
                return EngineGauge(params: analysisState.engineGaugeParams(enginePrefs));
              }
            : null,
        engineLines:
            !hideSpoilers && isEngineAvailable && numEvalLines > 0 && analysisPrefs.showEngineLines
            ? EngineLines(
                filters: (
                  context: analysisState.evaluationContext,
                  path: analysisState.currentPath,
                ),
                onTapMove: ref.read(ctrlProvider.notifier).onUserMove,
                analysisState: analysisState,
              )
            : null,
        overridePanel: isTrainerActive
            ? OpeningTrainerPanel(
                evaluationContext: analysisState.evaluationContext,
                moveTreeWidget: AnalysisTreeView(options),
                onExit: () => ref
                    .read(
                      openingTrainerControllerProvider(analysisState.evaluationContext).notifier,
                    )
                    .stop(),
              )
            : isPracticeActive
            ? PracticePanel(
                evaluationContext: analysisState.evaluationContext,
                onExit: () => ref
                    .read(practiceControllerProvider(analysisState.evaluationContext).notifier)
                    .stop(),
              )
            : null,
        bottomBar: _BottomBar(
          options: options,
          tabController: controller,
          smallBoard: smallBoard,
          onToggleSmallBoard: onToggleSmallBoard,
        ),
        bottomBarOverContent: true,
        pockets: analysisState.currentPosition.pockets,
        children: [
          ExplorerView(
            pov: pov,
            isComputerAnalysisAllowed: analysisState.isComputerAnalysisAllowed,
            position: currentNode.position,
            opening: explorerOpening(
              context,
              variant: analysisState.variant,
              isRootNode: analysisState.currentNode.isRoot,
              nodeOpening: analysisState.currentNode.opening,
              branchOpening: analysisState.currentBranchOpening,
            ),
            onMoveSelected: (move) {
              ref.read(ctrlProvider.notifier).onUserMove(move);
            },
          ),
          AnalysisTreeView(options),
          if (options case ArchivedGame())
            ServerAnalysisSummary(
              serverAnalysisSource: analysisState.serverAnalysisSource,
              playersAnalysis: analysisState.playersAnalysis,
              pgnHeaders: analysisState.pgnHeaders,
              whiteUser: analysisState.archivedGame?.white.user,
              blackUser: analysisState.archivedGame?.black.user,
              root: analysisState.root,
              evaluationContext: analysisState.evaluationContext,
              division: analysisState.division,
              openingName:
                  analysisState.archivedGame?.data.opening?.name ??
                  analysisState.contextOpening?.name ??
                  analysisState.currentBranchOpening?.name,
              rootPly: analysisState.root.position.ply,
              currentNodePly: analysisState.currentPosition.ply,
              isOnMainline: analysisState.isOnMainline,
              onJumpToNode: ref
                  .read(analysisControllerProvider(options).notifier)
                  .jumpToNthNodeOnMainline,
              getCurrentPath: () =>
                  ref.read(analysisControllerProvider(options)).requireValue.currentPath,
              acplChartParams: analysisState.acplChartData != null
                  ? (
                      acplChartData: analysisState.acplChartData!,
                      division: analysisState.division,
                      rootPly: analysisState.root.position.ply,
                      currentNodePly: analysisState.currentPosition.ply,
                      isOnMainline: analysisState.isOnMainline,
                      onJumpToNode: ref
                          .read(analysisControllerProvider(options).notifier)
                          .jumpToNthNodeOnMainline,
                    )
                  : null,
              onRequestServerAnalysis: ref.read(ctrlProvider.notifier).requestServerAnalysis,
            ),
          if (tabs.contains(AnalysisTab.moveTimes))
            ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0.0),
                  child: ListSectionHeader(title: Text(context.l10n.moveTimes)),
                ),
                MoveTimesChart(
                  params: (
                    moveTimes: analysisState.chartMoveTimes,
                    clocks: analysisState.chartClocks,
                    division: analysisState.division,
                    rootPly: analysisState.root.position.ply,
                    currentNodePly: analysisState.currentPosition.ply,
                    isOnMainline: analysisState.isOnMainline,
                    onJumpToNode: ref
                        .read(analysisControllerProvider(options).notifier)
                        .jumpToNthNodeOnMainline,
                  ),
                ),
              ],
            ),
          if (options case ActiveCorrespondenceGame()) ConditionalPremoves(options),
        ],
      ),
    );
  }
}

class const _PlayerName({required final Player player}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return player.user != null
        ? UserFullNameWidget.player(
            user: player.user,
            name: player.name,
            rating: player.rating,
            ratingDiff: player.ratingDiff,
            provisional: player.provisional,
            aiLevel: player.aiLevel,
            style: const TextStyle(fontWeight: FontWeight.bold),
            onTap: () => Navigator.of(context).push(UserOrProfileScreen.buildRoute(player.user!)),
          )
        : Text(player.fullName(context.l10n));
  }
}

class const _BottomBar({
  required final AnalysisOptions options,
  required final TabController tabController,
  required final bool smallBoard,
  required final VoidCallback onToggleSmallBoard,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrlProvider = analysisControllerProvider(options);
    final analysisState = ref.watch(ctrlProvider).requireValue;
    final isPracticeActive = ref.watch(
      practiceControllerProvider(analysisState.evaluationContext).select((p) => p.isActive),
    );
    final trainerState = ref.watch(
      openingTrainerControllerProvider(analysisState.evaluationContext),
    );
    final isTrainerActive = trainerState.isActive;
    final lockNormalNav = isPracticeActive || isTrainerActive;

    return BottomBar(
      cupertinoGlass: true,
      children: [
        BottomBarGroup(
          children: [
            BottomBarButton(
              label: context.l10n.menu,
              onTap: () {
                _showAnalysisMenu(context, ref);
              },
              icon: Icons.menu,
            ),
            if (canToggleBoardSize(context))
              BoardSizeToggleButton(smallBoard: smallBoard, onTap: onToggleSmallBoard),
          ],
        ),
        if (isTrainerActive)
          BottomBarButton(
            label: 'Exit training',
            showLabel: true,
            icon: Icons.close,
            onTap: () => ref
                .read(openingTrainerControllerProvider(analysisState.evaluationContext).notifier)
                .stop(),
          )
        else if (isPracticeActive)
          BottomBarButton(
            label: 'Exit practice',
            showLabel: true,
            icon: Icons.close,
            onTap: () => ref
                .read(practiceControllerProvider(analysisState.evaluationContext).notifier)
                .stop(),
          )
        else if (analysisState.isComputerAnalysisAllowed)
          EngineToggleButton(
            filters: (context: analysisState.evaluationContext, path: analysisState.currentPath),
            savedEval: analysisState.currentNode.eval,
            isEnabled: analysisState.isEngineAllowed,
            onToggle: () => ref.read(ctrlProvider.notifier).toggleEngine(),
            onGoDeeper: () => ref.read(ctrlProvider.notifier).requestEval(goDeeper: true),
          ),
        BottomBarGroup(
          navigation: true,
          children: [
            RepeatButton(
              onLongPress: !lockNormalNav && analysisState.canGoBack
                  ? () => _moveBackward(ref, fastSeek: true)
                  : null,
              child: BottomBarButton(
                key: const ValueKey('goto-previous'),
                onTap: isTrainerActive
                    ? (trainerState.canTakeBack
                          ? () => ref
                                .read(
                                  openingTrainerControllerProvider(analysisState.evaluationContext)
                                      .notifier,
                                )
                                .takeBack()
                          : null)
                    : analysisState.canGoBack
                    ? () => _moveBackward(ref, isPracticeActive: isPracticeActive)
                    : null,
                label: 'Previous',
                icon: CupertinoIcons.chevron_back,
                showTooltip: false,
              ),
            ),
            RepeatButton(
              onLongPress: !lockNormalNav && analysisState.canGoNext
                  ? () => _moveForward(ref, fastSeek: true)
                  : null,
              child: BottomBarButton(
                key: const ValueKey('goto-next'),
                icon: CupertinoIcons.chevron_forward,
                label: context.l10n.next,
                onTap: !lockNormalNav && analysisState.canGoNext ? () => _moveForward(ref) : null,
                showTooltip: false,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _moveForward(WidgetRef ref, {bool fastSeek = false}) =>
      ref.read(analysisControllerProvider(options).notifier).userNext(fastSeek: fastSeek);

  void _moveBackward(WidgetRef ref, {bool fastSeek = false, bool isPracticeActive = false}) {
    final notifier = ref.read(analysisControllerProvider(options).notifier);
    if (isPracticeActive) {
      final ctx = ref.read(analysisControllerProvider(options)).requireValue.evaluationContext;
      ref
          .read(practiceControllerProvider(ctx).notifier)
          .onNavigateBack(() => notifier.userPrevious());
    } else {
      notifier.userPrevious(fastSeek: fastSeek);
    }
  }

  Future<void> _showAnalysisMenu(BuildContext context, WidgetRef ref) {
    final analysisState = ref.read(analysisControllerProvider(options)).requireValue;
    final evalPrefs = ref.read(engineEvaluationPreferencesProvider);
    final authUser = ref.read(authControllerProvider);
    final mySide = authUser != null
        ? analysisState.archivedGame?.playerSideOf(authUser.user.id)
        : null;
    final trainerState = ref.read(
      openingTrainerControllerProvider(analysisState.evaluationContext),
    );
    final trainerNotifier = ref.read(
      openingTrainerControllerProvider(analysisState.evaluationContext).notifier,
    );
    final isPracticeActive = ref
        .read(practiceControllerProvider(analysisState.evaluationContext))
        .isActive;
    final openingInfo = _resolvedOpeningInfo(analysisState, trainerState);

    OpeningLine? matchedOpeningLine;
    if (!trainerState.isActive &&
        !isPracticeActive &&
        analysisState.isComputerAnalysisAllowed &&
        analysisState.variant == Variant.standard &&
        openingInfo.openingName != null &&
        openingInfo.openingName!.isNotEmpty) {
      final linesAsync = ref.read(allOpeningLinesProvider);
      matchedOpeningLine = switch (linesAsync) {
        AsyncData(:final value) => matchOpeningLine(
          lines: value,
          openingName: openingInfo.openingName,
        ),
        _ => null,
      };
    }

    return showAdaptiveActionSheet(
      context: context,
      actions: [
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.settingsSettings),
          onPressed: () =>
              Navigator.of(context).push(AnalysisSettingsScreen.buildRoute(options: options)),
        ),
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.flipBoard),
          onPressed: () => ref.read(analysisControllerProvider(options).notifier).toggleBoard(),
        ),
        if (options case Standalone()) ...[
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.mobileClearMoves),
            onPressed: () => ref
                .read(analysisControllerProvider(options).notifier)
                .clearSavedStandaloneAnalysis(),
          ),
          // Only allow changing the variant if this is standalone analysis entered from the home screen,
          // but not for any other case like puzzle analysis or an active correspondence game.
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.variant),
            onPressed: () => showChoicePicker<Variant>(
              context,
              choices: readSupportedVariants
                  .where(
                    (variant) => variant != Variant.fromPosition && variant != Variant.chess960,
                  )
                  .toList(),
              selectedItem: analysisState.variant,
              labelBuilder: (variant) => VariantLabel(variant),
              onSelectedItemChanged: (Variant variant) =>
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    ref
                        .read(analysisControllerProvider(options).notifier)
                        .clearSavedStandaloneAnalysis();
                    Navigator.of(context).pushReplacementHidingTabBar(
                      buildScreenRoute<dynamic>(
                        screen: AnalysisScreen(
                          options: (options as Standalone).copyWith(variant: variant),
                        ),
                        transitionDuration: Duration.zero,
                      ),
                    );
                  }),
            ),
          ),
        ],
        if (analysisState.isEngineAvailable(evalPrefs) &&
            analysisState.canShowThreat &&
            !ref.read(practiceControllerProvider(analysisState.evaluationContext)).isActive)
          BottomSheetAction(
            makeLabel: (context) => Text(
              analysisState.engineInThreatMode
                  ? context.l10n.mobileStopShowingThreat
                  : context.l10n.showThreat,
            ),
            onPressed: () =>
                ref.read(analysisControllerProvider(options).notifier).toggleEngineThreatMode(),
          ),
        if (analysisState.archivedGame?.data.arenaTournamentId != null)
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.viewTournament),
            onPressed: () {
              Navigator.of(context).push(
                TournamentScreen.buildRoute(analysisState.archivedGame!.data.arenaTournamentId!),
              );
            },
          ),
        if (options case ArchivedGame())
          if (analysisState.canRequestServerAnalysis)
            BottomSheetAction(
              makeLabel: (context) => Text(context.l10n.requestAComputerAnalysis),
              onPressed: () {
                if (authUser == null) {
                  showSnackBar(context, context.l10n.youNeedAnAccountToDoThat);
                  return;
                }
                ref
                    .read(analysisControllerProvider(options).notifier)
                    .requestServerAnalysis()
                    .catchError((Object e) {
                      if (context.mounted) {
                        showSnackBar(context, e.toString(), type: SnackBarType.error);
                      }
                    });
                tabController.animateTo(2);
              },
            ),
        if (options case ArchivedGame())
          if (analysisState.isComputerAnalysisAllowed)
            if (mySide != null)
              BottomSheetAction(
                makeLabel: (context) => Text(context.l10n.learnFromYourMistakes),
                onPressed: () => Navigator.of(context).push(
                  RetroScreen.buildRoute((id: options.gameId!, initialSide: analysisState.pov)),
                ),
              )
            else ...[
              BottomSheetAction(
                makeLabel: (context) => Text(context.l10n.reviewWhiteMistakes),
                onPressed: () => Navigator.of(context)
                    .push(RetroScreen.buildRoute((id: options.gameId!, initialSide: Side.white))),
              ),
              BottomSheetAction(
                makeLabel: (context) => Text(context.l10n.reviewBlackMistakes),
                onPressed: () => Navigator.of(context)
                    .push(RetroScreen.buildRoute((id: options.gameId!, initialSide: Side.black))),
              ),
            ],
        // board editor can be used to quickly analyze a position, so engine must be allowed to access
        if (analysisState.isComputerAnalysisAllowed) ...[
          if (trainerState.isActive) ...[
            BottomSheetAction(
              makeLabel: (context) => const Text('Exit opening trainer'),
              onPressed: trainerNotifier.stop,
            ),
            BottomSheetAction(
              makeLabel: (context) => Text(
                ref.read(openingTrainerShowMoveTreeProvider) ? 'Hide move tree' : 'Show move tree',
              ),
              onPressed: () => ref.read(openingTrainerShowMoveTreeProvider.notifier).toggle(),
            ),
            BottomSheetAction(
              makeLabel: (context) => Text(
                trainerState.showEngineSpoilers
                    ? 'Hide engine evaluation'
                    : 'Show engine evaluation',
              ),
              onPressed: trainerNotifier.toggleEngineSpoilers,
            ),
            BottomSheetAction(
              makeLabel: (context) => const Text('Replay opening line'),
              onPressed: () => trainerNotifier.replay(swapSide: trainerState.sideChoice == .both),
            ),
            BottomSheetAction(
              makeLabel: (context) => Text(
                trainerState.explorerSource == .off
                    ? 'Opponent replies: Line only ✓'
                    : 'Opponent replies: Line only',
              ),
              onPressed: () => trainerNotifier.setExplorerSource(.off),
            ),
            BottomSheetAction(
              makeLabel: (context) => Text(
                trainerState.explorerSource == .masters
                    ? 'Opponent replies: Masters DB ✓'
                    : 'Opponent replies: Masters DB',
              ),
              onPressed: () => trainerNotifier.setExplorerSource(.masters),
            ),
            if (authUser != null)
              BottomSheetAction(
                makeLabel: (context) => Text(
                  trainerState.explorerSource == .lichess
                      ? 'Opponent replies: Lichess DB ✓'
                      : 'Opponent replies: Lichess DB',
                ),
                onPressed: () => trainerNotifier.setExplorerSource(.lichess),
              ),
          ] else ...[
            if (isPracticeActive)
              BottomSheetAction(
                makeLabel: (context) => const Text('Exit practice'),
                onPressed: () => ref
                    .read(practiceControllerProvider(analysisState.evaluationContext).notifier)
                    .stop(),
              )
            else if (!analysisState.currentPosition.isGameOver)
              BottomSheetAction(
                makeLabel: (context) => const Text('Practice with computer'),
                onPressed: () {
                  final ctrlProvider = analysisControllerProvider(options);
                  final notifier = ref.read(ctrlProvider.notifier);
                  ref
                      .read(practiceControllerProvider(analysisState.evaluationContext).notifier)
                      .start(
                        PracticeSessionCallbacks(
                          playMove: notifier.onUserMove,
                          undoLastMove: notifier.userPrevious,
                          getCurrentPosition: () => ref.read(ctrlProvider).value?.currentPosition,
                          getCurrentPath: () => ref.read(ctrlProvider).requireValue.currentPath,
                          getCurrentNodeEval: () => ref.read(ctrlProvider).value?.currentNode.eval,
                          onExit: notifier.requestEval,
                        ),
                      );
                },
              ),
            if (matchedOpeningLine case final matched?)
              BottomSheetAction(
                makeLabel: (context) => Text('Train this opening (${matched.eco})'),
                onPressed: () => trainerNotifier.start(
                  OpeningTrainerArgs(line: matched, side: analysisState.pov),
                  _makeOpeningTrainerCallbacks(ref, options),
                  startFromCurrentPath: true,
                ),
              ),
          ],
          if (analysisState.variant == Variant.standard)
            BottomSheetAction(
              makeLabel: (context) => const Text('Opening Puzzles'),
              onPressed: () => openOpeningPuzzles(context, ref, openingInfo.openingName),
            ),
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.boardEditor),
            onPressed: () => openBoardEditor(
              context,
              analysisState.variant,
              analysisState.currentPosition.fen,
              analysisState.pov,
            ),
          ),
          BottomSheetAction(
            makeLabel: (context) => const Text('Open in Analyse Board'),
            onPressed: () {
              if (trainerState.isActive) {
                trainerNotifier.stop();
                return;
              }
              final exported = _exportStudyData(ref, options, analysisState, trainerState);
              Navigator.of(context).push(
                AnalysisScreen.buildRoute(
                  AnalysisOptions.pgn(
                    id: StringId('analysis-${DateTime.now().microsecondsSinceEpoch}'),
                    orientation: analysisState.pov,
                    initialMoveCursor: null,
                    pgn: exported.pgn,
                    variant: analysisState.variant,
                    isComputerAnalysisAllowed: true,
                  ),
                ),
              );
            },
          ),
          BottomSheetAction(
            makeLabel: (context) => Text(context.l10n.continueFromHere),
            onPressed: () => showContinueFromHereMenu(
              context,
              analysisState.variant,
              analysisState.currentPosition.fen,
            ),
          ),
          if (authUser != null) ...[
            BottomSheetAction(
              makeLabel: (context) => const Text('Create Study'),
              onPressed: () {
                final exported = _exportStudyData(ref, options, analysisState, trainerState);
                showCreateStudyFromPgnSheet(
                  context,
                  user: authUser.user,
                  pgn: exported.pgn,
                  orientation: analysisState.pov,
                  initialStudyName: exported.suggestedName,
                  initialChapterName: exported.suggestedName,
                );
              },
            ),
            BottomSheetAction(
              makeLabel: (context) => Text(context.l10n.mobileAddToStudy),
              onPressed: () {
                final exported = _exportStudyData(ref, options, analysisState, trainerState);
                Navigator.of(context).push(
                  AddPgnToStudyScreen.buildRoute(
                    pgn: exported.pgn,
                    orientation: analysisState.pov,
                    initialStudyName: exported.suggestedName,
                    initialChapterName: exported.suggestedName,
                  ),
                );
              },
            ),
          ],
        ],
      ],
    );
  }
}
