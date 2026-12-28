import 'package:fl_chart/fl_chart.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_controller.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_widgets.dart';
import 'package:material_ui/material_ui.dart';

class const TutorOverviewTab({
  required final TutorState state,
  required final VoidCallback onRunUpdate,
  required final VoidCallback onOpenConfig,
  required final VoidCallback onOpenScan,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ins = state.insights;
    final report = state.coachReport;
    final diff = state.snapshotDiff;

    if (ins.totalGames == 0) {
      return const Center(child: Text('No games match the active filters.'));
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        if (diff != null) _SnapshotDiffBanner(diff: diff),
        if (ins.unanalyzedStandardGames > 0 && !state.isScanning)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Card(
              color: LichessColors.primary.withValues(alpha: 0.12),
              child: ListTile(
                leading: const Icon(Icons.memory_rounded, color: LichessColors.primary),
                title: Text(
                  '${ins.unanalyzedStandardGames} games need engine evals',
                  style: const TextStyle(fontSize: 13, fontWeight: .w600),
                ),
                subtitle: const Text(
                  'Run optional local Stockfish scan to unlock accuracy, phases & mistake drills.',
                  style: TextStyle(fontSize: 11),
                ),
                trailing: TextButton(onPressed: onOpenScan, child: const Text('Scan')),
              ),
            ),
          ),
        TutorSectionTitle(
          title: 'Performance snapshot',
          trailing: state.currentSnapshot != null
              ? 'Updated ${_relativeAge(state.currentSnapshot!.updatedAtMs)}'
              : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TutorKpiCard(
                      label: 'Score rate',
                      value: '${(ins.scoreRate * 100).toStringAsFixed(1)}%',
                      subtitle: '${ins.wins}W · ${ins.draws}D · ${ins.losses}L',
                      icon: Icons.emoji_events_outlined,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TutorKpiCard(
                      label: 'Accuracy',
                      value: ins.avgAccuracy != null
                          ? '${ins.avgAccuracy!.toStringAsFixed(1)}%'
                          : '—',
                      subtitle: ins.avgAcpl != null
                          ? '${ins.avgAcpl!.toStringAsFixed(1)} ACPL'
                          : '${ins.analyzedGames} analyzed',
                      icon: Icons.track_changes_rounded,
                      valueColor: ins.avgAccuracy != null
                          ? (ins.avgAccuracy! >= 80
                                ? LichessColors.green
                                : ins.avgAccuracy! < 65
                                ? LichessColors.red
                                : null)
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TutorKpiCard(
                      label: 'Perf rating',
                      value: ins.perfRating?.toString() ?? '—',
                      subtitle: ins.ratingDelta == 0
                          ? 'Flat trend'
                          : '${ins.ratingDelta > 0 ? "+" : ""}${ins.ratingDelta} rating Δ',
                      valueColor: ins.ratingDelta > 0
                          ? LichessColors.green
                          : ins.ratingDelta < 0
                          ? LichessColors.red
                          : null,
                      icon: Icons.trending_up_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TutorKpiCard(
                      label: 'Blunders / game',
                      value: ins.analyzedGames > 0
                          ? ins.blunderRatePerGame.toStringAsFixed(2)
                          : '—',
                      subtitle: '${ins.mistakes} mist. · ${ins.goodMoves} good',
                      icon: Icons.warning_amber_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TutorWdlBar(wins: ins.wins, draws: ins.draws, losses: ins.losses, height: 10),
            ],
          ),
        ),
        if (report != null) ...[
          const TutorSectionTitle(title: 'Playstyle & archetype'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _ArchetypeRadarCard(archetype: report.archetype),
          ),
        ],
        const TutorSectionTitle(title: 'Quick actions'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                icon: const Icon(Icons.sync_rounded, size: 18),
                label: const Text('Update new games'),
                onPressed: state.isFetching ? null : onRunUpdate,
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Full rerun'),
                onPressed: state.isFetching ? null : onOpenConfig,
              ),
              if (ins.unanalyzedStandardGames > 0)
                OutlinedButton.icon(
                  icon: const Icon(Icons.memory_rounded, size: 18),
                  label: const Text('Local SF scan'),
                  onPressed: state.isScanning ? null : onOpenScan,
                ),
            ],
          ),
        ),
      ],
    );
  }

  String _relativeAge(int epochMs) {
    final diff = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(epochMs));
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class const _ArchetypeRadarCard({required final TutorArchetype archetype}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.of(context);
    final values = [
      archetype.opening,
      archetype.tactical,
      archetype.positional,
      archetype.endgame,
      archetype.timeManagement,
      archetype.resilience,
    ];
    const labels = ['Opening', 'Tactical', 'Positional', 'Endgame', 'Clock', 'Resilience'];

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome_rounded, color: LichessColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(archetype.name, style: const TextStyle(fontSize: 17, fontWeight: .w700)),
                      Text(
                        archetype.tagline,
                        style: TextStyle(
                          fontSize: 12,
                          color: textShade(context, Styles.subtitleOpacity),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(archetype.description, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: RadarChart(
                RadarChartData(
                  radarShape: RadarShape.polygon,
                  tickCount: 3,
                  ticksTextStyle: const TextStyle(fontSize: 0, color: Colors.transparent),
                  tickBorderData: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.4)),
                  gridBorderData: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
                  radarBorderData: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
                  titleTextStyle: TextStyle(
                    fontSize: 11,
                    fontWeight: .w600,
                    color: scheme.onSurface,
                  ),
                  getTitle: (index, _) =>
                      RadarChartTitle(text: '${labels[index]}\n${values[index].round()}'),
                  dataSets: [
                    RadarDataSet(
                      fillColor: LichessColors.primary.withValues(alpha: 0.25),
                      borderColor: LichessColors.primary,
                      borderWidth: 2,
                      entryRadius: 3,
                      dataEntries: [for (final v in values) RadarEntry(value: v)],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _SnapshotDiffBanner({required final TutorSnapshotDiff diff}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final accDelta = diff.accuracyDelta;
    final scoreDeltaPct = diff.winRateDelta * 100;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Card(
        margin: EdgeInsets.zero,
        color: LichessColors.green.withValues(alpha: 0.10),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Row(
                children: [
                  const Icon(Icons.compare_arrows_rounded, size: 18, color: LichessColors.green),
                  const SizedBox(width: 6),
                  const Text(
                    'Changes since previous run',
                    style: TextStyle(fontSize: 13, fontWeight: .w700),
                  ),
                  const Spacer(),
                  Text(
                    '${diff.gameDelta >= 0 ? "+" : ""}${diff.gameDelta} games',
                    style: const TextStyle(fontSize: 11, fontWeight: .w600),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(
                    'Win rate: ${scoreDeltaPct >= 0 ? "+" : ""}${scoreDeltaPct.toStringAsFixed(1)}%',
                    style: const TextStyle(fontSize: 12),
                  ),
                  if (accDelta != null)
                    Text(
                      'Accuracy: ${accDelta >= 0 ? "+" : ""}${accDelta.toStringAsFixed(1)}%',
                      style: const TextStyle(fontSize: 12),
                    ),
                  Text(
                    'Blunders/g: ${diff.blunderRateDelta >= 0 ? "+" : ""}'
                    '${diff.blunderRateDelta.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
              if (diff.improvedOpenings.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Improved: ${diff.improvedOpenings.map((o) => "${o.opening} (+${(o.delta * 100).round()}%)").join(", ")}',
                  style: const TextStyle(fontSize: 11, color: LichessColors.green),
                ),
              ],
              if (diff.slippedOpenings.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  'Slipped: ${diff.slippedOpenings.map((o) => "${o.opening} (${(o.delta * 100).round()}%)").join(", ")}',
                  style: const TextStyle(fontSize: 11, color: LichessColors.red),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
