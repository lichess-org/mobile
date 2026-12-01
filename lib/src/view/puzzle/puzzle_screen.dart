import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_angle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_controller.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_difficulty.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_preferences.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_providers.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_queue_filler.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_solve_limit.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/puzzle_service.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/utils/immersive_mode.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/utils/share.dart';
import 'package:lichess_mobile/src/view/account/rating_pref_aware.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_board.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_error_board_widget.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_feedback_widget.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_session_widget.dart';
import 'package:lichess_mobile/src/view/settings/board_settings_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_action_sheet.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/adaptive_choice_picker.dart';
import 'package:lichess_mobile/src/widgets/android_gesture_exclusion.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/pgn.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

class const PuzzleScreen({
  required final PuzzleAngle angle,
  final Puzzle? puzzle,
  final PuzzleId? puzzleId,

  /// If true, the result won't be recorded on the server for the provider [puzzleId].
  final bool openCasual = false,

  /// If set, load puzzles to replay from the given number of days.
  final int? replayDays,
  super.key,
}) extends ConsumerStatefulWidget {
  /// Creates a new puzzle screen.
  ///
  /// If [puzzle] or [puzzleId] are provided, the screen will load the puzzle with that id. Otherwise, it will load the next puzzle from the queue.
  this;

  static Route<dynamic> buildRoute({
    required PuzzleAngle angle,
    PuzzleId? puzzleId,
    Puzzle? puzzle,
    bool openCasual = false,
    int? replayDays,
  }) {
    return buildScreenRoute(
      screen: PuzzleScreen(
        angle: angle,
        puzzleId: puzzleId,
        puzzle: puzzle,
        openCasual: openCasual,
        replayDays: replayDays,
      ),
    );
  }

  @override
  ConsumerState<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState() extends ConsumerState<PuzzleScreen> with RouteAware {
  RouteObserver<PageRoute<void>>? _pageRouteObserver;

  final _boardKey = GlobalKey(debugLabel: 'boardOnPuzzleScreen');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null && route is PageRoute) {
      _pageRouteObserver = pageRouteObserverOf(context)..subscribe(this, route);
    }
  }

  @override
  void dispose() {
    _pageRouteObserver?.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPop() {
    super.didPop();
    if (mounted) {
      ref.invalidate(nextPuzzleProvider(widget.angle));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.replayDays != null) {
      return _LoadReplayPuzzle(boardKey: _boardKey, days: widget.replayDays!);
    }
    return widget.puzzle != null
        ? _LoadPuzzleFromPuzzle(boardKey: _boardKey, angle: widget.angle, puzzle: widget.puzzle!)
        : widget.puzzleId != null
        ? _LoadPuzzleFromId(
            boardKey: _boardKey,
            angle: widget.angle,
            id: widget.puzzleId!,
            openCasual: widget.openCasual,
          )
        : _LoadNextPuzzle(boardKey: _boardKey, angle: widget.angle);
  }
}

class const _Title({required final PuzzleAngle angle, final PuzzleContext? initialPuzzleContext})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isDailyPuzzle = false;
    if (initialPuzzleContext != null) {
      isDailyPuzzle =
          ref.watch(puzzleControllerProvider(initialPuzzleContext!)).puzzle.isDailyPuzzle == true;
    }

    if (isDailyPuzzle) {
      return Text(context.l10n.puzzleDailyPuzzle);
    }

    return switch (angle) {
      PuzzleTheme(themeKey: final key) =>
        key == PuzzleThemeKey.mix
            ? Text(context.l10n.puzzleDesc)
            : Text(key.l10n(context.l10n).name),
      PuzzleOpening(:final key) =>
        ref
            .watch(puzzleOpeningNameProvider(key))
            .when(
              data: (data) => Text(data),
              loading: () => const SizedBox.shrink(),
              error: (_, _) => Text(key.replaceAll('_', ' ')),
            ),
    };
  }
}

