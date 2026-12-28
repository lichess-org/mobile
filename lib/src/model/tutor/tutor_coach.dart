import 'dart:convert';

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';

/// Generates the full local rules-based coaching report (zero cloud AI).
TutorCoachReport buildTutorCoachReport({
  required String username,
  required TutorAggregatedInsights insights,
  required bool isMe,
}) {
  final archetype = _computeArchetype(insights);
  final studyPlan = _buildStudyPlan(insights, isMe: isMe);
  final qaItems = _buildQaItems(username, insights);
  final prepLines = isMe ? const IListConst<TutorPrepLine>([]) : _buildPrepLines(insights);
  final summaryProse = _buildSummaryProse(
    username: username,
    insights: insights,
    archetype: archetype,
    isMe: isMe,
  );
  return TutorCoachReport(
    archetype: archetype,
    summaryProse: summaryProse,
    studyPlan: studyPlan,
    qaItems: qaItems,
    prepLines: prepLines,
  );
}

/// Captures a compact snapshot summary for SQLite storage and rerun diffing.
TutorSnapshotSummary buildSnapshotSummary({
  required TutorAggregatedInsights insights,
  required String archetypeName,
  required int updatedAtMs,
}) {
  final openingWinRates = <String, double>{};
  final openingAccs = <String, double>{};
  for (final fam in insights.openingFamilies) {
    if (fam.summary.games >= 3) {
      openingWinRates[fam.summary.name] = fam.summary.scoreRate;
      if (fam.summary.avgAccuracy != null) {
        openingAccs[fam.summary.name] = fam.summary.avgAccuracy!;
      }
    }
  }
  final phaseAccs = <String, double>{};
  for (final p in insights.phases) {
    if (p.avgAccuracy != null) {
      phaseAccs[p.phase.name] = p.avgAccuracy!;
    }
  }
  return TutorSnapshotSummary(
    updatedAtMs: updatedAtMs,
    gameCount: insights.totalGames,
    analyzedGameCount: insights.analyzedGames,
    wins: insights.wins,
    draws: insights.draws,
    losses: insights.losses,
    avgAccuracy: insights.avgAccuracy,
    avgAcpl: insights.avgAcpl,
    blunderRatePerGame: insights.blunderRatePerGame,
    mistakeRatePerGame: insights.mistakeRatePerGame,
    openingWinRates: openingWinRates.lock,
    openingAccuracies: openingAccs.lock,
    phaseAccuracies: phaseAccs.lock,
    archetypeName: archetypeName,
  );
}

/// Compares `current` vs. `previous` cached snapshots to surface progress & regressions.
TutorSnapshotDiff diffTutorSnapshots({
  required TutorSnapshotSummary current,
  required TutorSnapshotSummary previous,
}) {
  final improved = <({String opening, double delta, double currentRate})>[];
  final slipped = <({String opening, double delta, double currentRate})>[];

  for (final entry in current.openingWinRates.entries) {
    final prevRate = previous.openingWinRates[entry.key];
    if (prevRate == null) continue;
    final delta = entry.value - prevRate;
    if (delta >= 0.05) {
      improved.add((opening: entry.key, delta: delta, currentRate: entry.value));
    } else if (delta <= -0.05) {
      slipped.add((opening: entry.key, delta: delta, currentRate: entry.value));
    }
  }
  improved.sort((a, b) => b.delta.compareTo(a.delta));
  slipped.sort((a, b) => a.delta.compareTo(b.delta));

  return TutorSnapshotDiff(
    gameDelta: current.gameCount - previous.gameCount,
    accuracyDelta: (current.avgAccuracy != null && previous.avgAccuracy != null)
        ? current.avgAccuracy! - previous.avgAccuracy!
        : null,
    acplDelta: (current.avgAcpl != null && previous.avgAcpl != null)
        ? current.avgAcpl! - previous.avgAcpl!
        : null,
    winRateDelta: current.winRate - previous.winRate,
    blunderRateDelta: current.blunderRatePerGame - previous.blunderRatePerGame,
    improvedOpenings: improved.take(4).toIList(),
    slippedOpenings: slipped.take(4).toIList(),
    previousUpdatedAtMs: previous.updatedAtMs,
  );
}

