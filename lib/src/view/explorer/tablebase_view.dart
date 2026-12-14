import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/explorer/tablebase.dart';
import 'package:lichess_mobile/src/model/explorer/tablebase_repository.dart';
import 'package:lichess_mobile/src/network/connectivity.dart';
import 'package:lichess_mobile/src/theme.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/explorer/explorer_request_throttle.dart';
import 'package:lichess_mobile/src/view/explorer/explorer_view.dart';
import 'package:lichess_mobile/src/widgets/shimmer.dart';
import 'package:material_ui/material_ui.dart';

/// Displays the tablebase moves of the given position.
///
/// Network requests are throttled ([ExplorerRequestThrottle]).
class const TablebaseView({
  required final Position position,
  final void Function(Move)? onMoveSelected,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<TablebaseView> createState() => _TablebaseViewState();
}

class _TablebaseViewState() extends ConsumerState<TablebaseView> with ExplorerRequestThrottle {
  /// Last tablebase moves shown, displayed while the next ones are loading. Forgotten when a message
  /// is shown instead, which would make them unrelated to the shown position.
  List<Widget>? _lastChildren;

  @override
  Position positionOf(TablebaseView widget) => widget.position;

  void _onMoveSelected(Move move) {
    onExplorerMoveSelected();
    widget.onMoveSelected?.call(move);
  }

  @override
  Widget build(BuildContext context) {
    final position = widget.position;
    final tablebaseAsync = isThrottled
        ? const AsyncLoading<TablebaseEntry?>()
        : ref.watch(tablebaseProvider(requested));

    switch (tablebaseAsync) {
      case AsyncData(:final value):
        if (value == null) {
          final message = ref.watch(isDeviceOnlineProvider)
              ? 'Position not in tablebase.'
              : context.l10n.mobileTablebaseOffline;
          _lastChildren = null;
          return Center(
            child: Padding(padding: const EdgeInsets.all(16.0), child: Text(message)),
          );
        }

        final pieceNotation = ref
            .watch(pieceNotationProvider)
            .maybeWhen(
              data: (value) => value,
              orElse: () => defaultAccountPreferences.pieceNotation,
            );
        final children = <Widget>[];

        void addMoveSection({
          required TablebaseCategory category,
          required String headerKey,
          required Widget headerChild,
          required bool? isWinningForWhite,
          required String moveKeyPrefix,
        }) {
          final moves = value.moves
              .where((move) => move.category == invertTablebaseCategory(category))
              .toList();
          if (moves.isNotEmpty) {
            children.add(_TablebaseHeaderTile(key: Key(headerKey), child: headerChild));
            children.addAll(
              List.generate(moves.length, (int index) {
                return _TablebaseMoveRow(
                  key: Key('$moveKeyPrefix-${moves[index].uci}'),
                  move: moves[index],
                  color: index.isEven ? context.lichessTheme.rowEven : context.lichessTheme.rowOdd,
                  onMoveSelected: widget.onMoveSelected != null ? _onMoveSelected : null,
                  isWinningForWhite: isWinningForWhite,
                  pieceNotation: pieceNotation,
                );
              }, growable: false),
            );
          }
        }

        addMoveSection(
          category: TablebaseCategory.win,
          headerKey: 'winMovesHeader',
          headerChild: Text(context.l10n.winning),
          isWinningForWhite: position.turn == Side.white,
          moveKeyPrefix: 'win-move',
        );
        addMoveSection(
          category: TablebaseCategory.unknown,
          headerKey: 'unknownMovesHeader',
          headerChild: Text(context.l10n.unknown),
          isWinningForWhite: null,
          moveKeyPrefix: 'unknown-move',
        );
        addMoveSection(
          category: TablebaseCategory.syzygyWin,
          headerKey: 'syzygyWinMovesHeader',
          headerChild: Text(context.l10n.unknownDueToRounding),
          isWinningForWhite: position.turn == Side.white,
          moveKeyPrefix: 'syzygy-win-move',
        );
        addMoveSection(
          category: TablebaseCategory.maybeWin,
          headerKey: 'maybeWinMovesHeader',
          headerChild: const Text('Win or 50 move draw'),
          isWinningForWhite: position.turn == Side.white,
          moveKeyPrefix: 'maybe-win-move',
        );
        addMoveSection(
          category: TablebaseCategory.cursedWin,
          headerKey: 'cursedWinMovesHeader',
          headerChild: Text(context.l10n.winPreventedBy50MoveRule),
          isWinningForWhite: position.turn == Side.white,
          moveKeyPrefix: 'cursed-win-move',
        );
        addMoveSection(
          category: TablebaseCategory.draw,
          headerKey: 'drawMovesHeader',
          headerChild: Text(context.l10n.draw),
          isWinningForWhite: null,
          moveKeyPrefix: 'draw-move',
        );
        addMoveSection(
          category: TablebaseCategory.blessedLoss,
          headerKey: 'blessedLossMovesHeader',
          headerChild: Text(context.l10n.lossSavedBy50MoveRule),
          isWinningForWhite: null,
          moveKeyPrefix: 'blessed-loss-move',
        );
        addMoveSection(
          category: TablebaseCategory.maybeLoss,
          headerKey: 'maybeLossMovesHeader',
          headerChild: const Text('Loss or 50 move draw'),
          isWinningForWhite: position.turn != Side.white,
          moveKeyPrefix: 'maybe-loss-move',
        );
        addMoveSection(
          category: TablebaseCategory.syzygyLoss,
          headerKey: 'syzygyLossMovesHeader',
          headerChild: Text(context.l10n.unknownDueToRounding),
          isWinningForWhite: position.turn != Side.white,
          moveKeyPrefix: 'syzygy-loss-move',
        );
        addMoveSection(
          category: TablebaseCategory.loss,
          headerKey: 'losingMovesHeader',
          headerChild: Text(context.l10n.losing),
          isWinningForWhite: position.turn != Side.white,
          moveKeyPrefix: 'loss-move',
        );

        _lastChildren = children;
        return _TablebaseListView(isLoading: false, children: children);

      case AsyncError(:final error):
        debugPrint('SEVERE: [TablebaseView] could not load tablebase data; $error');
        final message = ref.watch(isDeviceOnlineProvider)
            ? 'Could not load tablebase data.'
            : context.l10n.mobileTablebaseOffline;
        _lastChildren = null;
        return Center(
          child: Padding(padding: const EdgeInsets.all(16.0), child: Text(message)),
        );

      case _:
        return _TablebaseListView(
          isLoading: true,
          children:
              _lastChildren ??
              [
                Shimmer(
                  child: ShimmerLoading(
                    isLoading: true,
                    child: _TablebaseLoadingPlaceholder(position: position),
                  ),
                ),
              ],
        );
    }
  }
}

class const _TablebaseListView({
  required final List<Widget> children,
  required final bool isLoading,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final loadingOverlay = Positioned.fill(
      child: IgnorePointer(
        ignoring: !isLoading,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          curve: Curves.fastOutSlowIn,
          opacity: isLoading ? 0.20 : 0.0,
          child: ColoredBox(color: brightness == Brightness.dark ? Colors.black : Colors.white),
        ),
      ),
    );

    return Stack(
      children: [
        ListView(
          // Scrolls under a bar floating over it.
          padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
          children: children,
        ),
        loadingOverlay,
      ],
    );
  }
}

