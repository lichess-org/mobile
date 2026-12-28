import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_repository.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/view/tutor/profile_tutor_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Compact entry & cached preview card shown on both `UserScreen` and `ProfileScreen`.
class const TutorProfileEntryCard({
  required final UserId userId,
  required final String username,
  required final bool isMe,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(tutorSnapshotSummaryProvider(userId));
    final summary = summaryAsync.value;

    final subtitle = summary != null
        ? '${summary.archetypeName} · ${summary.gameCount} games · '
              '${(summary.winRate * 100).toStringAsFixed(0)}% W'
              '${summary.avgAccuracy != null ? " · ${summary.avgAccuracy!.toStringAsFixed(1)}% acc" : ""}'
        : (isMe
              ? 'Analyze your openings, pieces, phases, clocks & mistakes locally'
              : "Create a local tutor & scouting report from $username's games");

    return Card(
      margin: Styles.horizontalBodyPadding.add(Styles.sectionTopPadding),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: LichessColors.primary.withValues(alpha: 0.16),
          child: const Icon(Icons.psychology_rounded, color: LichessColors.primary),
        ),
        title: Row(
          children: [
            const Text('Tutor & Insights', style: TextStyle(fontWeight: .w700, fontSize: 15)),
            if (summary != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: LichessColors.green.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'CACHED',
                  style: TextStyle(fontSize: 9, fontWeight: .w700, color: LichessColors.green),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(
          subtitle,
          maxLines: 2,
          overflow: .ellipsis,
          style: TextStyle(fontSize: 12, color: textShade(context, Styles.subtitleOpacity)),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.of(context)
              .pushHidingTabBar(ProfileTutorScreen.buildRoute(userId: userId, username: username));
        },
      ),
    );
  }
}
