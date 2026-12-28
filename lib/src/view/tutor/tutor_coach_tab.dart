import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_models.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_repository.dart';
import 'package:lichess_mobile/src/model/tutor/mistake_drill_controller.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_controller.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/tutor/mistake_drill_screen.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_widgets.dart';
import 'package:material_ui/material_ui.dart';

class const TutorCoachTab({
  required final UserId userId,
  required final String username,
  required final TutorState state,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ins = state.insights;
    final report = state.coachReport;
    if (report == null) {
      return const Center(child: Text('Run an analysis to generate coaching insights.'));
    }

    final masteredCount = ins.mistakeBank
        .where((m) => state.mistakeProgress[m.id]?.mastered == true)
        .length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        const TutorSectionTitle(title: 'Coaching summary'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(report.summaryProse, style: const TextStyle(fontSize: 13, height: 1.4)),
            ),
          ),
        ),
        if (!state.isMe && (ins.h2hWins + ins.h2hDraws + ins.h2hLosses) > 0) ...[
          const TutorSectionTitle(title: 'Head-to-head vs you'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      '$username: ${ins.h2hWins}W · ${ins.h2hDraws}D · ${ins.h2hLosses}L against you',
                      style: const TextStyle(fontWeight: .w700),
                    ),
                    const SizedBox(height: 6),
                    TutorWdlBar(wins: ins.h2hWins, draws: ins.h2hDraws, losses: ins.h2hLosses),
                  ],
                ),
              ),
            ),
          ),
        ],
        const TutorSectionTitle(title: 'Personalized study plan'),
        for (final item in report.studyPlan)
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: ListTile(
              leading: Icon(
                item.isStrength ? Icons.star_rounded : Icons.flag_rounded,
                color: item.isStrength ? LichessColors.green : Colors.orange,
              ),
              title: Text(item.title, style: const TextStyle(fontSize: 14, fontWeight: .w600)),
              subtitle: Text(item.detail, style: const TextStyle(fontSize: 12)),
              trailing: item.openDrillQueue
                  ? FilledButton.tonal(
                      onPressed: () => _openDrill(context, 0),
                      child: const Text('Drill'),
                    )
                  : item.actionOpeningName != null
                  ? IconButton(
                      tooltip: 'Train opening',
                      icon: const Icon(Icons.school_outlined, color: LichessColors.green),
                      onPressed: () => _launchOpening(context, ref, item.actionOpeningName!),
                    )
                  : null,
            ),
          ),
        if (report.prepLines.isNotEmpty) ...[
          const TutorSectionTitle(title: 'Opponent prep / anti-repertoire'),
          for (final line in report.prepLines)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: ListTile(
                leading: Chip(
                  label: Text(
                    line.opponentSide.name.toUpperCase(),
                    style: const TextStyle(fontSize: 10, fontWeight: .w700),
                  ),
                  visualDensity: .compact,
                ),
                title: Text(
                  line.openingName,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: .w600),
                ),
                subtitle: Text(
                  '${line.games}g · ${(line.opponentScoreRate * 100).toStringAsFixed(0)}% opp score\n'
                  '${line.recommendation}',
                  style: const TextStyle(fontSize: 11),
                ),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(Icons.school_outlined, color: LichessColors.primary),
                  onPressed: () => _launchOpening(context, ref, line.openingName),
                ),
              ),
            ),
        ],
        TutorSectionTitle(
          title: 'Mistake & blunder bank',
          trailingWidget: ins.mistakeBank.isNotEmpty
              ? TextButton.icon(
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text('Drill ($masteredCount/${ins.mistakeBank.length})'),
                  onPressed: () => _openDrill(context, 0),
                )
              : null,
        ),
        if (ins.mistakeBank.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'No analyzed mistake positions yet. Run a Local Stockfish Scan or analyze more games.',
              style: TextStyle(fontSize: 12),
            ),
          )
        else
          for (int i = 0; i < ins.mistakeBank.take(20).length; i++)
            Builder(
              builder: (_) {
                final m = ins.mistakeBank[i];
                final prog = state.mistakeProgress[m.id];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                  child: ListTile(
                    dense: true,
                    onTap: () => _openDrill(context, i),
                    leading: Icon(
                      prog?.mastered == true
                          ? Icons.check_circle_rounded
                          : m.severity == 'blunder'
                          ? Icons.cancel_outlined
                          : Icons.warning_amber_rounded,
                      color: prog?.mastered == true
                          ? LichessColors.green
                          : m.severity == 'blunder'
                          ? LichessColors.red
                          : Colors.orange,
                    ),
                    title: Text(
                      '${m.playedSan}  →  ${m.bestSan ?? "find best"} '
                      '(${m.phase.label}, ${m.pieceMoved.label})',
                      style: const TextStyle(fontSize: 13, fontWeight: .w600),
                    ),
                    subtitle: Text(
                      '${m.openingName ?? m.gameId} · -${(m.winChanceDrop * 100).toStringAsFixed(0)}% win chance'
                      '${m.isTimeTrouble ? " · time trouble" : ""}',
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: textShade(context, Styles.subtitleOpacity),
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                );
              },
            ),
        if (report.qaItems.isNotEmpty) ...[
          const TutorSectionTitle(title: 'Quick Q&A insights'),
          for (final qa in report.qaItems)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                title: Text(qa.question, style: const TextStyle(fontSize: 13, fontWeight: .w600)),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Align(
                      alignment: .centerLeft,
                      child: Text(qa.answer, style: const TextStyle(fontSize: 12, height: 1.4)),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  void _openDrill(BuildContext context, int startIndex) {
    Navigator.of(context).pushHidingTabBar(
      MistakeDrillScreen.buildRoute(
        MistakeDrillArgs(
          userId: userId,
          mistakes: state.insights.mistakeBank,
          initialIndex: startIndex,
        ),
      ),
    );
  }

  void _launchOpening(BuildContext context, WidgetRef ref, String openingName) {
    final linesAsync = ref.read(allOpeningLinesProvider);
    final matched = switch (linesAsync) {
      AsyncData(:final value) => matchOpeningLine(lines: value, openingName: openingName),
      _ => null,
    };
    if (matched == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No bundled trainer line found for "$openingName".')));
      return;
    }
    Navigator.of(context).pushHidingTabBar(
      AnalysisScreen.buildOpeningTrainerRoute(
        OpeningTrainerArgs(line: matched, side: matched.suggestedSide),
      ),
    );
  }
}
