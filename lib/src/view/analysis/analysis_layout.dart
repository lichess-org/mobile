import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/styles/lichess_icons.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/view/engine/engine_gauge.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/pockets.dart';
import 'package:material_ui/material_ui.dart';

/// The height of the board header or footer in the analysis layout.
const kAnalysisBoardHeaderOrFooterHeight = 26.0;

/// The margin around a clock in the board header or footer, and between the board and the eval gauge
/// in portrait orientation.
const kAnalysisBoardInnerMargin = 3.0;

/// Scale factor for the small board in portrait orientation.
const kSmallBoardScale = 0.7;

typedef BoardBuilder = Widget Function(
  BuildContext context,
  double boardSize,
  BorderRadius? boardRadius,
);

typedef EngineGaugeBuilder = Widget Function(BuildContext context);

enum AnalysisTab(final IconData icon) {
  pgn(Icons.sell_outlined),
  explorer(Icons.explore),
  moves(LichessIcons.flow_cascade),
  summary(Icons.area_chart),
  moveTimes(Icons.punch_clock),
  conditionalPremoves(Icons.save);

  String l10n(AppLocalizations l10n) {
    switch (this) {
      case AnalysisTab.pgn:
        return l10n.studyPgnTags;
      case AnalysisTab.explorer:
        return l10n.openingExplorerAndTablebase;
      case AnalysisTab.moves:
        return l10n.movesPlayed;
      case AnalysisTab.summary:
        return l10n.computerAnalysis;
      case AnalysisTab.moveTimes:
        return l10n.moveTimes;
      case AnalysisTab.conditionalPremoves:
        return l10n.conditionalPremoves;
    }
  }
}