class const _TablebaseHeaderTile({required final Widget child, super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: ColorScheme.of(context).surfaceDim,
      padding: kExplorerTableRowPadding,
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontWeight: FontWeight.bold),
        child: child,
      ),
    );
  }
}

class const _TablebaseMoveRow({
  required final TablebaseMove move,
  required final Color color,
  required final bool? isWinningForWhite,
  required final PieceNotation pieceNotation,
  final void Function(Move)? onMoveSelected,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final metrics = <String>[];

    if (move.checkmate) {
      metrics.add(context.l10n.checkmate);
    } else if (move.stalemate) {
      metrics.add(context.l10n.stalemate);
    } else if (move.insufficientMaterial) {
      metrics.add(context.l10n.insufficientMaterial);
    } else if (move.category == TablebaseCategory.draw) {
      metrics.add(context.l10n.draw);
    } else {
      if ((move.dtz != null || move.dtc != null) && move.zeroing) {
        move.san.contains('x')
            ? metrics.add(context.l10n.capture)
            : metrics.add(context.l10n.pawnMove);
      } else if (move.dtz != null) {
        metrics.add('DTZ ${move.dtz!.abs()}');
      }
      if (move.dtc != null) metrics.add('DTC ${move.dtc!.abs()}');
      if (move.dtm != null) metrics.add('DTM ${move.dtm!.abs()}');
    }

    Widget metricsWidget = const SizedBox.shrink();

    if (metrics.isNotEmpty) {
      final List<Widget> metricBoxes = metrics.map((metric) {
        final Widget metricText = Text(metric, style: const TextStyle(fontSize: 12));

        if (isWinningForWhite == true) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            decoration: BoxDecoration(
              color: whiteBoxColor(context),
              borderRadius: BorderRadius.circular(5),
            ),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: Colors.black),
              child: metricText,
            ),
          );
        } else if (isWinningForWhite == false) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            decoration: BoxDecoration(
              color: blackBoxColor(context),
              borderRadius: BorderRadius.circular(5),
            ),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: Colors.white),
              child: metricText,
            ),
          );
        } else {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            decoration: BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(5)),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: Colors.white),
              child: metricText,
            ),
          );
        }
      }).toList();
      metricsWidget = Wrap(spacing: 8.0, runSpacing: 4.0, children: metricBoxes);
    }
    return InkWell(
      onTap: onMoveSelected != null ? () => onMoveSelected!(Move.parse(move.uci)!) : null,
      child: Container(
        color: color,
        padding: kExplorerTableRowPadding,
        child: Row(
          children: [
            Expanded(
              child: Text(
                move.san,
                style: TextStyle(
                  fontFamily: pieceNotation == PieceNotation.symbol ? 'ChessFont' : null,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            metricsWidget,
          ],
        ),
      ),
    );
  }
}

class const _TablebaseLoadingPlaceholder({required final Position position})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 20 + (kExplorerTableRowVerticalPadding * 2),
          color: Colors.grey[300],
          margin: const EdgeInsets.only(bottom: 8),
        ),
        ...List.generate(
          position.legalMoves.length,
          (index) => Container(
            height: 20 + (kExplorerTableRowVerticalPadding * 2),
            color: Colors.grey[200],
            margin: const EdgeInsets.only(bottom: 1),
          ),
        ),
      ],
    );
  }
}