/// Renders a shareable Markdown coaching & insights report.
String exportTutorMarkdownReport({
  required String username,
  required TutorAggregatedInsights insights,
  required TutorCoachReport report,
}) {
  final buf = StringBuffer()
    ..writeln('# $username — Lichess Tutor & Insights Report')
    ..writeln()
    ..writeln('> **Archetype:** ${report.archetype.name} — ${report.archetype.tagline}')
    ..writeln()
    ..writeln(report.summaryProse)
    ..writeln()
    ..writeln('## Overview')
    ..writeln('- **Games:** ${insights.totalGames} (${insights.analyzedGames} analyzed)')
    ..writeln(
      '- **Record:** ${insights.wins}W / ${insights.draws}D / ${insights.losses}L '
      '(${(insights.scoreRate * 100).toStringAsFixed(1)}% score)',
    );
  if (insights.avgAccuracy != null) {
    buf.writeln('- **Avg Accuracy:** ${insights.avgAccuracy!.toStringAsFixed(1)}%');
  }
  if (insights.avgAcpl != null) {
    buf.writeln('- **Avg ACPL:** ${insights.avgAcpl!.toStringAsFixed(1)}');
  }
  if (insights.perfRating != null) {
    buf.writeln('- **Performance Rating:** ${insights.perfRating}');
  }
  buf
    ..writeln('- **Blunders / game:** ${insights.blunderRatePerGame.toStringAsFixed(2)}')
    ..writeln()
    ..writeln('## Top Openings');
  for (final fam in insights.openingFamilies.take(8)) {
    final s = fam.summary;
    final acc = s.avgAccuracy != null ? ' · ${s.avgAccuracy!.toStringAsFixed(1)}% acc' : '';
    buf.writeln(
      '- **${s.name}** (${s.games}g): ${(s.scoreRate * 100).toStringAsFixed(1)}% score$acc',
    );
  }
  buf
    ..writeln()
    ..writeln('## Piece Usage');
  for (final p in insights.pieces) {
    buf.writeln(
      '- **${p.piece.label}:** ${(p.moveShare * 100).toStringAsFixed(1)}% moves · '
      '${p.blunders} blunders · ${(p.survivalRate * 100).toStringAsFixed(0)}% survival',
    );
  }
  if (insights.phases.isNotEmpty) {
    buf
      ..writeln()
      ..writeln('## Game Phases');
    for (final ph in insights.phases) {
      final acc = ph.avgAccuracy != null ? '${ph.avgAccuracy!.toStringAsFixed(1)}% acc' : '—';
      final acpl = ph.avgAcpl != null ? '${ph.avgAcpl!.toStringAsFixed(1)} ACPL' : '—';
      buf.writeln('- **${ph.phase.label}:** $acc · $acpl · ${ph.blunders} blunders');
    }
  }
  buf
    ..writeln()
    ..writeln('## Study Plan');
  for (final item in report.studyPlan) {
    final tag = item.isStrength ? 'Strength' : 'Focus';
    buf.writeln('- **[$tag] ${item.title}** — ${item.detail}');
  }
  if (report.prepLines.isNotEmpty) {
    buf
      ..writeln()
      ..writeln('## Opponent Prep / Anti-Repertoire');
    for (final line in report.prepLines) {
      buf.writeln(
        '- **vs ${line.opponentSide.name.toUpperCase()} — ${line.openingName}** '
        '(${line.games}g, ${(line.opponentScoreRate * 100).toStringAsFixed(0)}%): '
        '${line.recommendation}',
      );
    }
  }
  return buf.toString();
}