class const _LoadNextPuzzle({required final GlobalKey boardKey, required final PuzzleAngle angle})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nextPuzzle = ref.watch(nextPuzzleProvider(angle));

    switch (nextPuzzle) {
      case AsyncData(:final value):
        if (value == null) {
          return _PuzzleScaffold(
            angle: angle,
            initialPuzzleContext: null,
            body: const PuzzleErrorBoardWidget(
              errorMessage: 'No more puzzles. Go online to get more.',
            ),
          );
        } else {
          return _PuzzleScaffold(
            angle: angle,
            initialPuzzleContext: value,
            body: _Body(boardKey: boardKey, initialPuzzleContext: value),
          );
        }
      case AsyncError(:final error, :final stackTrace):
        debugPrint('SEVERE: [PuzzleScreen] could not load next puzzle; $error\n$stackTrace');
        return _PuzzleScaffold(
          angle: angle,
          initialPuzzleContext: null,
          body: PuzzleErrorBoardWidget(errorMessage: error.toString()),
        );
      case _:
        return _PuzzleScaffold(
          angle: angle,
          initialPuzzleContext: null,
          body: const Center(child: CircularProgressIndicator.adaptive()),
        );
    }
  }
}

class const _LoadReplayPuzzle({required final GlobalKey boardKey, required final int days})
    extends ConsumerWidget {
  static const _angle = PuzzleTheme(PuzzleThemeKey.mix);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final replayPuzzle = ref.watch(puzzleReplayProvider((days: days, theme: _angle.key)));

    switch (replayPuzzle) {
      case AsyncData(:final value):
        if (value == null) {
          return const _PuzzleScaffold(
            angle: _angle,
            initialPuzzleContext: null,
            body: PuzzleErrorBoardWidget(errorMessage: 'No more puzzles to replay.'),
          );
        } else {
          return _PuzzleScaffold(
            angle: _angle,
            initialPuzzleContext: value,
            body: _Body(boardKey: boardKey, initialPuzzleContext: value),
          );
        }
      case AsyncError(:final error, :final stackTrace):
        debugPrint('SEVERE: [PuzzleScreen] could not load replay puzzles; $error\n$stackTrace');
        final errorMsg = error.toString().contains('404')
            ? 'No puzzles to replay.'
            : error.toString();
        return _PuzzleScaffold(
          angle: _angle,
          initialPuzzleContext: null,
          body: PuzzleErrorBoardWidget(errorMessage: errorMsg),
        );
      case _:
        return const _PuzzleScaffold(
          angle: _angle,
          initialPuzzleContext: null,
          body: Center(child: CircularProgressIndicator.adaptive()),
        );
    }
  }
}

class const _LoadPuzzleFromPuzzle({
  required final GlobalKey boardKey,
  required final PuzzleAngle angle,
  required final Puzzle puzzle,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(authControllerProvider);
    final initialPuzzleContext = PuzzleContext(
      angle: const PuzzleTheme(PuzzleThemeKey.mix),
      puzzle: puzzle,
      userId: authUser?.user.id,
    );
    return _PuzzleScaffold(
      angle: angle,
      initialPuzzleContext: initialPuzzleContext,
      body: _Body(boardKey: boardKey, initialPuzzleContext: initialPuzzleContext),
    );
  }
}

class const _LoadPuzzleFromId({
  required final GlobalKey boardKey,
  required final PuzzleAngle angle,
  required final PuzzleId id,
  final bool openCasual = false,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final puzzle = ref.watch(puzzleProvider(id));
    final authUser = ref.watch(authControllerProvider);
    switch (puzzle) {
      case AsyncData(value: final data):
        final initialPuzzleContext = PuzzleContext(
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          puzzle: data,
          userId: authUser?.user.id,
          casual: openCasual ? true : null,
        );
        return _PuzzleScaffold(
          angle: angle,
          initialPuzzleContext: initialPuzzleContext,
          body: _Body(boardKey: boardKey, initialPuzzleContext: initialPuzzleContext),
        );
      case AsyncError(:final error, :final stackTrace):
        debugPrint('SEVERE: [PuzzleScreen] could not load next puzzle; $error\n$stackTrace');
        return _PuzzleScaffold(
          angle: angle,
          initialPuzzleContext: null,
          body: PuzzleErrorBoardWidget(errorMessage: error.toString()),
        );
      case _:
        return _PuzzleScaffold(
          angle: angle,
          initialPuzzleContext: null,
          body: const PuzzleErrorBoardWidget(),
        );
    }
  }
}

