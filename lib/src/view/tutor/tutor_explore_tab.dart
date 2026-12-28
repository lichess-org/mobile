import 'package:fl_chart/fl_chart.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_controller.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_widgets.dart';
import 'package:material_ui/material_ui.dart';

/// Classic Lichess Insights custom Metric × Dimension query builder.
class const TutorExploreTab({
  required final TutorState state,
  required final void Function({TutorMatrixMetric? metric, TutorMatrixDimension? dimension})
  onChangeQuery,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final rows = state.matrixRows;
    final maxVal = rows.fold<double>(1, (m, r) => r.value > m ? r.value : m);

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        const TutorSectionTitle(title: 'Custom Insights Matrix'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<TutorMatrixMetric>(
                  initialValue: state.matrixMetric,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Metric',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (final m in TutorMatrixMetric.values)
                      DropdownMenuItem(
                        value: m,
                        child: Text(m.label, overflow: .ellipsis),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) onChangeQuery(metric: v);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<TutorMatrixDimension>(
                  initialValue: state.matrixDimension,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Group by',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (final d in TutorMatrixDimension.values)
                      DropdownMenuItem(
                        value: d,
                        child: Text(d.label, overflow: .ellipsis),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) onChangeQuery(dimension: v);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (rows.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No data for this combination with the active filters.')),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 16, 16, 12),
                child: SizedBox(
                  height: (rows.take(10).length * 28.0).clamp(120, 300),
                  child: BarChart(
                    BarChartData(
                      maxY: maxVal * 1.15,
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: true),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(),
                        rightTitles: const AxisTitles(),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 34,
                            getTitlesWidget: (val, _) {
                              final idx = val.toInt();
                              final visible = rows.take(8).toList();
                              if (idx < 0 || idx >= visible.length) {
                                return const SizedBox.shrink();
                              }
                              final short = visible[idx].label.length > 9
                                  ? '${visible[idx].label.substring(0, 8)}…'
                                  : visible[idx].label;
                              return Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(short, style: const TextStyle(fontSize: 9)),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        for (int i = 0; i < rows.take(8).length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: rows[i].value,
                                width: 20,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                color: state.matrixMetric.higherIsBetter
                                    ? LichessColors.primary
                                    : Colors.orange,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const TutorSectionTitle(title: 'Breakdown table'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final r in rows)
                    ListTile(
                      dense: true,
                      title: Text(
                        r.label,
                        maxLines: 1,
                        overflow: .ellipsis,
                        style: const TextStyle(fontSize: 13, fontWeight: .w600),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: TutorWdlBar(
                          wins: r.wins,
                          draws: r.draws,
                          losses: r.losses,
                          height: 5,
                        ),
                      ),
                      trailing: Column(
                        mainAxisAlignment: .center,
                        crossAxisAlignment: .end,
                        children: [
                          Text(
                            state.matrixMetric.format(r.value),
                            style: const TextStyle(fontSize: 13, fontWeight: .w700),
                          ),
                          Text('${r.count} items', style: const TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