/// Renders a raw structured JSON export of the current insights snapshot.
String exportTutorJsonReport({
  required String username,
  required TutorAggregatedInsights insights,
  required TutorCoachReport report,
}) {
  final payload = {
    'username': username,
    'generatedAt': DateTime.now().toIso8601String(),
    'archetype': {
      'name': report.archetype.name,
      'tagline': report.archetype.tagline,
      'tactical': report.archetype.tactical,
      'positional': report.archetype.positional,
      'endgame': report.archetype.endgame,
      'timeManagement': report.archetype.timeManagement,
      'opening': report.archetype.opening,
      'resilience': report.archetype.resilience,
    },
    'overview': {
      'totalGames': insights.totalGames,
      'analyzedGames': insights.analyzedGames,
      'wins': insights.wins,
      'draws': insights.draws,
      'losses': insights.losses,
      'avgAccuracy': insights.avgAccuracy,
      'avgAcpl': insights.avgAcpl,
      'perfRating': insights.perfRating,
      'blunderRatePerGame': insights.blunderRatePerGame,
      'mistakeRatePerGame': insights.mistakeRatePerGame,
    },
    'openings': insights.openingFamilies
        .map(
          (f) => {
            'name': f.summary.name,
            'eco': f.summary.eco,
            'games': f.summary.games,
            'scoreRate': f.summary.scoreRate,
            'avgAccuracy': f.summary.avgAccuracy,
            'avgAcpl': f.summary.avgAcpl,
            'perfRating': f.summary.perfRating,
          },
        )
        .toList(),
    'pieces': insights.pieces
        .map(
          (p) => {
            'piece': p.piece.name,
            'moves': p.moves,
            'moveShare': p.moveShare,
            'captures': p.captures,
            'blunders': p.blunders,
            'survivalRate': p.survivalRate,
          },
        )
        .toList(),
    'phases': insights.phases
        .map(
          (p) => {
            'phase': p.phase.name,
            'moves': p.moves,
            'avgAccuracy': p.avgAccuracy,
            'avgAcpl': p.avgAcpl,
            'blunders': p.blunders,
          },
        )
        .toList(),
    'studyPlan': report.studyPlan
        .map(
          (s) => {
            'title': s.title,
            'detail': s.detail,
            'category': s.category,
            'isStrength': s.isStrength,
          },
        )
        .toList(),
  };
  return const JsonEncoder.withIndent('  ').convert(payload);
}

TutorArchetype _computeArchetype(TutorAggregatedInsights ins) {
  final openingP = ins.phases.where((p) => p.phase == .opening).firstOrNull;
  final middleP = ins.phases.where((p) => p.phase == .middlegame).firstOrNull;
  final endgameP = ins.phases.where((p) => p.phase == .endgame).firstOrNull;

  final baseAcc = (ins.avgAccuracy ?? 65.0).clamp(25.0, 99.0);
  final openingScore = (openingP?.avgAccuracy ?? baseAcc).clamp(20.0, 99.0);
  final middleScore = (middleP?.avgAccuracy ?? baseAcc).clamp(20.0, 99.0);
  final endgameScore = (endgameP?.avgAccuracy ?? baseAcc).clamp(20.0, 99.0);

  final tactical = ins.analyzedGames > 0
      ? (100.0 - ins.blunderRatePerGame * 18.0 - ins.mistakeRatePerGame * 5.0).clamp(15.0, 98.0)
      : (ins.scoreRate * 85.0 + 10.0).clamp(20.0, 95.0);
  final positional = middleScore;
  final timeMgmt = (92.0 - ins.timeTroubleBlunderRate * 140.0 - ins.berserkRate * 15.0).clamp(
    15.0,
    98.0,
  );
  final resilience = (ins.comebackRate * 75.0 + ins.conversionRate * 35.0).clamp(20.0, 98.0);

  // Pick dominant archetype title.
  if (ins.timeTroubleBlunderRate >= 0.14) {
    return TutorArchetype(
      name: 'Clock Gambler',
      tagline: 'Creative fighter under heavy time pressure',
      description: 'Strong ideas emerge early, but clock pressure drives a noticeable share of decisive errors.',
      tactical: tactical,
      positional: positional,
      endgame: endgameScore,
      timeManagement: timeMgmt,
      opening: openingScore,
      resilience: resilience,
    );
  }
  if (endgameScore >= openingScore + 6 && endgameScore >= middleScore + 4) {
    return TutorArchetype(
      name: 'Endgame Grinder',
      tagline: 'Clinical converter when pieces come off',
      description: 'Accuracy rises in simplified positions, outplaying opponents through technique and patience.',
      tactical: tactical,
      positional: positional,
      endgame: endgameScore,
      timeManagement: timeMgmt,
      opening: openingScore,
      resilience: resilience,
    );
  }
  if (openingScore >= endgameScore + 7 && openingScore >= middleScore + 5) {
    return TutorArchetype(
      name: 'Opening Specialist',
      tagline: 'Well-prepared coming out of the gate',
      description: 'Consistently builds accurate, playable positions in the first phase before complications hit.',
      tactical: tactical,
      positional: positional,
      endgame: endgameScore,
      timeManagement: timeMgmt,
      opening: openingScore,
      resilience: resilience,
    );
  }
  if (tactical >= 76 && ins.mateMotifs.isNotEmpty) {
    return TutorArchetype(
      name: 'Tactical Sharp-Shooter',
      tagline: 'Low blunder rate with attacking teeth',
      description: 'Keeps pieces defended, spots forcing sequences, and converts concrete advantages cleanly.',
      tactical: tactical,
      positional: positional,
      endgame: endgameScore,
      timeManagement: timeMgmt,
      opening: openingScore,
      resilience: resilience,
    );
  }
  if (resilience >= 68) {
    return TutorArchetype(
      name: 'Resilient Defender',
      tagline: 'Hard to put away, dangerous on the counter',
      description:
          'Finds practical resources when behind and capitalizes swiftly when opponents overpress.',
      tactical: tactical,
      positional: positional,
      endgame: endgameScore,
      timeManagement: timeMgmt,
      opening: openingScore,
      resilience: resilience,
    );
  }
  return TutorArchetype(
    name: 'Balanced Strategist',
    tagline: 'Consistent across phases with room to sharpen',
    description: 'Shows steady fundamentals across openings, middlegames, and endgames without extreme swings.',
    tactical: tactical,
    positional: positional,
    endgame: endgameScore,
    timeManagement: timeMgmt,
    opening: openingScore,
    resilience: resilience,
  );
}

