import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_models.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/theme.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/explorer/explorer_view.dart';
import 'package:lichess_mobile/src/view/explorer/opening_explorer_settings.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/recommended_puzzle_training.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// The bar showing the name of the opening, with a link to its lichess.org page and a button to
/// open the explorer settings.
class const OpeningNameHeader({required final Opening opening, super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isStartPosition = opening.name == context.l10n.startPosition;
    final color = ColorScheme.of(context).onSurface;
    return Container(
      padding: kExplorerTableRowPadding,
      decoration: BoxDecoration(color: ColorScheme.of(context).surfaceDim),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: isStartPosition
                  ? null
                  : () => launchUrl(Uri.parse('https://lichess.org/opening/${opening.name}')),
              child: Row(
                children: [
                  if (!isStartPosition) ...[
                    Icon(Icons.open_in_browser_outlined, color: color),
                    const SizedBox(width: 6.0),
                  ],
                  Expanded(
                    child: Text(
                      opening.eco.isNotEmpty ? '${opening.eco} ${opening.name}' : opening.name,
                      style: TextStyle(color: color, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6.0),
          if (!isStartPosition)
            Consumer(
              builder: (context, ref, _) {
                final linesAsync = ref.watch(allOpeningLinesProvider);
                final matched = switch (linesAsync) {
                  AsyncData(:final value) => matchOpeningLine(
                    lines: value,
                    openingName: opening.name,
                  ),
                  _ => null,
                };
                return Row(
                  mainAxisSize: .min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 10.0),
                      child: Semantics(
                        button: true,
                        label: 'Opening Puzzles',
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => openOpeningPuzzles(context, ref, opening.name),
                          child: Icon(Icons.extension_outlined, color: color),
                        ),
                      ),
                    ),
                    if (matched != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 10.0),
                        child: Semantics(
                          button: true,
                          label: 'Train this opening',
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => Navigator.of(context).pushHidingTabBar(
                              AnalysisScreen.buildOpeningTrainerRoute(
                                OpeningTrainerArgs(line: matched, side: matched.suggestedSide),
                              ),
                            ),
                            child: Icon(Icons.school_outlined, color: color),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          Semantics(
            button: true,
            label: context.l10n.settingsSettings,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAdaptiveBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => const OpeningExplorerSettings(),
              ),
              child: Icon(Icons.settings, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// A centered, padded informational message shown in place of explorer or tablebase results
/// (e.g. max depth reached, offline, no data).
class const ExplorerMessage(final String message, {super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(message, textAlign: TextAlign.center),
    );
  }
}

/// Table of moves for the opening explorer.
class OpeningExplorerMoveTable extends ConsumerWidget {
  const new({
    required this.moves,
    required this.whiteWins,
    required this.draws,
    required this.blackWins,
    this.onMoveSelected,
    this.isIndexing = false,
  }) : _isLoading = false;

  const new loading()
    : _isLoading = true,
      moves = const IListConst([]),
      whiteWins = 0,
      draws = 0,
      blackWins = 0,
      isIndexing = false,
      onMoveSelected = null;

  final IList<OpeningMove> moves;
  final int whiteWins;
  final int draws;
  final int blackWins;
  final void Function(Move)? onMoveSelected;
  final bool isIndexing;

  final bool _isLoading;

  String formatNum(int num) => NumberFormat.compact().format(num);

  static const columnWidths = {
    0: IntrinsicColumnWidth(),
    1: IntrinsicColumnWidth(),
    2: IntrinsicColumnWidth(),
    3: FlexColumnWidth(),
  };

  // The cells are spaced by their start padding; the bar is padded at its end too, the same as the
  // edge of the table. The right-aligned percentage is usually far from the move anyway, as its
  // column is sized for the longest moves.
  static const _cellPadding = EdgeInsetsDirectional.only(
    start: kExplorerTableRowHorizontalPadding,
    top: kExplorerTableRowVerticalPadding,
    bottom: kExplorerTableRowVerticalPadding,
  );
  static const _percentPadding = EdgeInsetsDirectional.only(
    start: kExplorerTableRowHorizontalPadding / 2,
    top: kExplorerTableRowVerticalPadding,
    bottom: kExplorerTableRowVerticalPadding,
  );
  static const _barPadding = kExplorerTableRowPadding;
  static const _numberStyle = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

  /// Long moves, to size the move column.
  static const _kWidestSans = ['exd8=Q+', 'O-O-O+', 'Nbxd7+'];

  /// Candidates for widest counts. Compact format depends on locale.
  static const _kWidestCounts = [
    888,
    8880,
    88800,
    888000,
    8880000,
    88800000,
    888000000,
    8880000000,
    88800000000,
    888000000000,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (_isLoading) {
      return loadingTable;
    }

    final pieceNotation = ref
        .watch(pieceNotationProvider)
        .maybeWhen(data: (value) => value, orElse: () => defaultAccountPreferences.pieceNotation);
    final games = whiteWins + draws + blackWins;
    final moveStyle = TextStyle(
      fontFamily: pieceNotation == PieceNotation.symbol ? 'ChessFont' : null,
    );

    List<Widget> statsCells({
      required int moveGames,
      required int white,
      required int draws,
      required int black,
    }) => [
      Padding(
        padding: _percentPadding,
        child: Text(
          '${((moveGames / games) * 100).round()}%',
          style: _numberStyle,
          textAlign: TextAlign.end,
        ),
      ),
      Padding(
        padding: _cellPadding,
        child: Text(formatNum(moveGames), style: _numberStyle, textAlign: TextAlign.end),
      ),
      Padding(
        padding: _barPadding,
        child: _WinPercentageChart(whiteWins: white, draws: draws, blackWins: black),
      ),
    ];

    return Table(
      columnWidths: columnWidths,
      children: [
        TableRow(
          decoration: BoxDecoration(color: ColorScheme.of(context).surfaceDim),
          children: [
            Padding(
              padding: _cellPadding,
              child: _SizedForWidest(
                samples: [for (final san in _kWidestSans) Text(san, style: moveStyle)],
                child: Text(context.l10n.move, style: kHeaderTextStyle),
              ),
            ),
            // Extends over share and count column.
            Padding(
              padding: _percentPadding,
              child: _SizedForWidest(
                samples: const [Text('100%', style: _numberStyle)],
                child: SizedBox(
                  width: 0,
                  child: OverflowBox(
                    maxWidth: double.infinity,
                    fit: OverflowBoxFit.deferToChild,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(context.l10n.games, style: kHeaderTextStyle, maxLines: 1),
                  ),
                ),
              ),
            ),
            Padding(
              padding: _cellPadding,
              child: _SizedForWidest(
                samples: [
                  for (final count in _kWidestCounts) Text(formatNum(count), style: _numberStyle),
                ],
                child: const SizedBox.shrink(),
              ),
            ),
            Padding(
              padding: _barPadding,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.whiteDrawBlack,
                      style: kHeaderTextStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isIndexing) const IndexingIndicator(),
                ],
              ),
            ),
          ],
        ),
        ...List.generate(moves.length, (int index) {
          final move = moves.get(index);
          void onTap() => onMoveSelected?.call(Move.parse(move.uci)!);
          return TableRow(
            decoration: BoxDecoration(
              color: index.isEven ? context.lichessTheme.rowEven : context.lichessTheme.rowOdd,
            ),
            children: [
              TableRowInkWell(
                onTap: onTap,
                child: Padding(
                  padding: _cellPadding,
                  child: Text(move.san, style: moveStyle),
                ),
              ),
              ...statsCells(
                moveGames: move.games,
                white: move.white,
                draws: move.draws,
                black: move.black,
              ).map((cell) => TableRowInkWell(onTap: onTap, child: cell)),
            ],
          );
        }),
        if (moves.isNotEmpty)
          TableRow(
            decoration: BoxDecoration(
              color: moves.length.isEven
                  ? context.lichessTheme.rowEven
                  : context.lichessTheme.rowOdd,
            ),
            children: [
              Container(
                padding: _cellPadding,
                alignment: Alignment.centerLeft,
                child: const Icon(Icons.functions, size: 20),
              ),
              ...statsCells(moveGames: games, white: whiteWins, draws: draws, black: blackWins),
            ],
          )
        else
          TableRow(
            decoration: BoxDecoration(color: ColorScheme.of(context).surfaceContainerLow),
            children: [
              Padding(
                padding: _cellPadding,
                child: Text(
                  String.fromCharCode(Icons.not_interested_outlined.codePoint),
                  style: TextStyle(fontFamily: Icons.not_interested_outlined.fontFamily),
                ),
              ),
              const SizedBox.shrink(),
              const SizedBox.shrink(),
              Padding(padding: _barPadding, child: Text(context.l10n.noGameFound)),
            ],
          ),
      ],
    );
  }

  static final loadingTable = Table(
    columnWidths: columnWidths,
    children: List.generate(
      10,
      (int index) => const TableRow(
        children: [
          Padding(padding: _cellPadding, child: _LoadingCell(width: 36)),
          Padding(padding: _percentPadding, child: _LoadingCell(width: 32)),
          Padding(padding: _cellPadding, child: _LoadingCell(width: 36)),
          Padding(padding: _barPadding, child: _LoadingCell()),
        ],
      ),
    ),
  );
}

/// Shows [child], sized to be at least as wide as each of the [samples], which are not shown and
/// take no height.
class const _SizedForWidest({required final Widget child, required final List<Widget> samples})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        for (final sample in samples)
          SizedBox(
            height: 0,
            child: Visibility(
              visible: false,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: sample,
            ),
          ),
      ],
    );
  }
}

/// A placeholder of a cell of [OpeningExplorerMoveTable.loading], as wide as [width] or the column.
class const _LoadingCell({final double width = double.infinity}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      width: width,
      decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(5)),
    );
  }
}