class const _PuzzleScaffold({
  required final PuzzleAngle angle,
  required final PuzzleContext? initialPuzzleContext,
  required final Widget body,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return WakelockWidget(
      child: PlatformScaffold(
        extendBodyBehindAppBar: false,
        appBar: PlatformAppBar(
          actions: [
            if (initialPuzzleContext case final initialPuzzleContext?)
              SemanticIconButton(
                onPressed: () => showAdaptiveNavigationSheet<void>(
                  context: context,
                  builder: (_) => _PuzzleSettingsScreen(initialPuzzleContext),
                ),
                semanticsLabel: context.l10n.settingsSettings,
                icon: const Icon(Icons.settings),
              ),
          ],
          title: _Title(angle: angle, initialPuzzleContext: initialPuzzleContext),
        ),
        body: body,
      ),
    );
  }
}

class const _Body({
  required final GlobalKey boardKey,
  required final PuzzleContext initialPuzzleContext,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState() extends ConsumerState<_Body> {
  bool _isBoardTurned = false;

  @override
  Widget build(BuildContext context) {
    final boardPreferences = ref.watch(boardPreferencesProvider);
    final ctrlProvider = puzzleControllerProvider(widget.initialPuzzleContext);
    final puzzleState = ref.watch(ctrlProvider);

    // Warn the user when the server starts rate-limiting solve submissions.
    ref.listen(puzzleSolveLimiterProvider, (previous, next) {
      if (next != null && next != previous) {
        showSnackBar(
          context,
          'You solved ${next.solvedCount} puzzles very quickly. Please wait a while before '
          'solving more so your results can be saved.',
          type: SnackBarType.error,
        );
      }
    });

    final shapes = puzzleState.hintSquare != null
        ? <Shape>{Circle(color: ShapeColor.green.color, orig: puzzleState.hintSquare!)}
        : const <Shape>{};

    final content = SafeArea(
      // view padding can change on Android when immersive mode is enabled, so to prevent any
      // board vertical shift, we set `maintainBottomViewPadding` to true.
      maintainBottomViewPadding: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final orientation = constraints.maxWidth > constraints.maxHeight
              ? Orientation.landscape
              : Orientation.portrait;
          final isTablet = isTabletOrLarger(context);

          final defaultSettings = boardPreferences
              .toBoardSettings(Variant.standard, appBrightness: Theme.of(context).brightness)
              .copyWith(
                borderRadius: isTablet ? Styles.boardBorderRadius : BorderRadius.zero,
                boxShadow: isTablet ? boardShadows : const <BoxShadow>[],
                enablePremoves: boardPreferences.premoves,
                drawShape: DrawShapeOptions(
                  enable: boardPreferences.enableShapeDrawings,
                  newShapeColor: boardPreferences.shapeColor.color,
                ),
              );

          if (orientation == Orientation.landscape) {
            final defaultBoardSize =
                constraints.biggest.shortestSide - (kTabletBoardTableSidePadding * 2);
            final sideWidth = constraints.biggest.longestSide - defaultBoardSize;
            final boardSize = sideWidth >= 250
                ? defaultBoardSize
                : constraints.biggest.longestSide / kGoldenRatio -
                      (kTabletBoardTableSidePadding * 2);
            return Padding(
              padding: const EdgeInsets.all(kTabletBoardTableSidePadding),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  PuzzleBoard(
                    key: widget.boardKey,
                    initialPuzzleContext: widget.initialPuzzleContext,
                    size: boardSize,
                    orientation: _isBoardTurned ? puzzleState.pov.opposite : puzzleState.pov,
                    shapes: shapes,
                    settings: defaultSettings,
                  ),
                  const SizedBox(width: 16.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Center(
                          child: PuzzleFeedbackWidget(
                            puzzle: puzzleState.puzzle,
                            state: puzzleState,
                            onStreak: false,
                          ),
                        ),
                        // [MODE AVEUGLE] AJOUT (paysage) : la phrase avec les coups cachés
                        // + le message "Correct move..." affichés à droite de l'échiquier.
                        // movesText et feedbackText viennent des getters de PuzzleState
                        // (puzzle_controller.dart). Si le mode aveugle est désactivé,
                        // movesText vaut null et le widget n'affiche rien.
                        _BlindMovesText(
                          movesText: puzzleState.hiddenMovesText,
                          feedbackText: puzzleState.blindFeedbackText,
                        ),
                        _PuzzleStatus(initialPuzzleContext: widget.initialPuzzleContext),
                        // [MODE AVEUGLE] MODIFICATION (paysage) : on masque l'arbre des coups
                        // tant que le plateau est figé, car il révélerait des coups. Ce "if"
                        // est la seule ligne ajoutée ; l'Expanded en dessous est inchangé.
                        if (!puzzleState.isBlindFrozen)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 16.0),
                              child: Card(
                                clipBehavior: Clip.hardEdge,
                                margin: EdgeInsets.zero,
                                child: SingleChildScrollView(
                                  padding: EdgeInsets.zero,
                                  child: Column(
                                    children: [
                                      DebouncedPgnTreeView(
                                        root: puzzleState.root,
                                        currentPath: puzzleState.currentPath,
                                        pgnRootComments: null,
                                        shouldShowComputerAnalysis: false,
                                        shouldShowComments: false,
                                        shouldShowAnnotations: false,
                                        displayMode: PgnTreeDisplayMode.twoColumn,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                        Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: _BottomBar(
                            initialPuzzleContext: widget.initialPuzzleContext,
                            puzzleId: puzzleState.puzzle.puzzle.id,
                            onFlipBoard: () => setState(() => _isBoardTurned = !_isBoardTurned),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          } else {
            final defaultBoardSize = constraints.biggest.shortestSide;
            final double boardSize = isTablet
                ? defaultBoardSize - kTabletBoardTableSidePadding * 2
                : defaultBoardSize;

            return Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? kTabletBoardTableSidePadding : 12.0,
                    ),
                    child: Center(
                      child: PuzzleFeedbackWidget(
                        puzzle: puzzleState.puzzle,
                        state: puzzleState,
                        onStreak: false,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: isTablet
                      ? const EdgeInsets.symmetric(horizontal: kTabletBoardTableSidePadding)
                      : EdgeInsets.zero,
                  child: PuzzleBoard(
                    key: widget.boardKey,
                    initialPuzzleContext: widget.initialPuzzleContext,
                    size: boardSize,
                    orientation: _isBoardTurned ? puzzleState.pov.opposite : puzzleState.pov,
                    shapes: shapes,
                    settings: defaultSettings,
                  ),
                ),
                // [MODE AVEUGLE] AJOUT (portrait) : la phrase avec les coups cachés
                // + le message "Correct move..." juste SOUS l'échiquier.
                // Même widget et mêmes paramètres qu'en paysage.
                _BlindMovesText(
                  movesText: puzzleState.hiddenMovesText,
                  feedbackText: puzzleState.blindFeedbackText,
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? kTabletBoardTableSidePadding : 12.0,
                    ),
                    child: _PuzzleStatus(initialPuzzleContext: widget.initialPuzzleContext),
                  ),
                ),
                _BottomBar(
                  initialPuzzleContext: widget.initialPuzzleContext,
                  puzzleId: puzzleState.puzzle.puzzle.id,
                  onFlipBoard: () => setState(() => _isBoardTurned = !_isBoardTurned),
                ),
              ],
            );
          }
        },
      ),
    );

    return Theme.of(context).platform == TargetPlatform.android
        ? AndroidImmersiveModeWidget(
            enabled:
                puzzleState.mode != PuzzleMode.view &&
                (boardPreferences.immersiveModeWhilePlaying ?? false),
            child: content,
          )
        : content;
  }
}

class const _PuzzleStatus({required final PuzzleContext initialPuzzleContext})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrlProvider = puzzleControllerProvider(initialPuzzleContext);
    final puzzleState = ref.watch(ctrlProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (puzzleState.glicko != null)
          RatingPrefAware(
            child: Padding(
              padding: const EdgeInsets.only(top: 10.0),
              child: Row(
                children: [
                  Text(context.l10n.rating),
                  const SizedBox(width: 5.0),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      begin: puzzleState.glicko!.rating,
                      end: puzzleState.nextContext?.glicko?.rating ?? puzzleState.glicko!.rating,
                    ),
                    duration: const Duration(milliseconds: 500),
                    builder: (context, double rating, _) {
                      return Text(
                        rating.truncate().toString(),
                        style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        PuzzleSessionWidget(initialPuzzleContext: initialPuzzleContext),
      ],
    );
  }
}

class const _BottomBar({
  required final PuzzleContext initialPuzzleContext,
  required final PuzzleId puzzleId,
  required final VoidCallback onFlipBoard,
}) extends ConsumerStatefulWidget {
  static const _repeatTriggerDelays = [
    Duration(milliseconds: 500),
    Duration(milliseconds: 250),
    Duration(milliseconds: 100),
  ];

  @override
  ConsumerState<_BottomBar> createState() => _BottomBarState();
}

class _BottomBarState() extends ConsumerState<_BottomBar> {
  static const viewSolutionDelay = Duration(seconds: 4);

  Timer? _viewSolutionTimer;
  Completer<void> _viewSolutionCompleter = Completer<void>();

  @override
  void initState() {
    super.initState();

    _viewSolutionTimer = Timer(viewSolutionDelay, () {
      _viewSolutionCompleter.complete();
    });
  }

  @override
  void didUpdateWidget(covariant _BottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.puzzleId != widget.puzzleId) {
      _viewSolutionCompleter = Completer<void>();
      _viewSolutionTimer?.cancel();
      _viewSolutionTimer = Timer(viewSolutionDelay, () {
        _viewSolutionCompleter.complete();
      });
    }
  }

  @override
  void dispose() {
    super.dispose();

    _viewSolutionTimer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final ctrlProvider = puzzleControllerProvider(widget.initialPuzzleContext);
    final puzzleState = ref.watch(ctrlProvider);

    return BottomBar(
      cupertinoGlass: true,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        if (puzzleState.mode != PuzzleMode.view) ...[
          FutureBuilder(
            future: _viewSolutionCompleter.future,
            builder: (context, snapshot) {
              return BottomBarButton(
                icon: Icons.lightbulb_outline,
                label: context.l10n.getAHint,
                highlighted: puzzleState.hintSquare != null,
                onTap: snapshot.connectionState == ConnectionState.done && !puzzleState.canGoNext
                    ? () => ref.read(ctrlProvider.notifier).toggleHint()
                    : null,
              );
            },
          ),
          FutureBuilder(
            future: _viewSolutionCompleter.future,
            builder: (context, snapshot) {
              return BottomBarButton(
                icon: Icons.flag_outlined,
                label: context.l10n.viewTheSolution,
                onTap: snapshot.connectionState == ConnectionState.done && !puzzleState.canGoNext
                    ? () => ref.read(ctrlProvider.notifier).viewSolution()
                    : null,
              );
            },
          ),
        ],
        if (puzzleState.mode == PuzzleMode.view)
          BottomBarButton(
            label: context.l10n.menu,
            onTap: () {
              _showPuzzleMenu(context, ref);
            },
            icon: Icons.menu,
          ),
        if (puzzleState.mode == PuzzleMode.view)
          BottomBarGroup(
            children: [
              BottomBarButton(
                onTap: () {
                  Navigator.of(context).push(
                    AnalysisScreen.buildRoute(
                      puzzleState.makeAnalysisOptions(
                        ref
                            .read(puzzleControllerProvider(widget.initialPuzzleContext).notifier)
                            .makePgn,
                      ),
                    ),
                  );
                },

                label: context.l10n.analysis,
                icon: Icons.biotech,
              ),
              BottomBarButton(
                onTap: puzzleState.nextContext != null
                    ? () => ref.read(ctrlProvider.notifier).onLoadPuzzle(puzzleState.nextContext!)
                    : null,
                highlighted: true,
                label: context.l10n.puzzleContinueTraining,
                icon: CupertinoIcons.play_arrow_solid,
              ),
            ],
          ),
        BottomBarGroup(
          children: [
            RepeatButton(
              triggerDelays: _BottomBar._repeatTriggerDelays,
              onLongPress: puzzleState.canGoBack ? () => _moveBackward(ref) : null,
              child: BottomBarButton(
                onTap: puzzleState.canGoBack ? () => _moveBackward(ref) : null,
                label: 'Previous',
                icon: CupertinoIcons.chevron_back,
                showTooltip: false,
              ),
            ),
            RepeatButton(
              triggerDelays: _BottomBar._repeatTriggerDelays,
              onLongPress: puzzleState.canGoNext ? () => _moveForward(ref) : null,
              child: BottomBarButton(
                onTap: puzzleState.canGoNext ? () => _moveForward(ref) : null,
                label: context.l10n.next,
                icon: CupertinoIcons.chevron_forward,
                showTooltip: false,
                blink: puzzleState.shouldBlinkNextArrow,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _showPuzzleMenu(BuildContext context, WidgetRef ref) {
    final puzzleState = ref.watch(puzzleControllerProvider(widget.initialPuzzleContext));
    return showAdaptiveActionSheet(
      context: context,
      actions: [
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.flipBoard),
          onPressed: widget.onFlipBoard,
        ),
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.mobileSharePuzzle),
          onPressed: () {
            launchShareDialog(
              context,
              ShareParams(text: lichessUri('/training/${puzzleState.puzzle.puzzle.id}').toString()),
            );
          },
        ),
        BottomSheetAction(
          makeLabel: (context) => Text(context.l10n.mobileViewGame),
          onPressed: () async {
            try {
              final game = await ref
                  .read(gameRepositoryProvider)
                  .getGame(puzzleState.puzzle.game.id);
              if (context.mounted) {
                Navigator.of(context).push(
                  AnalysisScreen.buildRoute(
                    AnalysisOptions.archivedGame(
                      orientation: puzzleState.pov,
                      gameId: game.id,
                      initialMoveCursor: puzzleState.puzzle.puzzle.initialPly + 1,
                    ),
                  ),
                );
              }
            } catch (_) {
              if (context.mounted) {
                showSnackBar(context, 'Could not load the game', type: SnackBarType.error);
              }
            }
          },
        ),
      ],
    );
  }

  void _moveForward(WidgetRef ref) {
    ref.read(puzzleControllerProvider(widget.initialPuzzleContext).notifier).userNext();
  }

  void _moveBackward(WidgetRef ref) {
    ref.read(puzzleControllerProvider(widget.initialPuzzleContext).notifier).userPrevious();
  }
}

/// The first page of the puzzle settings sheet.
class const _PuzzleSettingsScreen(final PuzzleContext initialPuzzleContext) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(authControllerProvider);
    final autoNext = ref.watch(puzzlePreferencesProvider.select((value) => value.autoNext));
    final nbOfflinePuzzles = ref.watch(
      puzzlePreferencesProvider.select((value) => value.nbOfflinePuzzles),
    );
    final rated = ref.watch(puzzlePreferencesProvider.select((value) => value.rated));
    final blindMode = ref.watch(puzzlePreferencesProvider.select((value) => value.blindMode));
    final nbBlindMoves = ref.watch(puzzlePreferencesProvider.select((value) => value.nbBlindMoves));
    final ctrlProvider = puzzleControllerProvider(initialPuzzleContext);
    final puzzleState = ref.watch(ctrlProvider);
    final difficulty = ref.watch(puzzlePreferencesProvider.select((state) => state.difficulty));
    final isSoundEnabled = ref.watch(generalPreferencesProvider).isSoundEnabled;
    final isOnline = ref.watch(isDeviceOnlineProvider);
    final isFillingQueue = ref.watch(puzzleQueueFillerProvider);

    return PlatformScaffold(
      appBar: PlatformAppBar(title: Text(context.l10n.settingsSettings)),
      body: ListView(
        children: [
          ListSection(
            materialFilledCard: true,
            children: [
              SwitchSettingTile(
                title: Text(context.l10n.sound),
                value: isSoundEnabled,
                onChanged: (value) {
                  ref.read(generalPreferencesProvider.notifier).toggleSoundEnabled();
                },
              ),
              if (initialPuzzleContext.userId != null &&
                  initialPuzzleContext.replayRemaining == null &&
                  puzzleState.mode != PuzzleMode.view &&
                  isOnline)
                StatefulBuilder(
                  builder: (context, setState) {
                    PuzzleDifficulty selectedDifficulty = difficulty;
                    return SettingsListTile(
                      settingsLabel: Text(context.l10n.puzzleDifficultyLevel),
                      settingsValue: puzzleDifficultyL10n(context, difficulty),
                      onTap: puzzleState.isChangingDifficulty
                          ? null
                          : () {
                              showChoicePicker(
                                context,
                                choices: PuzzleDifficulty.values,
                                selectedItem: difficulty,
                                labelBuilder: (t) => Text(puzzleDifficultyL10n(context, t)),
                                onSelectedItemChanged: (PuzzleDifficulty? d) {
                                  if (d != null) {
                                    setState(() {
                                      selectedDifficulty = d;
                                    });
                                  }
                                },
                              ).then((_) async {
                                if (selectedDifficulty == difficulty) {
                                  return;
                                }
                                final nextContext = await ref
                                    .read(ctrlProvider.notifier)
                                    .changeDifficulty(selectedDifficulty);
                                if (context.mounted && nextContext != null) {
                                  ref.read(ctrlProvider.notifier).onLoadPuzzle(nextContext);
                                }
                              });
                            },
                    );
                  },
                ),
              SwitchSettingTile(
                title: Text(context.l10n.puzzleJumpToNextPuzzleImmediately),
                value: autoNext,
                onChanged: (value) {
                  ref.read(puzzlePreferencesProvider.notifier).setAutoNext(value);
                },
              ),
              // Offline queue length is a logged-in-only feature: anonymous
              // players face a much higher server rate limit for fetching
              // puzzles, so the setting is hidden for them. It is also limited to
              // the mix angle (see [isConfigurableOfflineQueueAngle]).
              if (initialPuzzleContext.userId != null &&
                  isConfigurableOfflineQueueAngle(initialPuzzleContext.angle))
                SettingsListTile(
                  trailing: isFillingQueue
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                        )
                      : null,
                  settingsLabel: Text(context.l10n.mobileNbOfflinePuzzles),
                  settingsValue: nbOfflinePuzzles.toString(),
                  enabled: !isFillingQueue,
                  onTap: isFillingQueue
                      ? null
                      : () {
                          int selectedNb = nbOfflinePuzzles;
                          showChoicePicker(
                            context,
                            choices: kOfflinePuzzlesChoices,
                            selectedItem: nbOfflinePuzzles,
                            labelBuilder: (t) => Text(t.toString()),
                            onSelectedItemChanged: (int? nb) {
                              if (nb != null) {
                                selectedNb = nb;
                              }
                            },
                          ).then((_) async {
                            if (selectedNb == nbOfflinePuzzles) {
                              return;
                            }
                            // Await the save: the fill reads the count from the
                            // preferences state, so it must be up to date before
                            // the fill starts, or it would be a silent no-op.
                            await ref
                                .read(puzzlePreferencesProvider.notifier)
                                .setNbOfflinePuzzles(selectedNb);
                            if (!context.mounted) return;
                            unawaited(
                              ref
                                  .read(puzzleQueueFillerProvider.notifier)
                                  .fill(
                                    userId: initialPuzzleContext.userId,
                                    angle: initialPuzzleContext.angle,
                                  ),
                            );
                          });
                        },
                ),
              if (authUser != null && initialPuzzleContext.replayRemaining == null)
                SwitchSettingTile(
                  title: Text(context.l10n.rated),
                  // ignore: avoid_bool_literals_in_conditional_expressions
                  value: initialPuzzleContext.casual == true ? false : rated,
                  onChanged: initialPuzzleContext.casual == true
                      ? null
                      : (value) {
                          ref.read(puzzlePreferencesProvider.notifier).setRated(value);
                        },
                ),
              SwitchSettingTile(
                title: const Text('Blind mode'),
                value: blindMode,
                onChanged: (value) {
                  ref.read(puzzlePreferencesProvider.notifier).setBlindMode(value);
                },
              ),
              ListTile(
                title: const Text('Number of blind moves'),
                trailing: Text('$nbBlindMoves'),
                subtitle: Slider.adaptive(
                  value: nbBlindMoves.toDouble(),
                  // [MODE AVEUGLE] MODIFICATION : le minimum passe de 0 à 1 (setNumberBlindMoves
                  // force déjà la valeur entre 1 et 10), et divisions de 10 à 9
                  // (9 intervalles entre 1 et 10 = un cran par entier).
                  min: 1,
                  max: 10,
                  divisions: 9,
                  label: nbBlindMoves.toString(),
                  onChanged: (value) {
                    ref.read(puzzlePreferencesProvider.notifier).setNumberBlindMoves(value.round());
                  },
                ),
              ),
              ListTile(
                title: Text(context.l10n.mobileBoardSettings),
                trailing: const CupertinoListTileChevron(),
                onTap: () {
                  Navigator.of(context).push(BoardSettingsScreen.buildRoute());
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// [MODE AVEUGLE] AJOUT : tout ce widget est nouveau (rien d'équivalent dans ton fichier
// d'origine). Il affiche, sous l'échiquier en portrait ou à droite en paysage :
//   1. la phrase "In this position, the following moves were played: ..."
//   2. si besoin, le message "Correct move, there are still more moves. They replied with ..."
// Il est utilisé deux fois dans _BodyState.build (une fois en paysage, une fois en portrait).
class _BlindMovesText extends StatelessWidget {
  const _BlindMovesText({required this.movesText, required this.feedbackText});

  /// Coups cachés, par exemple "Qxh7, Kxh7" (null si le mode aveugle est désactivé).
  /// Vient de PuzzleState.hiddenMovesText.
  final String? movesText;

  /// Message après un coup correct (null la plupart du temps).
  /// Vient de PuzzleState.blindFeedbackText.
  final String? feedbackText;

  @override
  Widget build(BuildContext context) {
    // Variable locale : Dart ne permet de tester null sur un champ qu'ainsi.
    final movesText = this.movesText;

    // Mode aveugle désactivé : on renvoie un widget vide (taille zéro),
    // donc l'écran du puzzle reste exactement comme avant.
    if (movesText == null) return const SizedBox.shrink();

    return Padding(
      // Marges : 12 px sur les côtés, 8 px en haut et en bas.
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      child: Column(
        // La colonne prend juste la place nécessaire (pas toute la hauteur disponible).
        mainAxisSize: MainAxisSize.min,
        children: [
          // La phrase avec les coups cachés. $movesText insère la variable dans le texte.
          Text(
            'In this position, the following moves were played: $movesText',
            textAlign: TextAlign.center,
          ),
          // Le message de feedback, affiché seulement s'il existe.
          // "...[" dans un "if" ajoute plusieurs widgets d'un coup à la liste.
          if (feedbackText != null) ...[
            const SizedBox(height: 8.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icône "info" à la place du caractère 🛈 (absent de certaines polices).
                const Icon(Icons.info_outline, size: 18.0),
                const SizedBox(width: 6.0),
                // Flexible : le texte passe à la ligne s'il est trop long pour l'écran.
                Flexible(child: Text(feedbackText!)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
