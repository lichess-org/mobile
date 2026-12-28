import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/analysis/practice_controller.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_analysis_controller.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_preferences.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_repository.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_round_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/game_share_service.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/duration.dart';
import 'package:lichess_mobile/src/utils/focus_detector.dart';
import 'package:lichess_mobile/src/utils/immersive_mode.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_actions.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_board.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_layout.dart';
import 'package:lichess_mobile/src/view/analysis/board_size_toggle_button.dart';
import 'package:lichess_mobile/src/view/analysis/practice_panel.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_game_screen_providers.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_game_settings_screen.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_game_summary.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_player_results_screen.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_player_widget.dart';
import 'package:lichess_mobile/src/view/engine/engine_button.dart';
import 'package:lichess_mobile/src/view/engine/engine_gauge.dart';
import 'package:lichess_mobile/src/view/engine/engine_lines.dart';
import 'package:lichess_mobile/src/view/explorer/explorer_view.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/clock.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/misc.dart';
import 'package:lichess_mobile/src/widgets/pgn.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/platform_context_menu_button.dart';
import 'package:lichess_mobile/src/widgets/variations_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher_string.dart';

class const BroadcastGameScreen({
  final BroadcastTournamentId? tournamentId,
  required final BroadcastRoundId roundId,
  required final BroadcastGameId gameId,
  final String? tournamentSlug,
  final String? roundSlug,
  final String? title,

  /// The side to view the board from, if it should differ from the default (white).
  final Side? initialPov,
}) extends ConsumerStatefulWidget {
  static Route<dynamic> buildRoute({
    BroadcastTournamentId? tournamentId,
    required BroadcastRoundId roundId,
    required BroadcastGameId gameId,
    String? tournamentSlug,
    String? roundSlug,
    String? title,
    Side? initialPov,
  }) {
    return buildScreenRoute(
      screen: BroadcastGameScreen(
        tournamentId: tournamentId,
        roundId: roundId,
        gameId: gameId,
        tournamentSlug: tournamentSlug,
        roundSlug: roundSlug,
        title: title,
        initialPov: initialPov,
      ),
    );
  }

  @override
  ConsumerState<BroadcastGameScreen> createState() => _BroadcastGameScreenState();
}

