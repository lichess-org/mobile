import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_chart_data.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_models.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_repository.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_angle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_opening.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_providers.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_screen.dart';
import 'package:lichess_mobile/src/view/tutor/tutor_widgets.dart';
import 'package:material_ui/material_ui.dart';

/// Dual-view Openings tab:
/// 1. Interactive mini-board move-tree explorer (White / Black).
/// 2. Expandable ECO Family -> Exact Variation table with one-tap Trainer & Puzzle links.
class const TutorOpeningsTab({required final TutorAggregatedInsights insights, super.key})
    extends ConsumerStatefulWidget {
  @override
  ConsumerState<TutorOpeningsTab> createState() => _TutorOpeningsTabState();
}

class _TutorOpeningsTabState() extends ConsumerState<TutorOpeningsTab> {
  Side _treeSide = Side.white;
  final List<TutorOpeningTreeNode> _path = [];

  @override
  Widget build(BuildContext context) {
    final boardPrefs = ref.watch(boardPreferencesProvider);
    final root = _treeSide == Side.white ? widget.insights.whiteTree : widget.insights.blackTree;
    final activeNode = _path.isEmpty ? root : _path.last;

    Position boardPos = Chess.initial;
    Move? lastMove;
    for (final node in _path) {
      final move = Move.parse(node.uci);
      if (move != null && boardPos.isLegal(move)) {
        boardPos = boardPos.playUnchecked(move);
        lastMove = move;
      }
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        TutorSectionTitle(
          title: 'Interactive opening move tree',
          trailingWidget: SegmentedButton<Side>(
            segments: const [
              ButtonSegment(value: Side.white, label: Text('White')),
              ButtonSegment(value: Side.black, label: Text('Black')),
            ],
            selected: {_treeSide},
            style: const ButtonStyle(visualDensity: .compact),
            onSelectionChanged: (s) => setState(() {
              _treeSide = s.first;
              _path.clear();
            }),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  Row(
                    crossAxisAlignment: .start,
                    children: [
                      SizedBox(
                        width: 132,
                        height: 132,
                        child: StaticChessboard(
                          size: 132,
                          fen: boardPos.fen,
                          orientation: _treeSide,
                          lastMove: lastMove,
                          settings: StaticChessboardSettings.fromBoardSettings(
                            boardPrefs
                                .toBoardSettings(
                                  Variant.standard,
                                  appBrightness: Theme.of(context).brightness,
                                )
                                .copyWith(enableCoordinates: false),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: .start,
                          children: [
                            Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: [
                                ActionChip(
                                  label: const Text('Start', style: TextStyle(fontSize: 11)),
                                  visualDensity: .compact,
                                  onPressed: _path.isEmpty ? null : () => setState(_path.clear),
                                ),
                                for (int i = 0; i < _path.length; i++)
                                  ActionChip(
                                    label: Text(
                                      '${i.isEven ? "${(i ~/ 2) + 1}." : ""}${_path[i].san}',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    visualDensity: .compact,
                                    onPressed: () =>
                                        setState(() => _path.removeRange(i + 1, _path.length)),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${activeNode.games} games · ${(activeNode.scoreRate * 100).toStringAsFixed(0)}% score'
                              '${activeNode.avgAccuracy != null ? ' · ${activeNode.avgAccuracy!.toStringAsFixed(1)}% acc' : ''}',
                              style: const TextStyle(fontSize: 12, fontWeight: .w600),
                            ),
                            const SizedBox(height: 6),
                            TutorWdlBar(
                              wins: activeNode.wins,
                              draws: activeNode.draws,
                              losses: activeNode.losses,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (activeNode.children.isEmpty)
                    const Text(
                      'No deeper tracked moves from this position.',
                      style: TextStyle(fontSize: 12),
                    )
                  else
                    for (final child in activeNode.children.take(6))
                      InkWell(
                        onTap: () => setState(() => _path.add(child)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 58,
                                child: Text(
                                  child.san,
                                  style: const TextStyle(fontWeight: .w700, fontSize: 13),
                                ),
                              ),
                              SizedBox(
                                width: 40,
                                child: Text(
                                  '${child.games}g',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: textShade(context, Styles.subtitleOpacity),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: TutorWdlBar(
                                  wins: child.wins,
                                  draws: child.draws,
                                  losses: child.losses,
                                ),
                              ),
                              SizedBox(
                                width: 46,
                                child: Text(
                                  '${(child.scoreRate * 100).toStringAsFixed(0)}%',
                                  textAlign: .right,
                                  style: const TextStyle(fontSize: 12, fontWeight: .w600),
                                ),
                              ),
                              SizedBox(
                                width: 46,
                                child: Text(
                                  child.avgAccuracy != null
                                      ? '${child.avgAccuracy!.toStringAsFixed(0)}%'
                                      : '—',
                                  textAlign: .right,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: textShade(context, Styles.subtitleOpacity),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
        TutorSectionTitle(
          title: 'ECO families & variations',
          trailing: '${widget.insights.openingFamilies.length} families',
        ),
        if (widget.insights.openingFamilies.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No Standard opening data in the filtered games.')),
          )
        else
          for (final family in widget.insights.openingFamilies)
            _OpeningFamilyTile(
              family: family,
              onTrainOpening: (name) => _launchOpeningTrainer(context, ref, name),
              onOpenPuzzles: (name) => _launchOpeningPuzzles(context, ref, name),
            ),
      ],
    );
  }

  void _launchOpeningTrainer(BuildContext context, WidgetRef ref, String openingName) {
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

  void _launchOpeningPuzzles(BuildContext context, WidgetRef ref, String openingName) {
    final openingsAsync = ref.read(puzzleOpeningsProvider(PuzzleOpeningSort.popular));
    final matched = switch (openingsAsync) {
      AsyncData(:final value) => matchRecommendedPuzzleOpening(
        openingName: openingName,
        families: value,
      ),
      _ => null,
    };
    if (matched == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('No puzzle pack matched "$openingName".')));
      return;
    }
    Navigator.of(context)
        .pushHidingTabBar(PuzzleScreen.buildRoute(angle: PuzzleOpening(matched.key)));
  }
}

class const _OpeningFamilyTile({
  required final TutorOpeningFamilyStats family,
  required final void Function(String name) onTrainOpening,
  required final void Function(String name) onOpenPuzzles,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = family.summary;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        title: Row(
          children: [
            if (s.eco != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: ColorScheme.of(context).secondaryContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(s.eco!, style: const TextStyle(fontSize: 10, fontWeight: .w700)),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                s.name,
                maxLines: 1,
                overflow: .ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: .w600),
              ),
            ),
            Text(
              '${s.games}g',
              style: TextStyle(fontSize: 12, color: textShade(context, Styles.subtitleOpacity)),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              TutorWdlBar(wins: s.wins, draws: s.draws, losses: s.losses, height: 6),
              const SizedBox(height: 4),
              Text(
                '${(s.scoreRate * 100).toStringAsFixed(0)}% score · '
                '${s.avgAccuracy != null ? "${s.avgAccuracy!.toStringAsFixed(1)}% acc · " : ""}'
                'Perf ${s.perfRating ?? "—"} · '
                'W:${s.whiteGames} B:${s.blackGames}',
                style: TextStyle(fontSize: 11, color: textShade(context, Styles.subtitleOpacity)),
              ),
            ],
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.school_outlined, size: 16),
                  label: const Text('Train line'),
                  onPressed: () => onTrainOpening(s.name),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.track_changes_rounded, size: 16),
                  label: const Text('Puzzles'),
                  onPressed: () => onOpenPuzzles(s.name),
                ),
              ],
            ),
          ),
          for (final v in family.variations)
            ListTile(
              dense: true,
              title: Text(
                v.name,
                maxLines: 1,
                overflow: .ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
              subtitle: Text(
                '${v.games}g · ${(v.scoreRate * 100).toStringAsFixed(0)}% score · '
                '${v.avgAccuracy != null ? "${v.avgAccuracy!.toStringAsFixed(1)}% acc · " : ""}'
                '${v.blunderRatePerGame.toStringAsFixed(1)} bl/g',
                style: const TextStyle(fontSize: 11),
              ),
              trailing: IconButton(
                tooltip: 'Train this variation',
                icon: const Icon(Icons.school_outlined, size: 18, color: LichessColors.green),
                onPressed: () => onTrainOpening(v.name),
              ),
            ),
        ],
      ),
    );
  }
}
