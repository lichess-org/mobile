import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_widgets.dart';
import 'package:material_ui/material_ui.dart';

enum _PieceHeatMode() {
  destination,
  blunderFrom,
  blunderTo,
}

class const TutorPiecesTab({required final TutorAggregatedInsights insights, super.key})
    extends StatefulWidget {
  @override
  State<TutorPiecesTab> createState() => _TutorPiecesTabState();
}

class _TutorPiecesTabState() extends State<TutorPiecesTab> {
  TutorPieceType _selectedPiece = .knight;
  _PieceHeatMode _heatMode = .destination;

  @override
  Widget build(BuildContext context) {
    final pieces = widget.insights.pieces;
    if (pieces.isEmpty) {
      return const Center(child: Text('No piece activity data for the filtered games.'));
    }

    final selected = pieces.where((p) => p.piece == _selectedPiece).firstOrNull ?? pieces.first;
    final counts = switch (_heatMode) {
      .destination => selected.destSquares,
      .blunderFrom => selected.blunderFromSquares,
      .blunderTo => selected.blunderToSquares,
    };
    final heatColor = _heatMode == .destination ? LichessColors.primary : LichessColors.red;

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        const TutorSectionTitle(title: 'Piece square heatmap'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final p in pieces)
                    ChoiceChip(
                      label: Text('${p.piece.label} (${(p.moveShare * 100).toStringAsFixed(0)}%)'),
                      selected: selected.piece == p.piece,
                      onSelected: (_) => setState(() => _selectedPiece = p.piece),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              SegmentedButton<_PieceHeatMode>(
                segments: const [
                  ButtonSegment(value: .destination, label: Text('Moves')),
                  ButtonSegment(value: .blunderFrom, label: Text('Bl. from')),
                  ButtonSegment(value: .blunderTo, label: Text('Bl. to')),
                ],
                selected: {_heatMode},
                style: const ButtonStyle(visualDensity: .compact),
                onSelectionChanged: (s) => setState(() => _heatMode = s.first),
              ),
              const SizedBox(height: 12),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: TutorSquareHeatmap(counts: counts, heatColor: heatColor),
                ),
              ),
            ],
          ),
        ),
        const TutorSectionTitle(title: 'Piece usage & accuracy table'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Card(
            margin: EdgeInsets.zero,
            child: SingleChildScrollView(
              scrollDirection: .horizontal,
              child: DataTable(
                columnSpacing: 16,
                headingRowHeight: 38,
                dataRowMinHeight: 40,
                dataRowMaxHeight: 44,
                columns: const [
                  DataColumn(label: Text('Piece')),
                  DataColumn(label: Text('Share'), numeric: true),
                  DataColumn(label: Text('Moves'), numeric: true),
                  DataColumn(label: Text('Cap.'), numeric: true),
                  DataColumn(label: Text('Surv.'), numeric: true),
                  DataColumn(label: Text('Blund.'), numeric: true),
                  DataColumn(label: Text('Bl. %'), numeric: true),
                  DataColumn(label: Text('Mist.'), numeric: true),
                ],
                rows: [
                  for (final p in pieces)
                    DataRow(
                      selected: p.piece == selected.piece,
                      onSelectChanged: (_) => setState(() => _selectedPiece = p.piece),
                      cells: [
                        DataCell(Text(p.piece.label, style: const TextStyle(fontWeight: .w600))),
                        DataCell(Text('${(p.moveShare * 100).toStringAsFixed(1)}%')),
                        DataCell(Text('${p.moves}')),
                        DataCell(Text('${p.captures}')),
                        DataCell(Text('${(p.survivalRate * 100).toStringAsFixed(0)}%')),
                        DataCell(
                          Text(
                            '${p.blunders}',
                            style: TextStyle(
                              color: p.blunders > 0 ? LichessColors.red : null,
                              fontWeight: p.blunders > 0 ? .w700 : .w400,
                            ),
                          ),
                        ),
                        DataCell(Text('${(p.blunderRate * 100).toStringAsFixed(1)}%')),
                        DataCell(Text('${p.mistakes}')),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
