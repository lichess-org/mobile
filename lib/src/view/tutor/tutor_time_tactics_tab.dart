import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_widgets.dart';
import 'package:material_ui/material_ui.dart';

const List<String> _kDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class const TutorTimeTacticsTab({required final TutorAggregatedInsights insights, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        const TutorSectionTitle(title: 'Time management & clocks'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TutorKpiCard(
                      label: 'Avg move time',
                      value: insights.avgMoveTimeSec != null
                          ? '${insights.avgMoveTimeSec!.toStringAsFixed(1)}s'
                          : '—',
                      icon: Icons.timer_outlined,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TutorKpiCard(
                      label: 'Time-trouble bl.',
                      value: insights.timeTroubleMoves > 0
                          ? '${(insights.timeTroubleBlunderRate * 100).toStringAsFixed(1)}%'
                          : '—',
                      subtitle:
                          '${insights.timeTroubleBlunders}/${insights.timeTroubleMoves} moves',
                      valueColor: insights.timeTroubleBlunderRate >= 0.12
                          ? LichessColors.red
                          : null,
                      icon: Icons.hourglass_bottom_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TutorKpiCard(
                      label: 'Berserk rate',
                      value: '${(insights.berserkRate * 100).toStringAsFixed(1)}%',
                      subtitle: '${insights.berserkWins}/${insights.berserkGames} won',
                      icon: Icons.local_fire_department_outlined,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TutorKpiCard(
                      label: 'Clock-adv win %',
                      value: insights.clockAdvWinRate != null
                          ? '${(insights.clockAdvWinRate! * 100).toStringAsFixed(0)}%'
                          : '—',
                      subtitle: insights.clockDisadvWinRate != null
                          ? 'Behind: ${(insights.clockDisadvWinRate! * 100).toStringAsFixed(0)}%'
                          : null,
                      icon: Icons.speed_rounded,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const TutorSectionTitle(title: 'Castling side performance'),
        _BucketList(buckets: insights.castlingStats),
        const TutorSectionTitle(title: 'Move quality summary'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: .spaceAround,
                children: [
                  _MoveCountPill('Good', insights.goodMoves, LichessColors.green),
                  _MoveCountPill('Inacc.', insights.inaccuracies, Colors.amber),
                  _MoveCountPill('Mistake', insights.mistakes, Colors.orange),
                  _MoveCountPill('Blunder', insights.blunders, LichessColors.red),
                ],
              ),
            ),
          ),
        ),
        const TutorSectionTitle(title: 'Terminations'),
        _BucketList(buckets: insights.terminationStats),
        if (insights.mateMotifs.isNotEmpty) ...[
          const TutorSectionTitle(title: 'Checkmate motifs'),
          _BucketList(buckets: insights.mateMotifs),
        ],
        const TutorSectionTitle(title: 'Opponents & streaks'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: TutorKpiCard(
                  label: 'Avg opponent',
                  value: insights.avgOpponentRating?.toString() ?? '—',
                  subtitle: '${insights.upsetWins} upset wins',
                  icon: Icons.groups_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TutorKpiCard(
                  label: 'Streaks',
                  value: 'W${insights.bestWinStreak} / L${insights.worstLossStreak}',
                  subtitle:
                      'Current: ${insights.currentStreak > 0
                          ? "+${insights.currentStreak}W"
                          : insights.currentStreak < 0
                          ? "${insights.currentStreak.abs()}L"
                          : "—"}',
                  icon: Icons.bolt_rounded,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _BucketList(buckets: insights.opponentBrackets),
        const TutorSectionTitle(title: 'Day × time-of-day heatmap'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Table(
                defaultVerticalAlignment: .middle,
                columnWidths: const {0: FixedColumnWidth(44)},
                children: [
                  TableRow(
                    children: [
                      const SizedBox.shrink(),
                      for (final tod in TutorTimeOfDay.values)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            tod.label.split(' ').first,
                            textAlign: .center,
                            style: const TextStyle(fontSize: 10, fontWeight: .w700),
                          ),
                        ),
                    ],
                  ),
                  for (int d = 1; d <= 7; d++)
                    TableRow(
                      children: [
                        Text(
                          _kDays[d - 1],
                          style: const TextStyle(fontSize: 11, fontWeight: .w600),
                        ),
                        for (final tod in TutorTimeOfDay.values)
                          _ScheduleCell(data: insights.scheduleHeatmap['${d}_${tod.name}']),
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

class const _MoveCountPill(final String label, final int count, final Color color)
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    children: [
      Text(
        '$count',
        style: TextStyle(fontSize: 18, fontWeight: .w700, color: color),
      ),
      Text(
        label,
        style: TextStyle(fontSize: 11, color: textShade(context, Styles.subtitleOpacity)),
      ),
    ],
  );
}

class const _BucketList({required final Iterable<TutorBucketStats> buckets})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (buckets.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text('No data yet.', style: TextStyle(fontSize: 12)),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        margin: EdgeInsets.zero,
        child: Column(
          children: [
            for (final b in buckets)
              ListTile(
                dense: true,
                title: Text(b.label, style: const TextStyle(fontSize: 13, fontWeight: .w600)),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: TutorWdlBar(wins: b.wins, draws: b.draws, losses: b.losses, height: 5),
                ),
                trailing: Text(
                  '${b.games}g · ${(b.scoreRate * 100).toStringAsFixed(0)}%'
                  '${b.avgAccuracy != null ? "\n${b.avgAccuracy!.toStringAsFixed(0)}% acc" : ""}',
                  textAlign: .right,
                  style: const TextStyle(fontSize: 11, fontWeight: .w600),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class const _ScheduleCell({required final ({int games, double scoreRate})? data})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final g = data?.games ?? 0;
    final score = data?.scoreRate ?? 0.5;
    final color = g == 0
        ? Colors.transparent
        : score >= 0.55
        ? LichessColors.green.withValues(alpha: 0.25 + (score - 0.5).clamp(0, 0.5))
        : score <= 0.45
        ? LichessColors.red.withValues(alpha: 0.25 + (0.5 - score).clamp(0, 0.5))
        : Colors.grey.withValues(alpha: 0.25);

    return Container(
      margin: const EdgeInsets.all(2),
      height: 28,
      alignment: .center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.black12),
      ),
      child: g == 0
          ? const Text('—', style: TextStyle(fontSize: 9, color: Colors.grey))
          : Text(
              '$g · ${(score * 100).round()}%',
              style: const TextStyle(fontSize: 9, fontWeight: .w600),
            ),
    );
  }
}