/// Layout for the analysis and similar screens (study, broadcast, etc.).
///
/// The layout is responsive and adapts to the screen size and orientation.
///
/// It includes a [TabBarView] with the [children] widgets. If a [TabController]
/// is not provided, then there must be a [DefaultTabController] ancestor.
///
/// The length of the [children] list must match the [tabController]'s
/// [TabController.length] and the length of the [AppBarAnalysisTabIndicator.tabs]
class const AnalysisLayout({
  /// The tab controller for the tab view.
  final TabController? tabController,

  /// If non-null, a tab indicator bar will be shown above the tab view.
  final List<AnalysisTab>? tabs,

  /// The builder for the board widget.
  required final BoardBuilder boardBuilder,

  /// The children of the tab view.
  ///
  /// The length of this list must match the [tabController]'s [TabController.length]
  /// and the length of the [tabs] list.
  required final List<Widget> children,

  /// The side the board is displayed from.
  required final Side pov,

  /// The side to move. In crazyhouse, this enables the [PocketsMenu] of this side.
  required final Side? sideToMove,

  /// A widget to show above the board.
  ///
  /// The widget will included in a parent container with a height of
  /// [kAnalysisBoardHeaderOrFooterHeight].
  final Widget? boardHeader,

  /// A widget to show below the board.
  ///
  /// The widget will included in a parent container with a height of
  /// [kAnalysisBoardHeaderOrFooterHeight].
  final Widget? boardFooter,

  /// A builder for the engine gauge widget.
  final EngineGaugeBuilder? engineGaugeBuilder,

  /// A widget to show below the engine gauge, typically the engine lines.
  final Widget? engineLines,

  /// A widget to show at the bottom of the screen.
  final Widget? bottomBar,

  /// Whether the [bottomBar] floats over the tab view on iOS in portrait, like an iOS toolbar, with
  /// the tab content scrolling under it. The tab views then get the bar height as bottom
  /// `MediaQuery` padding, which their scroll views must apply; it is 0 otherwise.
  final bool bottomBarOverContent = false,

  /// If true, the board is displayed in a small size on portrait orientation.
  ///
  /// This is `false` by default.
  final bool smallBoard = false,

  /// Current state of the pockets, in variants like crazyhouse.
  ///
  /// If not null, will render a [PocketsMenu] for each player.
  final Pockets? pockets,

  /// When non-null, replaces the tab bar and tab view content (used for inline practice mode).
  final Widget? overridePanel,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final floatingBar =
        bottomBarOverContent &&
        bottomBar != null &&
        Theme.of(context).platform == TargetPlatform.iOS &&
        MediaQuery.orientationOf(context) == Orientation.portrait;
    // The bar below the content takes care of the bottom inset itself.
    final tabViewBottomInset = floatingBar ? BottomBar.heightOf(context) : 0.0;

    final colorScheme = ColorScheme.of(context);
    // In light mode, a pure white tab view stands out too much from the background.
    final tabViewColor = Theme.of(context).brightness == Brightness.light
        ? Color.lerp(colorScheme.surface, colorScheme.surfaceContainerLowest, 0.5)!
        : colorScheme.surfaceContainerLowest;

    final content = SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final orientation = constraints.maxWidth > constraints.maxHeight
              ? Orientation.landscape
              : Orientation.portrait;
          final isTablet = isTabletOrLarger(context);
          const tabletBoardRadius = Styles.boardBorderRadius;

          final playerSide = switch (sideToMove) {
            Side.white => PlayerSide.white,
            Side.black => PlayerSide.black,
            null => PlayerSide.none,
          };

          if (orientation == Orientation.landscape) {
            final headerAndFooterHeight =
                (boardHeader != null ? kAnalysisBoardHeaderOrFooterHeight : 0.0) +
                (boardFooter != null ? kAnalysisBoardHeaderOrFooterHeight : 0.0);
            final sideWidth = constraints.biggest.longestSide - constraints.biggest.shortestSide;
            final defaultBoardSize =
                constraints.biggest.shortestSide - (kTabletBoardTableSidePadding * 2);
            final boardSize =
                (sideWidth >= 250
                    ? defaultBoardSize
                    : constraints.biggest.longestSide / kGoldenRatio -
                          (kTabletBoardTableSidePadding * 2)) -
                headerAndFooterHeight;

            final boardPrefs = ref.watch(boardPreferencesProvider);

            return Padding(
              padding: const EdgeInsets.all(kTabletBoardTableSidePadding),
              child: Row(
                textDirection: boardPrefs.landscapeBoardPosition.textDirection,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Column(
                    children: [
                      if (boardHeader != null)
                        Container(
                          // This key is used to preserve the state of the board header when the pov changes
                          key: ValueKey(pov.opposite),
                          decoration: BoxDecoration(
                            borderRadius: isTablet
                                ? tabletBoardRadius.copyWith(
                                    bottomLeft: Radius.zero,
                                    bottomRight: Radius.zero,
                                  )
                                : null,
                          ),
                          clipBehavior: isTablet ? Clip.hardEdge : Clip.none,
                          child: SizedBox(
                            height: kAnalysisBoardHeaderOrFooterHeight,
                            width: boardSize,
                            child: boardHeader,
                          ),
                        ),
                      boardBuilder(
                        context,
                        boardSize,
                        isTablet && boardHeader == null && boardFooter != null
                            ? tabletBoardRadius
                            : null,
                      ),
                      if (boardFooter != null)
                        Container(
                          // This key is used to preserve the state of the board footer when the pov changes
                          key: ValueKey(pov),
                          decoration: BoxDecoration(
                            borderRadius: isTablet
                                ? tabletBoardRadius.copyWith(
                                    topLeft: Radius.zero,
                                    topRight: Radius.zero,
                                  )
                                : null,
                          ),
                          clipBehavior: isTablet ? Clip.hardEdge : Clip.none,
                          height: kAnalysisBoardHeaderOrFooterHeight,
                          width: boardSize,
                          child: boardFooter,
                        ),
                    ],
                  ),
                  if (engineGaugeBuilder != null) ...[
                    const SizedBox(width: 4.0),
                    Container(
                      clipBehavior: Clip.hardEdge,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(4.0)),
                      child: engineGaugeBuilder!(context),
                    ),
                  ],
                  const SizedBox(width: 16.0),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ?engineLines,
                        if (pockets != null)
                          Align(
                            alignment: Alignment.center,
                            child: PocketsMenu(
                              side: pov.opposite,
                              sideToMove: sideToMove,
                              playerSide: playerSide,
                              pockets: pockets!,
                              squareSize: pocketSquareSize(
                                boardSize: boardSize,
                                isTablet: isTablet,
                              ),
                            ),
                          ),
                        Expanded(
                          child: Card(
                            clipBehavior: Clip.hardEdge,
                            semanticContainer: false,
                            child: overridePanel != null
                                ? MediaQuery(
                                    data: MediaQuery.of(context).copyWith(
                                      padding: MediaQuery.paddingOf(context).copyWith(bottom: 0.0),
                                    ),
                                    child: overridePanel!,
                                  )
                                : _AnalysisTabView(
                                    bottomInset: 0.0,
                                    tabs: tabs,
                                    controller: tabController,
                                    children: children,
                                  ),
                          ),
                        ),
                        if (pockets != null)
                          Align(
                            alignment: Alignment.center,
                            child: PocketsMenu(
                              side: pov,
                              sideToMove: sideToMove,
                              playerSide: playerSide,
                              pockets: pockets!,
                              squareSize: pocketSquareSize(
                                boardSize: boardSize,
                                isTablet: isTablet,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          } else {
            final boardPadding = isTablet
                ? const EdgeInsets.all(kTabletBoardTableSidePadding)
                : isShortVerticalScreen(context)
                ? const EdgeInsets.symmetric(horizontal: kShortScreenBoardSideMargin)
                : const EdgeInsets.symmetric(horizontal: kPhoneBoardSideMargin);

            // The board, its eval gauge, header and footer are one centered column, as wide as the
            // board and the gauge, whatever the board size. The board does not span the whole
            // screen width, so it and the gauge have rounded corners, with a gap between them.
            final evalGaugeSize = engineGaugeBuilder != null
                ? getEvalGaugeWidth(context) + kAnalysisBoardInnerMargin
                : 0.0;

            final defaultBoardSize =
                (smallBoard ? kSmallBoardScale : 1.0) *
                (constraints.biggest.shortestSide - boardPadding.horizontal - evalGaugeSize);

            // The height left above a bar floating over the content.
            final remainingHeight = constraints.maxHeight - tabViewBottomInset - defaultBoardSize;
            final isSmallScreen = remainingHeight < kSmallHeightMinusBoard;
            final additionalBoardSidePaddingForPockets = isSmallScreen ? 70.0 : 16.0;

            final boardSize =
                defaultBoardSize - (pockets != null ? additionalBoardSidePaddingForPockets : 0.0);

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ?engineLines,
                Padding(
                  padding: EdgeInsets.symmetric(vertical: boardPadding.vertical / 2),
                  child: SizedBox(
                    width: boardSize + evalGaugeSize,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (pockets != null)
                          PocketsMenu(
                            side: pov.opposite,
                            sideToMove: sideToMove,
                            playerSide: playerSide,
                            pockets: pockets!,
                            squareSize: pocketSquareSize(boardSize: boardSize, isTablet: isTablet),
                          ),
                        if (boardHeader != null)
                          // This key is used to preserve the state of the board header when the pov changes
                          SizedBox(
                            key: ValueKey(pov.opposite),
                            height: kAnalysisBoardHeaderOrFooterHeight,
                            child: boardHeader,
                          ),
                        Row(
                          children: [
                            boardBuilder(context, boardSize, tabletBoardRadius),
                            if (engineGaugeBuilder != null) ...[
                              const SizedBox(width: kAnalysisBoardInnerMargin),
                              ClipRRect(
                                borderRadius: tabletBoardRadius,
                                child: SizedBox(
                                  height: boardSize,
                                  child: engineGaugeBuilder!(context),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (boardFooter != null)
                          SizedBox(
                            // This key is used to preserve the state of the board footer when the pov changes
                            key: ValueKey(pov),
                            height: kAnalysisBoardHeaderOrFooterHeight,
                            child: boardFooter,
                          ),
                        if (pockets != null)
                          PocketsMenu(
                            side: pov,
                            sideToMove: sideToMove,
                            playerSide: playerSide,
                            pockets: pockets!,
                            squareSize: pocketSquareSize(boardSize: boardSize, isTablet: isTablet),
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: isTablet
                        ? const EdgeInsets.symmetric(horizontal: kTabletBoardTableSidePadding)
                        : EdgeInsets.zero,
                    child: Container(
                      decoration: BoxDecoration(color: tabViewColor),
                      child: overridePanel != null
                          ? MediaQuery(
                              data: MediaQuery.of(context).copyWith(
                                padding: MediaQuery.paddingOf(context)
                                    .copyWith(bottom: tabViewBottomInset),
                              ),
                              child: overridePanel!,
                            )
                          : _AnalysisTabView(
                              bottomInset: tabViewBottomInset,
                              tabs: tabs,
                              controller: tabController,
                              children: children,
                            ),
                    ),
                  ),
                ),
              ],
            );
          }
        },
      ),
    );

    if (floatingBar) {
      return Stack(
        children: [
          Positioned.fill(
            child: BottomBarScrollEdgeEffect(
              enabled: true,
              barHeight: tabViewBottomInset,
              color: tabViewColor,
              child: content,
            ),
          ),
          Positioned(left: 0, right: 0, bottom: 0, child: ThickBottomBarGlass(child: bottomBar!)),
        ],
      );
    }

    return Column(
      children: [
        Expanded(child: content),
        ?bottomBar,
      ],
    );
  }
}

class const _AnalysisTabView({
  /// The bottom `MediaQuery` padding of the tab views: the height of a bar floating over them.
  required final double bottomInset,
  required final List<AnalysisTab>? tabs,
  required final TabController? controller,
  required final List<Widget> children,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const iconSize = 18.0;

    return Column(
      children: [
        if (tabs != null && tabs!.length > 1)
          Container(
            decoration: BoxDecoration(color: ColorScheme.of(context).surface),
            child: TabBar(
              controller: controller,
              tabs: tabs!
                  .map(
                    (tab) => Tooltip(
                      message: tab.l10n(context.l10n),
                      child: Tab(
                        height: iconSize + 8.0,
                        icon: Icon(tab.icon, size: iconSize, semanticLabel: tab.l10n(context.l10n)),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        Expanded(
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(padding: MediaQuery.paddingOf(context).copyWith(bottom: bottomInset)),
            child: TabBarView(controller: controller, children: children),
          ),
        ),
      ],
    );
  }
}
