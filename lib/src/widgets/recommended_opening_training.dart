import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_models.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_repository.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Displays a tappable "Train this opening" banner matching the game's opening name against the
/// bundled ECO database (`assets/chess_openings.db`).
///
/// Renders nothing when there is no match or the database has not loaded yet.
class const RecommendedOpeningTraining({required final String? openingName, super.key})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = openingName?.trim();
    if (name == null || name.isEmpty) {
      return const SizedBox.shrink();
    }

    final linesAsync = ref.watch(allOpeningLinesProvider);
    final matched = switch (linesAsync) {
      AsyncData(:final value) => matchOpeningLine(lines: value, openingName: name),
      _ => null,
    };

    if (matched == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 20.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: InkWell(
            borderRadius: BorderRadius.circular(8.0),
            onTap: () {
              Navigator.of(context).pushHidingTabBar(
                AnalysisScreen.buildOpeningTrainerRoute(
                  OpeningTrainerArgs(line: matched, side: matched.suggestedSide),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
              child: Row(
                mainAxisSize: .min,
                children: [
                  const Icon(Icons.school_outlined, size: 30, color: LichessColors.green),
                  const SizedBox(width: 12.0),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: .start,
                      mainAxisSize: .min,
                      children: [
                        Text(
                          'Train this opening',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: .w600,
                            color: LichessColors.green.shade300,
                          ),
                        ),
                        Text(
                          '${matched.eco} ${matched.name}',
                          style: TextStyle(fontSize: 14, color: LichessColors.green.shade200),
                          overflow: .ellipsis,
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
