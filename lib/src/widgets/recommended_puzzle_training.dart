import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_chart_data.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_angle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_opening.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_providers.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Opens Lichess puzzles matching [openingName] (exact variation first, then parent opening family),
/// falling back to general Opening puzzles ([PuzzleThemeKey.opening]) when no specific match exists.
Future<void> openOpeningPuzzles(BuildContext context, WidgetRef ref, String? openingName) async {
  PuzzleAngle angle = const PuzzleTheme(PuzzleThemeKey.opening);
  final name = openingName?.trim();
  if (name != null && name.isNotEmpty) {
    try {
      final families = await ref.read(puzzleOpeningsProvider(PuzzleOpeningSort.popular).future);
      final matched = matchRecommendedPuzzleOpening(openingName: name, families: families);
      if (matched != null) {
        angle = PuzzleOpening(matched.key);
      }
    } catch (_) {
      // Fall back to general Opening puzzles if the openings catalog cannot be loaded.
    }
  }
  if (!context.mounted) return;
  await Navigator.of(context).pushHidingTabBar(PuzzleScreen.buildRoute(angle: angle));
}

/// Displays a tappable "Recommended puzzle training {name}" banner matching the game's opening
/// against Lichess's puzzle openings list.
///
/// Matches the exact variation name first, then the parent opening family (before `:`).
/// Renders nothing when there is no match or the openings list cannot be loaded.
class const RecommendedPuzzleTraining({required final String? openingName, super.key})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = openingName?.trim();
    if (name == null || name.isEmpty) {
      return const SizedBox.shrink();
    }

    final openingsAsync = ref.watch(puzzleOpeningsProvider(PuzzleOpeningSort.popular));
    final matched = switch (openingsAsync) {
      AsyncData(:final value) => matchRecommendedPuzzleOpening(openingName: name, families: value),
      _ => null,
    };

    if (matched == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 20.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: InkWell(
            borderRadius: BorderRadius.circular(8.0),
            onTap: () {
              Navigator.of(context)
                  .pushHidingTabBar(PuzzleScreen.buildRoute(angle: PuzzleOpening(matched.key)));
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
              child: Row(
                mainAxisSize: .min,
                children: [
                  const Icon(Icons.track_changes_rounded, size: 32, color: LichessColors.primary),
                  const SizedBox(width: 12.0),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: .start,
                      mainAxisSize: .min,
                      children: [
                        Text(
                          'Recommended puzzle training',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: .w600,
                            color: LichessColors.primary.shade300,
                          ),
                        ),
                        Text(
                          matched.name,
                          style: TextStyle(fontSize: 14, color: LichessColors.primary.shade200),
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
