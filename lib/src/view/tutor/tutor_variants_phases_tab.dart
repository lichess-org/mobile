import 'package:fl_chart/fl_chart.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_widgets.dart';
import 'package:material_ui/material_ui.dart';

class const TutorVariantsPhasesTab({required final TutorAggregatedInsights insights, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        const TutorSectionTitle(title: 'Variants & time controls'),
        if (insights.variants.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No variant data.')),
          )
        else
          for (final v in insights.variants)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            v.perf.title,
                            style: const TextStyle(fontSize: 15, fontWeight: .w700),
                          ),
                        ),
                        if (v.latestRating != null)
                          Text(
                            '${v.latestRating} '
                            '(${v.ratingDelta >= 0 ? "+" : ""}${v.ratingDelta})',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: .w600,
                              color: v.ratingDelta >= 0 ? LichessColors.green : LichessColors.red,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TutorWdlBar(wins: v.wins, draws: v.draws, losses: v.losses),
                    const SizedBox(height: 6),
                    Text(
                      '${v.games}g · ${(v.scoreRate * 100).toStringAsFixed(0)}% score · '
                      '${v.avgAccuracy != null ? "${v.avgAccuracy!.toStringAsFixed(1)}% acc · " : ""}'
                      '${v.avgAcpl != null ? "${v.avgAcpl!.toStringAsFixed(1)} ACPL · " : ""}'
                      'Avg ${(v.avgPlies / 2).toStringAsFixed(0)} moves',
                      style: TextStyle(
                        fontSize: 11,
                        color: textShade(context, Styles.subtitleOpacity),
                      ),
                    ),
                    if (v.ratingSeries.length >= 3) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 64,
                        child: LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: false),
                            titlesData: const FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: [
                                  for (final pt in v.ratingSeries)
                                    FlSpot(pt.index.toDouble(), pt.rating.toDouble()),
                                ],
                                isCurved: true,
                                dotData: const FlDotData(show: false),
                                color: LichessColors.primary,
                                barWidth: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        const TutorSectionTitle(title: 'Game phases & endings'),
        if (insights.phases.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No phase breakdown available yet.')),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    SizedBox(
                      height: 160,
                      child: BarChart(
                        BarChartData(
                          maxY: 100,
                          gridData: const FlGridData(show: true, horizontalInterval: 25),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(),
                            rightTitles: const AxisTitles(),
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30,
                                interval: 25,
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (val, _) {
                                  final idx = val.toInt();
                                  if (idx < 0 || idx >= insights.phases.length) {
                                    return const SizedBox.shrink();
                                  }
                                  return Text(
                                    insights.phases[idx].phase.label,
                                    style: const TextStyle(fontSize: 11),
                                  );
                                },
                              ),
                            ),
                          ),
                          barGroups: [
                            for (int i = 0; i < insights.phases.length; i++)
                              BarChartGroupData(
                                x: i,
                                barRods: [
                                  BarChartRodData(
                                    toY: insights.phases[i].avgAccuracy ?? 0,
                                    width: 28,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(6),
                                    ),
                                    color: i == 0
                                        ? LichessColors.primary
                                        : i == 1
                                        ? Colors.orange
                                        : LichessColors.green,
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final p in insights.phases)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(p.phase.label, style: const TextStyle(fontWeight: .w600)),
                        subtitle: Text(
                          '${p.moves} moves · ${p.blunders} bl. · ${p.mistakes} mist. · '
                          '${p.avgMoveTimeSec != null ? "${p.avgMoveTimeSec!.toStringAsFixed(1)}s/move" : "no clock"}',
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: Text(
                          p.avgAccuracy != null
                              ? '${p.avgAccuracy!.toStringAsFixed(1)}%\n${p.avgAcpl?.toStringAsFixed(1) ?? "—"} ACPL'
                              : '—',
                          textAlign: .right,
                          style: const TextStyle(fontSize: 12, fontWeight: .w600),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: TutorKpiCard(
                    label: 'Advantage conversion',
                    value: insights.advantageGames > 0
                        ? '${(insights.conversionRate * 100).toStringAsFixed(0)}%'
                        : '—',
                    subtitle: '${insights.convertedGames}/${insights.advantageGames} won',
                    icon: Icons.check_circle_outline,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TutorKpiCard(
                    label: 'Comeback rate',
                    value: insights.behindGames > 0
                        ? '${(insights.comebackRate * 100).toStringAsFixed(0)}%'
                        : '—',
                    subtitle: '${insights.comebackGames}/${insights.behindGames} saved',
                    icon: Icons.replay_rounded,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