class _BroadcastGameScreenState()
    extends ConsumerState<BroadcastGameScreen>
    with SingleTickerProviderStateMixin, TopRouteStateMixin {
  late final List<AnalysisTab> tabs;
  late final TabController _tabController;

  /// Whether the board is small, once switched with the bottom bar button; not persisted.
  bool? _smallBoard;

  @override
  void initState() {
    super.initState();

    tabs = [AnalysisTab.pgn, AnalysisTab.explorer, AnalysisTab.moves, AnalysisTab.summary];

    _tabController = TabController(vsync: this, initialIndex: 2, length: tabs.length);

    final initialPov = widget.initialPov;
    if (initialPov != null) {
      final ctrlProvider = broadcastAnalysisControllerProvider((
        roundId: widget.roundId,
        gameId: widget.gameId,
      ));
      // The controller loads asynchronously, so the point of view can only be set once its state
      // is available. `fireImmediately` covers the case where the controller is already loaded.
      // The write is deferred to a microtask because assigning the controller state from within
      // the notification of its own first `AsyncData` value gets overwritten by Riverpod.
      ref.listenManual<BroadcastAnalysisState?>(ctrlProvider.select((v) => v.value), (prev, next) {
        if (prev == null && next != null) {
          Future.microtask(() {
            if (!mounted) return;
            ref.read(ctrlProvider.notifier).setPov(initialPov);
          });
        }
      }, fireImmediately: true);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  void onTopRouteRegained() => _reopenSocketIfNeeded();

  /// Reopens the socket of the round if another screen took it, e.g. the game of another round
  /// opened from the results of a player.
  void _reopenSocketIfNeeded() {
    // Visibility changes are reported up to 500ms late, and a route being covered by a push may
    // still be reported visible: only the top route may take the socket.
    if (!isTopRoute) return;

    // This screen uses two controllers: the round one for the players, and the analysis one for the
    // moves. They share the socket, but each has its own `build`, which may be stuck waiting for a
    // connection that was closed: both have to be checked.
    //
    // The round controller may not exist yet: when the screen is given a title, it is first used
    // once the game is loaded. Reading it would create it, only to check a socket it never opened.
    final roundProvider = broadcastRoundControllerProvider(widget.roundId);
    if (ref.read(roundProvider.exists)) {
      ref.read(roundProvider.notifier).reopenSocketIfNeeded();
    }
    ref
        .read(
          broadcastAnalysisControllerProvider((roundId: widget.roundId, gameId: widget.gameId))
              .notifier,
        )
        .reopenSocketIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    final title = (widget.title != null)
        ? AppBarTitleText(widget.title!, maxLines: 2)
        : switch (ref.watch(broadcastGameScreenTitleProvider(widget.roundId))) {
            AsyncData(value: final title) => Text(
              title,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            _ => const SizedBox.shrink(),
          };
    final smallBoard = _smallBoard ?? isSmallBoardByDefault(context);

    return FocusDetector(
      onFocusGained: _reopenSocketIfNeeded,
      child: PlatformScaffold(
        extendBodyBehindAppBar: false,
        appBar: PlatformAppBar(
          compactButtons: true,
          title: title,
          actions: [
            ContextMenuIconButton(
              icon: const Icon(Icons.more_horiz),
              semanticsLabel: context.l10n.menu,
              actions: [
                ContextMenuAction(
                  icon: Theme.of(context).platform == TargetPlatform.iOS
                      ? Icons.ios_share_outlined
                      : Icons.share_outlined,
                  label: context.l10n.mobileShareGameURL,
                  onPressed: () {
                    launchShareDialog(
                      context,
                      ShareParams(
                        uri: lichessUri(
                          '/broadcast/${widget.tournamentSlug ?? '-'}/${widget.roundSlug ?? '-'}/${widget.roundId}/${widget.gameId}',
                        ),
                      ),
                    );
                  },
                ),
                ContextMenuAction(
                  icon: Icons.description_outlined,
                  label: context.l10n.mobileShareGamePGN,
                  onPressed: _sharePgn,
                ),
                ContextMenuAction(
                  icon: Icons.gif_outlined,
                  label: context.l10n.gameAsGIF,
                  onPressed: _shareGif,
                ),
              ],
            ),
          ],
        ),
        body: _Body(
          widget.tournamentId,
          widget.roundId,
          widget.gameId,
          widget.tournamentSlug,
          widget.roundSlug,
          tabController: _tabController,
          tabs: tabs,
          smallBoard: smallBoard,
          onToggleSmallBoard: () => setState(() => _smallBoard = !smallBoard),
        ),
      ),
    );
  }

  Future<void> _sharePgn() async {
    try {
      final pgnOnly = await ref
          .read(broadcastRepositoryProvider)
          .getGamePgn(widget.roundId, widget.gameId, withAnalysisSummary: false);
      if (mounted) {
        launchShareDialog(context, ShareParams(text: pgnOnly.pgn));
      }
    } catch (e) {
      if (mounted) {
        showSnackBar(context, 'Failed to get PGN', type: SnackBarType.error);
      }
    }
  }

  Future<void> _shareGif() async {
    try {
      final gif = await ref
          .read(gameShareServiceProvider)
          .chapterGif(widget.roundId, widget.gameId);
      if (mounted) {
        launchShareDialog(
          context,
          ShareParams(fileNameOverrides: ['${widget.gameId}.gif'], files: [gif]),
        );
      }
    } catch (e) {
      debugPrint(e.toString());
      if (mounted) {
        showSnackBar(context, 'Failed to get GIF', type: SnackBarType.error);
      }
    }
  }
}

class const _Body(
  final BroadcastTournamentId? tournamentId,
  final BroadcastRoundId roundId,
  final BroadcastGameId gameId,
  final String? tournamentSlug,
  final String? roundSlug, {
  required final TabController tabController,
  required final List<AnalysisTab> tabs,
  required final bool smallBoard,
  required final VoidCallback onToggleSmallBoard,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (ref.watch(broadcastAnalysisControllerProvider((roundId: roundId, gameId: gameId)))) {
      case AsyncValue(value: final state?, hasValue: true):
        final broadcastPrefs = ref.watch(broadcastPreferencesProvider);
        final enginePrefs = ref.watch(engineEvaluationPreferencesProvider);
        final showEvaluationGauge = broadcastPrefs.showEvaluationGauge;
        final numEvalLines = enginePrefs.numEvalLines;

        final engineGaugeParams = state.engineGaugeParams(enginePrefs);
        final isLocalEvaluationEnabled = state.isEngineAvailable(enginePrefs);
        final isPracticeActive = ref.watch(
          practiceControllerProvider(state.evaluationContext).select((p) => p.isActive),
        );
        final pov = state.pov;

        return WakelockWidget(
          child: AnalysisLayout(
            pov: pov,
            sideToMove: state.currentPosition.turn,
            tabController: tabController,
            tabs: tabs,
            boardBuilder: (context, boardSize, borderRadius) => BroadcastAnalysisBoard(
              roundId: roundId,
              gameId: gameId,
              boardSize: boardSize,
              boardRadius: borderRadius,
            ),
            smallBoard: smallBoard,
            boardHeader: _PlayerWidget(
              tournamentId: tournamentId,
              roundId: roundId,
              gameId: gameId,
              widgetPosition: _PlayerWidgetPosition.top,
            ),
            boardFooter: _PlayerWidget(
              tournamentId: tournamentId,
              roundId: roundId,
              gameId: gameId,
              widgetPosition: _PlayerWidgetPosition.bottom,
            ),
            engineGaugeBuilder:
                !isPracticeActive && state.hasAvailableEval(enginePrefs) && showEvaluationGauge
                ? (context) {
                    return EngineGauge(params: engineGaugeParams);
                  }
                : null,
            engineLines:
                !isPracticeActive &&
                    isLocalEvaluationEnabled &&
                    broadcastPrefs.showEngineLines &&
                    numEvalLines > 0
                ? EngineLines(
                    filters: (context: state.evaluationContext, path: state.currentPath),
                    analysisState: state,
                    onTapMove: ref
                        .read(
                          broadcastAnalysisControllerProvider((roundId: roundId, gameId: gameId))
                              .notifier,
                        )
                        .onUserMove,
                  )
                : null,
            overridePanel: isPracticeActive
                ? PracticePanel(
                    evaluationContext: state.evaluationContext,
                    onExit: () => ref
                        .read(practiceControllerProvider(state.evaluationContext).notifier)
                        .stop(),
                  )
                : null,
            bottomBar: _BroadcastGameBottomBar(
              roundId: roundId,
              gameId: gameId,
              tournamentSlug: tournamentSlug,
              roundSlug: roundSlug,
              smallBoard: smallBoard,
              onToggleSmallBoard: onToggleSmallBoard,
            ),
            bottomBarOverContent: true,
            children: [
              _PgnTagsView(roundId, gameId),
              _OpeningExplorerTab(roundId, gameId),
              _BroadcastGameTreeView(roundId, gameId),
              BroadcastGameSummary(roundId: roundId, gameId: gameId),
            ],
          ),
        );
      case AsyncValue(:final error?):
        return Center(child: Text('Cannot load broadcast game: $error'));
      case _:
        return const Center(child: CircularProgressIndicator.adaptive());
    }
  }
}

class const _BroadcastGameTreeView(final BroadcastRoundId roundId, final BroadcastGameId gameId)
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrlProvider = broadcastAnalysisControllerProvider((roundId: roundId, gameId: gameId));
    final state = ref.watch(ctrlProvider).requireValue;

    final broadcastPrefs = ref.watch(broadcastPreferencesProvider);
    final currentNode = state.root.branchesOn(state.currentPath).lastOrNull ?? state.root;
    return MovesWithVariationsBar(
      currentNode: currentNode,
      currentPath: state.currentPath,
      showAnnotations: broadcastPrefs.enableServerAnalysis && broadcastPrefs.showAnnotations,
      onJump: (path) => ref.read(ctrlProvider.notifier).userJump(path),
      movesBuilder: (context, bottomPadding) => SingleChildScrollView(
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: DebouncedPgnTreeView(
          root: state.root,
          currentPath: state.currentPath,
          livePath: state.broadcastLivePath,
          pgnRootComments: state.pgnRootComments,
          // Avoid overlap with the divider of the tab bar
          showTopDivider: false,
          shouldShowComputerAnalysis: broadcastPrefs.enableServerAnalysis,
          shouldShowComments: broadcastPrefs.enableServerAnalysis && broadcastPrefs.showPgnComments,
          shouldShowAnnotations:
              broadcastPrefs.enableServerAnalysis && broadcastPrefs.showAnnotations,
          notifier: ref.read(ctrlProvider.notifier),
          displayMode: broadcastPrefs.inlineNotation ? .inlineNotation : .twoColumn,
        ),
      ),
    );
  }
}

enum PgnTags(final String tagName, {required final bool isLink}) {
  white('White', isLink: false),
  whiteElo('WhiteElo', isLink: false),
  whiteTitle('WhiteTitle', isLink: false),
  whiteFideId('WhiteFideId', isLink: true),
  black('Black', isLink: false),
  blackElo('BlackElo', isLink: false),
  blackTitle('BlackTitle', isLink: false),
  blackFideId('BlackFideId', isLink: true),
  timeControl('TimeControl', isLink: false),
  result('Result', isLink: false),
  site('Site', isLink: false),
  event('Event', isLink: false),
  round('Round', isLink: false);

  String? buildUrl(String value) {
    if (value.isEmpty) return null;
    switch (this) {
      case .whiteFideId:
      case .blackFideId:
        return '$kFideRatingsUrl$value';
      default:
        return null;
    }
  }
}

class const _PgnTagsView(final BroadcastRoundId roundId, final BroadcastGameId gameId)
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrlProvider = broadcastAnalysisControllerProvider((roundId: roundId, gameId: gameId));
    final state = ref.watch(ctrlProvider).requireValue;
    final pgnHeaders = state.pgnHeaders;

    return SingleChildScrollView(
      // Scrolls under a bar floating over it.
      padding: EdgeInsets.fromLTRB(8.0, 0.0, 8.0, 8.0 + MediaQuery.paddingOf(context).bottom),
      child: Table(
        columnWidths: const {0: IntrinsicColumnWidth(), 1: FlexColumnWidth()},
        defaultVerticalAlignment: TableCellVerticalAlignment.top,
        children: [
          for (final (index, tag) in PgnTags.values.indexed)
            if (pgnHeaders.containsKey(tag.tagName))
              TableRow(
                decoration: BoxDecoration(
                  color: index.isEven ? Theme.of(context).colorScheme.surfaceContainerLow : null,
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Text(
                      '${tag.tagName}: ',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Builder(
                      builder: (_) {
                        final value = pgnHeaders[tag.tagName]!;
                        final url = tag.isLink ? tag.buildUrl(value) : null;
                        if (url != null) {
                          return Text.rich(
                            TextSpan(
                              text: value,
                              style: Styles.linkStyle(context),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => launchUrlString(url),
                            ),
                          );
                        }
                        return Text(value.isEmpty ? '-' : value);
                      },
                    ),
                  ),
                ],
              ),
        ],
      ),
    );
  }
}