String _buildSummaryProse({
  required String username,
  required TutorAggregatedInsights insights,
  required TutorArchetype archetype,
  required bool isMe,
}) {
  if (insights.totalGames == 0) {
    return 'No games match the current filters.';
  }
  final subj = isMe ? 'You score' : '$username scores';
  final accPart = insights.avgAccuracy != null
      ? ' with ${insights.avgAccuracy!.toStringAsFixed(1)}% average accuracy '
            '(${insights.avgAcpl?.toStringAsFixed(1) ?? "—"} ACPL)'
      : '';
  final topFam = insights.openingFamilies.firstOrNull;
  final openingPart = topFam != null
      ? ' Most frequent opening: ${topFam.summary.name} (${topFam.summary.games} games, '
            '${(topFam.summary.scoreRate * 100).toStringAsFixed(0)}% score).'
      : '';
  final unanalyzedPart = insights.unanalyzedStandardGames > 0
      ? ' Tip: ${insights.unanalyzedStandardGames} Standard games have no server evals yet — run '
            'Local SF Scan to unlock full accuracy and mistake drills.'
      : '';
  return '$subj ${(insights.scoreRate * 100).toStringAsFixed(1)}% across ${insights.totalGames} '
      'games$accPart. Playstyle profile: ${archetype.name}.$openingPart$unanalyzedPart';
}

