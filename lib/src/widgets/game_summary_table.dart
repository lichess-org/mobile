import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_chart_data.dart';
import 'package:lichess_mobile/src/model/analysis/summary_review_controller.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/user/user_or_profile_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// A reusable table displaying game summary with player names, result, and analysis statistics.
///
/// Shows player names, game result, accuracy, **Good Moves**, inaccuracies, mistakes, blunders,
/// and ACPL in a formatted table layout. When [metrics] and [onTapSummaryCategory] are provided,
/// tapping a player's Good Moves / Inaccuracies / Mistakes / Blunders count cycles through those
/// moves on the board with arrows.
class const GameSummaryTable({
  /// PGN headers containing player names, titles, and result
  required final IMap<String, String> pgnHeaders,

  /// White and Black player's analysis summary, or null before server analysis completes
  required final PlayersAnalysis? playersAnalysis,

  /// Optional computed chart metrics providing Good Moves counts and clickable review moves
  final AnalysisChartMetrics? metrics,

  /// Current active review selection (for row highlighting and `k/N` indicator)
  final SummaryReviewState? reviewState,

  /// Callback invoked when the user taps a player's move category count
  final void Function(Side side, SummaryMoveCategory category, IList<SummaryReviewMove> moves)?
  onTapSummaryCategory,

  /// White player's lichess user, when known
  final LightUser? whiteUser,

  /// Black player's lichess user, when known
  final LightUser? blackUser,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = pgnHeaders.get('Result') ?? '';

    final effectiveAnalysis = playersAnalysis ?? metrics?.localPlayersAnalysis;
    final isLocalAnalysis = playersAnalysis == null && metrics?.localPlayersAnalysis != null;
    final localEvalDepth = metrics?.localEvalDepth;
    final whiteAnalysis = effectiveAnalysis?.white;
    final blackAnalysis = effectiveAnalysis?.black;

    final bool usingCustomBackground = ref.watch(
      generalPreferencesProvider.select(
        (prefs) => prefs.backgroundImage != null || prefs.backgroundColor != null,
      ),
    );

    Color? errorCountColor(int count, Color color) {
      if (count == 0) return textShade(context, Styles.subtitleOpacity);
      return usingCustomBackground ? null : color;
    }

    final whiteGoodCount = metrics?.whiteGoodMoves.length;
    final blackGoodCount = metrics?.blackGoodMoves.length;

    final interactiveRows =
        <(SummaryMoveCategory category, int whiteCount, String label, int blackCount, Color color)>[
          if (whiteGoodCount != null && blackGoodCount != null)
            (.goodMoves, whiteGoodCount, 'Good Moves', blackGoodCount, LichessColors.green),
          if (whiteAnalysis != null && blackAnalysis != null) ...[
            (
              .inaccuracies,
              whiteAnalysis.inaccuracies,
              context.l10n.numberInaccuracies(2).replaceAll('2', '').trim(),
              blackAnalysis.inaccuracies,
              LichessColors.inaccuracy,
            ),
            (
              .mistakes,
              whiteAnalysis.mistakes,
              context.l10n.numberMistakes(2).replaceAll('2', '').trim(),
              blackAnalysis.mistakes,
              LichessColors.mistake,
            ),
            (
              .blunders,
              whiteAnalysis.blunders,
              context.l10n.numberBlunders(2).replaceAll('2', '').trim(),
              blackAnalysis.blunders,
              LichessColors.blunder,
            ),
          ],
        ];

    return Center(
      child: SizedBox(
        width: math.min(MediaQuery.widthOf(context), 500),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            mainAxisSize: .min,
            children: [
              if (isLocalAnalysis)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6.0),
                  child: Row(
                    mainAxisSize: .min,
                    children: [
                      Icon(
                        Icons.memory_rounded,
                        size: 14,
                        color: textShade(context, Styles.subtitleOpacity),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        localEvalDepth != null ? 'Local · d$localEvalDepth' : 'Local analysis',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: .w600,
                          color: textShade(context, Styles.subtitleOpacity),
                        ),
                      ),
                    ],
                  ),
                ),
              Table(
                defaultVerticalAlignment: .middle,
                columnWidths: const {
                  0: FlexColumnWidth(1),
                  1: FlexColumnWidth(1.2),
                  2: FlexColumnWidth(1),
                },
                children: [
                  TableRow(
                    decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: Colors.grey)),
                    ),
                    children: [
                      _SummaryPlayerName(.white, pgnHeaders, whiteUser),
                      Center(
                        child: Text(result, style: const TextStyle(fontWeight: .bold)),
                      ),
                      _SummaryPlayerName(.black, pgnHeaders, blackUser),
                    ],
                  ),
                  if (whiteAnalysis?.accuracy != null && blackAnalysis?.accuracy != null)
                    TableRow(
                      children: [
                        _SummaryNumber('${whiteAnalysis!.accuracy}%'),
                        Center(
                          heightFactor: 1.8,
                          child: InkWell(
                            onTap: () {
                              launchUrl(Uri.parse('https://lichess.org/page/accuracy'));
                            },
                            child: Text.rich(
                              TextSpan(
                                text: context.l10n.accuracy,
                                children: [
                                  WidgetSpan(
                                    alignment: .middle,
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 4.0),
                                      child: Icon(
                                        Icons.info_outline,
                                        size: 16,
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              softWrap: true,
                            ),
                          ),
                        ),
                        _SummaryNumber('${blackAnalysis!.accuracy}%'),
                      ],
                    ),
                  for (final (whiteText, whiteTextColor, label, blackText, blackTextColor) in [
                    if (whiteAnalysis?.phases?.opening != null &&
                        blackAnalysis?.phases?.opening != null)
                      (
                        '${whiteAnalysis!.phases!.opening}%',
                        _accuracyColor(whiteAnalysis.phases!.opening!, context),
                        context.l10n.opening,
                        '${blackAnalysis!.phases!.opening}%',
                        _accuracyColor(blackAnalysis.phases!.opening!, context),
                      ),
                    if (whiteAnalysis?.phases?.middlegame != null &&
                        blackAnalysis?.phases?.middlegame != null)
                      (
                        '${whiteAnalysis!.phases!.middlegame}%',
                        _accuracyColor(whiteAnalysis.phases!.middlegame!, context),
                        context.l10n.middlegame,
                        '${blackAnalysis!.phases!.middlegame}%',
                        _accuracyColor(blackAnalysis.phases!.middlegame!, context),
                      ),
                    if (whiteAnalysis?.phases?.endgame != null &&
                        blackAnalysis?.phases?.endgame != null)
                      (
                        '${whiteAnalysis!.phases!.endgame}%',
                        _accuracyColor(whiteAnalysis.phases!.endgame!, context),
                        context.l10n.endgame,
                        '${blackAnalysis!.phases!.endgame}%',
                        _accuracyColor(blackAnalysis.phases!.endgame!, context),
                      ),
                  ])
                    TableRow(
                      children: [
                        _SummaryNumber(
                          whiteText,
                          color: usingCustomBackground ? null : whiteTextColor,
                        ),
                        Center(heightFactor: 1.2, child: Text(label, softWrap: true)),
                        _SummaryNumber(
                          blackText,
                          color: usingCustomBackground ? null : blackTextColor,
                        ),
                      ],
                    ),
                  for (final (category, whiteCount, label, blackCount, color) in interactiveRows)
                    TableRow(
                      children: [
                        _InteractiveSummaryCount(
                          count: whiteCount,
                          color: errorCountColor(whiteCount, color),
                          accentColor: color,
                          isActive: reviewState?.isActive(.white, category) == true,
                          progressLabel: reviewState?.progressLabel(
                            .white,
                            category,
                            metrics?.movesFor(.white, category).length ?? 0,
                          ),
                          onTap:
                              onTapSummaryCategory != null &&
                                  metrics != null &&
                                  metrics!.movesFor(.white, category).isNotEmpty
                              ? () => onTapSummaryCategory!(
                                  .white,
                                  category,
                                  metrics!.movesFor(.white, category),
                                )
                              : null,
                        ),
                        Center(
                          heightFactor: 1.3,
                          child: Text(
                            label,
                            softWrap: true,
                            style: category == .goodMoves
                                ? TextStyle(
                                    color: usingCustomBackground ? null : LichessColors.green,
                                    fontWeight: .w600,
                                  )
                                : null,
                          ),
                        ),
                        _InteractiveSummaryCount(
                          count: blackCount,
                          color: errorCountColor(blackCount, color),
                          accentColor: color,
                          isActive: reviewState?.isActive(.black, category) == true,
                          progressLabel: reviewState?.progressLabel(
                            .black,
                            category,
                            metrics?.movesFor(.black, category).length ?? 0,
                          ),
                          onTap:
                              onTapSummaryCategory != null &&
                                  metrics != null &&
                                  metrics!.movesFor(.black, category).isNotEmpty
                              ? () => onTapSummaryCategory!(
                                  .black,
                                  category,
                                  metrics!.movesFor(.black, category),
                                )
                              : null,
                        ),
                      ],
                    ),
                  if (whiteAnalysis?.acpl != null && blackAnalysis?.acpl != null)
                    TableRow(
                      children: [
                        _SummaryNumber(whiteAnalysis!.acpl.toString()),
                        Center(
                          heightFactor: 1.5,
                          child: Text(
                            context.l10n.averageCentipawnLoss,
                            softWrap: true,
                            textAlign: .center,
                          ),
                        ),
                        _SummaryNumber(blackAnalysis!.acpl.toString()),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _InteractiveSummaryCount({
  required final int count,
  required final Color? color,
  required final Color accentColor,
  required final bool isActive,
  required final String? progressLabel,
  required final VoidCallback? onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final child = Container(
      margin: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 6.0),
      padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 8.0),
      decoration: BoxDecoration(
        color: isActive ? accentColor.withValues(alpha: 0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: isActive ? Border.all(color: accentColor, width: 1.2) : null,
      ),
      child: Row(
        mainAxisSize: .min,
        mainAxisAlignment: .center,
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              color: color,
              fontWeight: isActive || onTap != null ? .w700 : .w400,
              decoration: onTap != null ? .underline : .none,
              decorationColor: color?.withValues(alpha: 0.55),
            ),
          ),
          if (progressLabel case final label?) ...[
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(fontSize: 11, fontWeight: .w600, color: accentColor),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) {
      return Center(child: child);
    }

    return Center(
      child: InkWell(borderRadius: BorderRadius.circular(6), onTap: onTap, child: child),
    );
  }
}

class const _SummaryNumber(final String data, {final Color? color}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(data, softWrap: true, style: TextStyle(color: color)),
    );
  }
}

class const _SummaryPlayerName(
  final Side side,
  final IMap<String, String> pgnHeaders,
  final LightUser? user,
) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final playerTitle = side == .white
        ? pgnHeaders.get('WhiteTitle')
        : pgnHeaders.get('BlackTitle');
    final playerName = side == .white
        ? pgnHeaders.get('White') ?? context.l10n.white
        : pgnHeaders.get('Black') ?? context.l10n.black;

    final brightness = Theme.of(context).brightness;

    final nameText = Text.rich(
      TextSpan(
        children: [
          if (playerTitle != null)
            TextSpan(
              text: '$playerTitle ',
              style: TextStyle(
                fontWeight: .bold,
                color: playerTitle == 'BOT'
                    ? context.lichessColors.fancy
                    : context.lichessColors.brag,
              ),
            ),
          TextSpan(
            text: playerName,
            style: const TextStyle(fontWeight: .bold),
          ),
        ],
      ),
      textAlign: .center,
      softWrap: true,
    );

    return TableCell(
      verticalAlignment: .top,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Column(
            children: [
              Icon(
                side == .white
                    ? brightness == .light
                          ? CupertinoIcons.circle
                          : CupertinoIcons.circle_filled
                    : brightness == .light
                    ? CupertinoIcons.circle_filled
                    : CupertinoIcons.circle,
                size: 14,
              ),
              if (user != null)
                GestureDetector(
                  onTap: () => Navigator.of(context).push(UserOrProfileScreen.buildRoute(user!)),
                  child: nameText,
                )
              else
                nameText,
            ],
          ),
        ),
      ),
    );
  }
}

Color _accuracyColor(int accuracy, BuildContext context) {
  if (accuracy >= 85) {
    return LichessColors.green;
  }
  if (accuracy >= 70) {
    return LichessColors.inaccuracy;
  }

  if (accuracy >= 55) {
    return LichessColors.mistake;
  }
  return LichessColors.blunder;
}