class const _OpeningExplorerTab(final BroadcastRoundId roundId, final BroadcastGameId gameId)
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrlProvider = broadcastAnalysisControllerProvider((roundId: roundId, gameId: gameId));
    final state = ref.watch(ctrlProvider).requireValue;

    return ExplorerView(
      pov: state.pov,
      position: state.currentNode.position,
      opening: explorerOpening(
        context,
        variant: state.variant,
        isRootNode: state.currentNode.isRoot,
        nodeOpening: state.currentNode.opening,
        branchOpening: state.currentBranchOpening,
      ),
      onMoveSelected: ref.read(ctrlProvider.notifier).onUserMove,
      isComputerAnalysisAllowed: true,
    );
  }
}

class const BroadcastAnalysisBoard({
  required final BroadcastRoundId roundId,
  required final BroadcastGameId gameId,
  required super.boardSize,
  super.boardRadius,
}) extends AnalysisBoard {
  @override
  ConsumerState<BroadcastAnalysisBoard> createState() => _BroadcastAnalysisBoardState();
}

class _BroadcastAnalysisBoardState()
    extends AnalysisBoardState<BroadcastAnalysisBoard, BroadcastAnalysisState, BroadcastPrefs> {
  @override
  BroadcastAnalysisState? readCurrentState() => ref
      .read(broadcastAnalysisControllerProvider((roundId: widget.roundId, gameId: widget.gameId)))
      .value;

  @override
  void listenToStateChanges(
    void Function(BroadcastAnalysisState? prev, BroadcastAnalysisState? next) listener,
  ) => ref.listenManual<BroadcastAnalysisState?>(
    broadcastAnalysisControllerProvider((roundId: widget.roundId, gameId: widget.gameId))
        .select((v) => v.value),
    listener,
  );

  @override
  BroadcastAnalysisState get analysisState => ref
      .watch(broadcastAnalysisControllerProvider((roundId: widget.roundId, gameId: widget.gameId)))
      .requireValue;

  @override
  BroadcastPrefs get analysisPrefs => ref.watch(broadcastPreferencesProvider);

  @override
  bool get showAnnotations =>
      analysisState.isServerAnalysisEnabled && analysisPrefs.showAnnotations;

  @override
  bool get supportsPractice => true;

  @override
  void onUserMove(Move move) => ref
      .read(
        broadcastAnalysisControllerProvider((roundId: widget.roundId, gameId: widget.gameId))
            .notifier,
      )
      .onUserMove(move);

  @override
  EngineEvaluationFilters get engineEvaluationFilters =>
      (context: analysisState.evaluationContext, path: analysisState.currentPath);

  @override
  String computeFen(BroadcastAnalysisState state) => state.currentPosition.fen;
}