IList<TutorCoachItem> _buildStudyPlan(TutorAggregatedInsights ins, {required bool isMe}) {
  final items = <TutorCoachItem>[];

  // Weakest opening (min 3 games)
  final eligibleOpenings = ins.openingFamilies.where((f) => f.summary.games >= 3).toList();
  if (eligibleOpenings.isNotEmpty) {
    final worst = eligibleOpenings.reduce(
      (a, b) => a.summary.scoreRate < b.summary.scoreRate ? a : b,
    );
    if (worst.summary.scoreRate < 0.48) {
      items.add(
        TutorCoachItem(
          title: 'Shore up ${worst.summary.name}',
          detail:
              'Only ${(worst.summary.scoreRate * 100).toStringAsFixed(0)}% score across '
              '${worst.summary.games} games (${worst.summary.blunderRatePerGame.toStringAsFixed(1)} '
              'blunders/game). Drill the core line in Opening Trainer.',
          category: 'Opening',
          priority: 1,
          isStrength: false,
          actionOpeningName: worst.summary.name,
          actionOpeningEco: worst.summary.eco,
        ),
      );
    }
    final best = eligibleOpenings.reduce(
      (a, b) => a.summary.scoreRate > b.summary.scoreRate ? a : b,
    );
    if (best.summary.scoreRate >= 0.58) {
      items.add(
        TutorCoachItem(
          title: 'Keep weaponizing ${best.summary.name}',
          detail:
              'Strong ${(best.summary.scoreRate * 100).toStringAsFixed(0)}% score over '
              '${best.summary.games} games. Expand into deeper sidelines.',
          category: 'Opening',
          priority: 6,
          isStrength: true,
          actionOpeningName: best.summary.name,
          actionOpeningEco: best.summary.eco,
        ),
      );
    }
  }

  // Blunder-prone piece
  final eligiblePieces = ins.pieces.where((p) => p.moves >= 25 && p.piece != .king).toList();
  if (eligiblePieces.isNotEmpty) {
    final leak = eligiblePieces.reduce((a, b) => a.blunderRate > b.blunderRate ? a : b);
    if (leak.blunders >= 3) {
      items.add(
        TutorCoachItem(
          title: 'Tighten ${leak.piece.label} safety',
          detail:
              '${leak.blunders} blunders occurred when moving the ${leak.piece.label.toLowerCase()} '
              '(${(leak.blunderRate * 100).toStringAsFixed(1)}% of its moves). Check hanging pieces '
              'on the Pieces heatmap.',
          category: 'Pieces',
          priority: 2,
          isStrength: false,
        ),
      );
    }
  }

  // Weakest game phase
  final evalPhases = ins.phases.where((p) => p.avgAccuracy != null).toList();
  if (evalPhases.length >= 2) {
    final weakest = evalPhases.reduce((a, b) => a.avgAccuracy! < b.avgAccuracy! ? a : b);
    items.add(
      TutorCoachItem(
        title: 'Focus training on the ${weakest.phase.label}',
        detail:
            'Lowest accuracy phase at ${weakest.avgAccuracy!.toStringAsFixed(1)}% '
            '(${weakest.avgAcpl?.toStringAsFixed(1) ?? "—"} ACPL, ${weakest.blunders} blunders).',
        category: 'Phase',
        priority: 3,
        isStrength: false,
      ),
    );
  }

  // Mistake drill queue CTA
  if (ins.mistakeBank.isNotEmpty) {
    items.add(
      TutorCoachItem(
        title: isMe
            ? 'Drill your top ${ins.mistakeBank.length} mistakes'
            : 'Study ${ins.mistakeBank.length} critical blunders',
        detail: 'Replay the exact positions with inline Stockfish grading, hints, and mastery tracking.',
        category: 'Tactics',
        priority: 1,
        isStrength: false,
        openDrillQueue: true,
      ),
    );
  }

  // Time trouble
  if (ins.timeTroubleMoves >= 10 && ins.timeTroubleBlunderRate >= 0.08) {
    items.add(
      TutorCoachItem(
        title: 'Manage clock before time trouble',
        detail:
            '${(ins.timeTroubleBlunderRate * 100).toStringAsFixed(1)}% blunder rate when low on time '
            '(${ins.timeTroubleBlunders}/${ins.timeTroubleMoves} moves). Consider a longer increment.',
        category: 'Clock',
        priority: 4,
        isStrength: false,
      ),
    );
  }

  // Advantage conversion
  if (ins.advantageGames >= 5 && ins.conversionRate < 0.65) {
    items.add(
      TutorCoachItem(
        title: 'Improve advantage conversion',
        detail:
            'Converted ${ins.convertedGames}/${ins.advantageGames} winning positions '
            '(${(ins.conversionRate * 100).toStringAsFixed(0)}%). Slow down when ahead and simplify.',
        category: 'Conversion',
        priority: 3,
        isStrength: false,
      ),
    );
  }

  items.sort((a, b) => a.priority.compareTo(b.priority));
  return items.lock;
}