class const IndexingIndicator() extends StatefulWidget {
  @override
  State<IndexingIndicator> createState() => _IndexingIndicatorState();
}

class _IndexingIndicatorState() extends State<IndexingIndicator> with TickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    controller = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..addListener(() {
        setState(() {});
      });
    controller.repeat();
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 12.0,
      height: 12.0,
      child: CircularProgressIndicator(
        strokeWidth: 1.5,
        value: controller.value,
        semanticsLabel: 'Indexing',
      ),
    );
  }
}

class const OpeningExplorerHeaderTile({required final Widget child, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: kExplorerTableRowPadding,
      decoration: BoxDecoration(color: ColorScheme.of(context).surfaceDim),
      child: child,
    );
  }
}

/// A game tile for the opening explorer.
class const OpeningExplorerGameTile({
  required final Side pov,
  required final OpeningExplorerGame game,
  required final Color color,
  required final int ply,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<OpeningExplorerGameTile> createState() => _OpeningExplorerGameTileState();
}

class _OpeningExplorerGameTileState() extends ConsumerState<OpeningExplorerGameTile> {
  @override
  Widget build(BuildContext context) {
    const widthResultBox = 50.0;
    const paddingResultBox = EdgeInsets.all(5);

    return Container(
      padding: kExplorerTableRowPadding,
      color: widget.color,
      child: InkWell(
        onTap: () async {
          final client = ref.read(sessionlessClientProvider);
          await client.get(lichessUri('/import/master/${widget.game.id}/${widget.pov.name}'));
          if (!context.mounted) return;
          Navigator.of(context).push(
            AnalysisScreen.buildRoute(
              AnalysisOptions.archivedGame(
                orientation: widget.pov,
                gameId: widget.game.id,
                initialMoveCursor: widget.ply,
              ),
            ),
          );
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.game.white.rating.toString()),
                Text(widget.game.black.rating.toString()),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.game.white.name, overflow: TextOverflow.ellipsis),
                  Text(widget.game.black.name, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            Row(
              children: [
                if (widget.game.winner == 'white')
                  Container(
                    width: widthResultBox,
                    padding: paddingResultBox,
                    decoration: BoxDecoration(
                      color: whiteBoxColor(context),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      '1-0',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black),
                    ),
                  )
                else if (widget.game.winner == 'black')
                  Container(
                    width: widthResultBox,
                    padding: paddingResultBox,
                    decoration: BoxDecoration(
                      color: blackBoxColor(context),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      '0-1',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                else
                  Container(
                    width: widthResultBox,
                    padding: paddingResultBox,
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      '½-½',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                if (widget.game.month != null) ...[
                  const SizedBox(width: 10.0),
                  Text(
                    widget.game.month!,
                    style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
                  ),
                ],
                if (widget.game.speed != null) ...[
                  const SizedBox(width: 10.0),
                  Icon(widget.game.speed!.icon, size: 20),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class const _WinPercentageChart({
  required final int whiteWins,
  required final int draws,
  required final int blackWins,
}) extends StatelessWidget {
  int percentGames(int games) => ((games / (whiteWins + draws + blackWins)) * 100).round();

  /// The share of a section, without the percent sign in narrower ones, and none in the narrowest.
  String label(int percent) => percent > 20
      ? '$percent%'
      : percent > 12
      ? '$percent'
      : '';

  @override
  Widget build(BuildContext context) {
    final percentWhite = percentGames(whiteWins);
    final percentDraws = percentGames(draws);
    final percentBlack = percentGames(blackWins);

    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: Row(
        children: [
          Expanded(
            flex: percentWhite,
            child: ColoredBox(
              color: whiteBoxColor(context),
              child: Text(
                label(percentWhite),
                textAlign: TextAlign.center,
                softWrap: false,
                style: const TextStyle(color: Colors.black),
              ),
            ),
          ),
          Expanded(
            flex: percentDraws,
            child: ColoredBox(
              color: Colors.grey,
              child: Text(
                label(percentDraws),
                textAlign: TextAlign.center,
                softWrap: false,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
          Expanded(
            flex: percentBlack,
            child: ColoredBox(
              color: blackBoxColor(context),
              child: Text(
                label(percentBlack),
                textAlign: TextAlign.center,
                softWrap: false,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