enum _PlayerWidgetPosition() {
  bottom,
  top,
}

class const _PlayerWidget({
  final BroadcastTournamentId? tournamentId,
  required final BroadcastRoundId roundId,
  required final BroadcastGameId gameId,
  required final _PlayerWidgetPosition widgetPosition,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (ref.watch(broadcastRoundGameProvider((roundId: roundId, gameId: gameId)))) {
      case AsyncValue(value: final game?, hasValue: true):
        final broadcastAnalysisState = ref
            .watch(broadcastAnalysisControllerProvider((roundId: roundId, gameId: gameId)))
            .requireValue;

        final isCursorOnLiveMove =
            broadcastAnalysisState.currentPath == broadcastAnalysisState.broadcastLivePath;
        final sideToMove = broadcastAnalysisState.currentPosition.turn;
        final side = switch (widgetPosition) {
          _PlayerWidgetPosition.bottom => broadcastAnalysisState.pov,
          _PlayerWidgetPosition.top => broadcastAnalysisState.pov.opposite,
        };

        final playerWithClock = game.players[side]!;
        final player = playerWithClock.player;
        final liveClock = isCursorOnLiveMove ? playerWithClock.clock : null;
        final isClockActive = isCursorOnLiveMove && game.isOngoing && side == sideToMove;

        final pastClocks = broadcastAnalysisState.clocks;
        final pastClock = (sideToMove == side) ? pastClocks?.parentClock : pastClocks?.clock;
        final customScoring = switch (ref.watch(broadcastRoundCustomScoringProvider(roundId))) {
          AsyncValue(value: final customScoring?, hasValue: true) => customScoring,
          _ => null,
        };
        return GestureDetector(
          onTap: () {
            if (player.id != null) {
              Navigator.of(context).push(
                (tournamentId != null)
                    ? BroadcastPlayerResultsScreen.buildRoute(tournamentId!, player, player.id!)
                    : BroadcastPlayerResultsScreenLoading.buildRoute(
                        roundId,
                        player.id!,
                        player: player,
                      ),
              );
            }
          },
          child: Row(
            children: [
              if (game.isOver) ...[
                Text(
                  resultString(customScoring, side, game.status),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: .bold, color: game.status.colorFor(side, context)),
                ),
                const SizedBox(width: 16.0),
              ],
              Expanded(
                child: BroadcastPlayerWidget(
                  player: player,
                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              if (liveClock != null || pastClock != null)
                Container(
                  height: kAnalysisBoardHeaderOrFooterHeight - kAnalysisBoardInnerMargin * 2,
                  margin: const EdgeInsets.symmetric(vertical: kAnalysisBoardInnerMargin),
                  decoration: BoxDecoration(
                    color: isClockActive
                        ? ColorScheme.of(context).tertiaryContainer
                        : (side == sideToMove)
                        ? ColorScheme.of(context).secondaryContainer
                        : Colors.transparent,
                    borderRadius: Styles.boardBorderRadius,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6.0),
                    child: Center(
                      child: liveClock != null
                          ? CountdownClockBuilder(
                              timeLeft: liveClock,
                              active: isClockActive,
                              builder: (context, timeLeft) => _Clock(
                                timeLeft: timeLeft,
                                isSideToMove: side == sideToMove,
                                isClockActive: isClockActive,
                              ),
                              tickInterval: const Duration(seconds: 1),
                              clockUpdatedAt: game.updatedClockAt,
                            )
                          : _Clock(
                              timeLeft: pastClock!,
                              isSideToMove: side == sideToMove,
                              isClockActive: false,
                            ),
                    ),
                  ),
                ),
            ],
          ),
        );
      case AsyncValue(:final error?):
        return Text('Cannot load player data: $error');
      case _:
        return const SizedBox.shrink();
    }
  }
}