IList<TutorQaItem> _buildQaItems(String username, TutorAggregatedInsights ins) {
  final qa = <TutorQaItem>[];
  if (ins.openingFamilies.isNotEmpty) {
    final top = ins.openingFamilies.first.summary;
    final best = ins.openingFamilies
        .where((f) => f.summary.games >= 3)
        .fold<TutorOpeningStats?>(
          null,
          (acc, f) => acc == null || f.summary.scoreRate > acc.scoreRate ? f.summary : acc,
        );
    qa.add(
      TutorQaItem(
        question: 'What openings does $username play most?',
        answer:
            '${top.name} leads with ${top.games} games (${(top.scoreRate * 100).toStringAsFixed(0)}% score). '
            '${best != null ? 'Highest scoring regular line: ${best.name} (${(best.scoreRate * 100).toStringAsFixed(0)}%).' : ''}',
      ),
    );
  }
  if (ins.pieces.isNotEmpty) {
    final mostUsed = ins.pieces.reduce((a, b) => a.moves > b.moves ? a : b);
    final riskiest = ins.pieces
        .where((p) => p.moves >= 10)
        .fold<TutorPieceStats?>(
          null,
          (acc, p) => acc == null || p.blunderRate > acc.blunderRate ? p : acc,
        );
    qa.add(
      TutorQaItem(
        question: 'Which pieces are used most and blundered most?',
        answer:
            '${mostUsed.piece.label} accounts for ${(mostUsed.moveShare * 100).toStringAsFixed(1)}% '
            'of all moves. '
            '${riskiest != null ? '${riskiest.piece.label} has the highest blunder rate (${(riskiest.blunderRate * 100).toStringAsFixed(1)}%).' : ''}',
      ),
    );
  }
  if (ins.variants.isNotEmpty) {
    final topV = ins.variants.first;
    qa.add(
      TutorQaItem(
        question: 'How does accuracy vary across formats?',
        answer:
            'Most played format is ${topV.perf.title} (${topV.games} games, '
            '${topV.avgAccuracy != null ? '${topV.avgAccuracy!.toStringAsFixed(1)}% accuracy' : 'unanalyzed'}). '
            'Across all formats, average score is ${(ins.scoreRate * 100).toStringAsFixed(1)}%.',
      ),
    );
  }
  if (ins.castlingStats.isNotEmpty) {
    final topC = ins.castlingStats.reduce((a, b) => a.scoreRate > b.scoreRate ? a : b);
    qa.add(
      TutorQaItem(
        question: 'Which castling side scores best?',
        answer:
            '${topC.label} delivers the best score at ${(topC.scoreRate * 100).toStringAsFixed(0)}% '
            'across ${topC.games} games.',
      ),
    );
  }
  if (ins.bestWinStreak > 0) {
    qa.add(
      TutorQaItem(
        question: 'What are the streak and upset highlights?',
        answer:
            'Best win streak: ${ins.bestWinStreak}, worst loss streak: ${ins.worstLossStreak}, '
            'upset wins (100+ rating gap): ${ins.upsetWins}.',
      ),
    );
  }
  return qa.lock;
}

IList<TutorPrepLine> _buildPrepLines(TutorAggregatedInsights ins) {
  final lines = <TutorPrepLine>[];
  for (final fam in ins.openingFamilies) {
    for (final v in fam.variations) {
      if (v.games < 2) continue;
      if (v.whiteGames >= 2) {
        final whiteScore = v.whiteWins / v.whiteGames;
        if (whiteScore <= 0.50 || v.blunderRatePerGame >= 1.2) {
          lines.add(
            TutorPrepLine(
              opponentSide: Side.white,
              openingName: v.name,
              eco: v.eco,
              games: v.whiteGames,
              opponentScoreRate: whiteScore,
              opponentAccuracy: v.avgAccuracy,
              blunderRatePerGame: v.blunderRatePerGame,
              recommendation: whiteScore <= 0.35
                  ? 'Target this line as Black — they struggle to convert out of it.'
                  : 'Keep it sharp; they average ${v.blunderRatePerGame.toStringAsFixed(1)} blunders/game here.',
            ),
          );
        }
      }
      if (v.blackGames >= 2) {
        final blackScore = v.blackWins / v.blackGames;
        if (blackScore <= 0.50 || v.blunderRatePerGame >= 1.2) {
          lines.add(
            TutorPrepLine(
              opponentSide: Side.black,
              openingName: v.name,
              eco: v.eco,
              games: v.blackGames,
              opponentScoreRate: blackScore,
              opponentAccuracy: v.avgAccuracy,
              blunderRatePerGame: v.blunderRatePerGame,
              recommendation: blackScore <= 0.35
                  ? 'Steer toward this line as White — high win rate target.'
                  : 'Test their theory early; they drop points under pressure here.',
            ),
          );
        }
      }
    }
  }
  lines.sort((a, b) => a.opponentScoreRate.compareTo(b.opponentScoreRate));
  return lines.take(10).toIList();
}