class const _Clock({
  required final Duration timeLeft,
  required final bool isSideToMove,
  required final bool isClockActive,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(
      timeLeft.toHoursMinutesSeconds(),
      style: TextStyle(
        color: isClockActive
            ? ColorScheme.of(context).onTertiaryContainer
            : isSideToMove
            ? ColorScheme.of(context).onSecondaryContainer
            : null,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

class const _BroadcastGameBottomBar({
  required final BroadcastRoundId roundId,
  required final BroadcastGameId gameId,
  required final bool smallBoard,
  required final VoidCallback onToggleSmallBoard,
  final String? tournamentSlug,
  final String? roundSlug,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrlProvider = broadcastAnalysisControllerProvider((roundId: roundId, gameId: gameId));
    final broadcastAnalysisState = ref.watch(ctrlProvider).requireValue;
    final isPracticeActive = ref.watch(
      practiceControllerProvider(broadcastAnalysisState.evaluationContext)
          .select((p) => p.isActive),
    );

    return BottomBar(
      cupertinoGlass: true,
      children: [
        BottomBarGroup(
          children: [
            BottomBarButton(
              label: context.l10n.menu,
              onTap: () => _showMenu(context, ref),
              icon: Icons.menu,
            ),
            if (canToggleBoardSize(context))
              BoardSizeToggleButton(smallBoard: smallBoard, onTap: onToggleSmallBoard),
          ],
        ),
        if (isPracticeActive)
          BottomBarButton(
            label: 'Exit practice',
            showLabel: true,
            icon: Icons.close,
            onTap: () => ref
                .read(practiceControllerProvider(broadcastAnalysisState.evaluationContext).notifier)
                .stop(),
          )
        else
          Builder(
            builder: (context) {
              Future<void>? toggleFuture;
              return FutureBuilder(
                future: toggleFuture,
                builder: (context, snapshot) {
                  return EngineButton(
                    filters: (
                      context: broadcastAnalysisState.evaluationContext,
                      path: broadcastAnalysisState.currentPath,
                    ),
                    savedEval: broadcastAnalysisState.currentNode.eval,
                    onTap: snapshot.connectionState != ConnectionState.waiting
                        ? () async {
                            toggleFuture = ref.read(ctrlProvider.notifier).toggleEngine();
                            try {
                              await toggleFuture;
                            } finally {
                              toggleFuture = null;
                            }
                          }
                        : null,
                    goDeeper: () => ref.read(ctrlProvider.notifier).requestEval(goDeeper: true),
                  );
                },
              );
            },
          ),
        BottomBarGroup(
          navigation: true,
          children: [
            RepeatButton(
              onLongPress: !isPracticeActive && broadcastAnalysisState.canGoBack
                  ? () => _moveBackward(ref)
                  : null,
              child: BottomBarButton(
                key: const ValueKey('goto-previous'),
                onTap: broadcastAnalysisState.canGoBack
                    ? () => _moveBackward(ref, isPracticeActive: isPracticeActive)
                    : null,
                label: 'Previous',
                icon: CupertinoIcons.chevron_back,
                showTooltip: false,
              ),
            ),
            RepeatButton(
              onLongPress: !isPracticeActive && broadcastAnalysisState.canGoNext
                  ? () => _moveForward(ref)
                  : null,
              child: BottomBarButton(
                key: const ValueKey('goto-next'),
                icon: CupertinoIcons.chevron_forward,
                label: context.l10n.next,
                onTap: !isPracticeActive && broadcastAnalysisState.canGoNext
                    ? () => _moveForward(ref)
                    : null,
                showTooltip: false,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _showMenu(BuildContext context, WidgetRef ref) {
    final ctrlProvider = broadcastAnalysisControllerProvider((roundId: roundId, gameId: gameId));
    final state = ref.read(ctrlProvider).requireValue;
    final evalPrefs = ref.read(engineEvaluationPreferencesProvider);

    return showAdaptiveActionSheet(
      context: context,
      actions: [
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.settingsSettings),
          onPressed: () =>
              Navigator.of(context)
                  .push(BroadcastGameSettingsScreen.buildRoute(roundId: roundId, gameId: gameId)),
        ),
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.flipBoard),
          onPressed: () => ref.read(ctrlProvider.notifier).toggleBoard(),
        ),
        if (state.isEngineAvailable(evalPrefs) &&
            state.canShowThreat &&
            !ref.read(practiceControllerProvider(state.evaluationContext)).isActive)
          BottomSheetAction(
            makeLabel: (context) => Text(
              state.engineInThreatMode
                  ? context.l10n.mobileStopShowingThreat
                  : context.l10n.showThreat,
            ),
            onPressed: () => ref.read(ctrlProvider.notifier).toggleEngineThreatMode(),
          ),
        if (ref.read(practiceControllerProvider(state.evaluationContext)).isActive)
          BottomSheetAction(
            makeLabel: (context) => const Text('Exit practice'),
            onPressed: () =>
                ref.read(practiceControllerProvider(state.evaluationContext).notifier).stop(),
          )
        else if (!state.currentPosition.isGameOver)
          BottomSheetAction(
            makeLabel: (context) => const Text('Practice with computer'),
            onPressed: () {
              final notifier = ref.read(ctrlProvider.notifier);
              ref
                  .read(practiceControllerProvider(state.evaluationContext).notifier)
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
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.boardEditor),
          onPressed: () =>
              openBoardEditor(context, state.variant, state.currentPosition.fen, state.pov),
        ),
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.continueFromHere),
          onPressed: () =>
              showContinueFromHereMenu(context, state.variant, state.currentPosition.fen),
        ),
      ],
    );
  }

  void _moveForward(WidgetRef ref) => ref
      .read(broadcastAnalysisControllerProvider((roundId: roundId, gameId: gameId)).notifier)
      .userNext();
  void _moveBackward(WidgetRef ref, {bool isPracticeActive = false}) {
    final ctrlProvider = broadcastAnalysisControllerProvider((roundId: roundId, gameId: gameId));
    final notifier = ref.read(ctrlProvider.notifier);
    if (isPracticeActive) {
      final ctx = ref.read(ctrlProvider).requireValue.evaluationContext;
      ref.read(practiceControllerProvider(ctx).notifier).onNavigateBack(notifier.userPrevious);
    } else {
      notifier.userPrevious();
    }
  }
}
