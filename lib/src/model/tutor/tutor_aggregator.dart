import 'dart:math' as math;

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_game_analyzer.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';

const List<String> _kWeekdayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Filters [digests] in memory using [filter].
IList<TutorGameDigest> filterTutorDigests(
  IList<TutorGameDigest> digests,
  TutorFilterState filter, {
  DateTime? now,
}) {
  if (filter.isEmpty) return digests;
  final cutoffMs = filter.dateRange.cutoffFrom(now ?? DateTime.now())?.millisecondsSinceEpoch;
  return digests.where((g) {
    if (filter.side != null && g.pov != filter.side) return false;
    if (filter.perfs.isNotEmpty && !filter.perfs.contains(g.perf)) return false;
    if (filter.rated != null && g.rated != filter.rated) return false;
    if (cutoffMs != null && g.createdAtMs < cutoffMs) return false;
    if (filter.openingFamily != null && g.openingFamily != filter.openingFamily) return false;
    return true;
  }).toIList();
}

/// Computes the complete [TutorAggregatedInsights] across [digests] after applying [filter].
TutorAggregatedInsights aggregateTutorInsights({
  required IList<TutorGameDigest> allDigests,
  required TutorFilterState filter,
  String? viewerUserId,
  DateTime? now,
}) {
  final availablePerfsSet = <Perf>{};
  final availableFamiliesSet = <String>{};
  for (final g in allDigests) {
    availablePerfsSet.add(g.perf);
    if (g.openingName != null && g.openingName!.isNotEmpty) {
      availableFamiliesSet.add(g.openingFamily);
    }
  }
  final availablePerfs = availablePerfsSet.toList()..sort((a, b) => a.index.compareTo(b.index));
  final availableFamilies = availableFamiliesSet.toList()..sort();

  final filtered = filterTutorDigests(allDigests, filter, now: now);
  if (filtered.isEmpty) {
    return TutorAggregatedInsights.empty.copyWithOptions(
      availablePerfs: availablePerfs.lock,
      availableOpeningFamilies: availableFamilies.lock,
    );
  }

  // Chronological copy (oldest -> newest) for streaks and rating series.
  final chrono = filtered.toList()..sort((a, b) => a.createdAtMs.compareTo(b.createdAtMs));

  int wins = 0;
  int draws = 0;
  int losses = 0;
  int analyzedGames = 0;
  int unanalyzedStandardGames = 0;
  double accSum = 0;
  int accCount = 0;
  double acplSum = 0;
  int acplCount = 0;
  int pliesSum = 0;
  int goodMoves = 0;
  int inaccuracies = 0;
  int mistakes = 0;
  int blunders = 0;
  int totalEvalMoves = 0;
  int timeMsSum = 0;
  int timeMovesSum = 0;
  int timeTroubleMoves = 0;
  int timeTroubleBlunders = 0;
  int berserkGames = 0;
  int berserkWins = 0;
  int clockAdvGames = 0;
  int clockAdvWins = 0;
  int clockDisadvGames = 0;
  int clockDisadvWins = 0;
  int advGames = 0;
  int convertedGames = 0;
  int behindGames = 0;
  int comebackGames = 0;
  int oppRatingSum = 0;
  int oppRatingCount = 0;
  int upsetWins = 0;
  int h2hWins = 0;
  int h2hDraws = 0;
  int h2hLosses = 0;

  int bestWinStreak = 0;
  int worstLossStreak = 0;
  int runWin = 0;
  int runLoss = 0;
  int currentStreak = 0;

  int? firstRating;
  int? lastRating;
  final viewerLower = viewerUserId?.toLowerCase();

  final openingAcc = <String, _OpeningAcc>{};
  final pieceAcc = <TutorPieceType, _PieceAcc>{};
  final variantAcc = <Perf, _VariantAcc>{};
  final phaseAcc = <TutorGamePhase, _PhaseAcc>{};
  final castlingAcc = <String, _BucketAcc>{};
  final terminationAcc = <String, _BucketAcc>{};
  final mateMotifAcc = <String, _BucketAcc>{};
  final bracketAcc = <String, _BucketAcc>{};
  final scheduleAcc = <String, _SimpleRecord>{};
  final allMistakes = <TutorMistakeItem>[];

  for (final g in chrono) {
    switch (g.outcome) {
      case .win:
        wins++;
        runWin++;
        runLoss = 0;
        if (runWin > bestWinStreak) bestWinStreak = runWin;
        currentStreak = currentStreak >= 0 ? currentStreak + 1 : 1;
      case .draw:
        draws++;
        runWin = 0;
        runLoss = 0;
        currentStreak = 0;
      case .loss:
        losses++;
        runLoss++;
        runWin = 0;
        if (runLoss > worstLossStreak) worstLossStreak = runLoss;
        currentStreak = currentStreak <= 0 ? currentStreak - 1 : -1;
    }

    if (viewerLower != null && g.opponentId == viewerLower) {
      switch (g.outcome) {
        case .win:
          h2hWins++;
        case .draw:
          h2hDraws++;
        case .loss:
          h2hLosses++;
      }
    }

    if (g.userRating != null) {
      firstRating ??= g.userRating;
      lastRating = g.userRating;
    }
    if (g.opponentRating != null) {
      oppRatingSum += g.opponentRating!;
      oppRatingCount++;
    }
    if (g.isUpsetWin) upsetWins++;

    pliesSum += g.plyCount;
    if (g.hasEvals) {
      analyzedGames++;
      if (g.accuracy != null) {
        accSum += g.accuracy!;
        accCount++;
      }
      if (g.acpl != null) {
        acplSum += g.acpl!;
        acplCount++;
      }
      goodMoves += g.goodMoves;
      inaccuracies += g.inaccuracies;
      mistakes += g.mistakes;
      blunders += g.blunders;
    } else if (g.isVariantWithFullAnalysis && (g.movesSan?.isNotEmpty ?? false)) {
      unanalyzedStandardGames++;
    }

    if (g.berserk) {
      berserkGames++;
      if (g.outcome == .win) berserkWins++;
    }
    if (g.avgClockAdvantageSec != null) {
      if (g.avgClockAdvantageSec! > 2) {
        clockAdvGames++;
        if (g.outcome == .win) clockAdvWins++;
      } else if (g.avgClockAdvantageSec! < -2) {
        clockDisadvGames++;
        if (g.outcome == .win) clockDisadvWins++;
      }
    }
    if (g.hadAdvantage) {
      advGames++;
      if (g.convertedAdvantage) convertedGames++;
    }
    if (g.wasBehind) {
      behindGames++;
      if (g.cameBack) comebackGames++;
    }
    timeTroubleMoves += g.timeTroubleMoves;
    timeTroubleBlunders += g.timeTroubleBlunders;

    // Openings
    if (g.openingName != null && g.openingName!.isNotEmpty) {
      final oa = openingAcc.putIfAbsent(
        g.openingName!,
        () => _OpeningAcc(name: g.openingName!, familyName: g.openingFamily, eco: g.openingEco),
      );
      oa.add(g);
    }

    // Pieces
    for (final entry in g.pieces.entries) {
      pieceAcc.putIfAbsent(entry.key, () => _PieceAcc(entry.key)).add(entry.value);
    }

    // Variants
    variantAcc.putIfAbsent(g.perf, () => _VariantAcc(g.perf)).add(g);

    // Phases
    for (final entry in g.phases.entries) {
      final pa = phaseAcc.putIfAbsent(entry.key, () => _PhaseAcc(entry.key));
      pa.add(entry.value);
      totalEvalMoves += entry.value.evalMoves;
      timeMsSum += entry.value.timeMsSum;
      timeMovesSum += entry.value.timeMoves;
    }

    // Castling
    if (g.isVariantWithFullAnalysis) {
      castlingAcc.putIfAbsent(g.castlingSide.label, () => _BucketAcc(g.castlingSide.label)).add(g);
    }

    // Terminations
    final termLabel = _terminationLabel(g.status);
    terminationAcc.putIfAbsent(termLabel, () => _BucketAcc(termLabel)).add(g);

    // Mate motifs
    if (g.mateMotif != null) {
      mateMotifAcc.putIfAbsent(g.mateMotif!, () => _BucketAcc(g.mateMotif!)).add(g);
    }

    // Opponent brackets
    final br = g.opponentBracket;
    bracketAcc.putIfAbsent(br, () => _BucketAcc(br)).add(g);

    // Day-of-week x time-of-day heatmap
    final slotKey = '${g.weekday}_${TutorTimeOfDay.fromHour(g.hour).name}';
    scheduleAcc.putIfAbsent(slotKey, _SimpleRecord.new).add(g.outcome);

    // Mistake bank
    allMistakes.addAll(g.topMistakes);
  }

  // Group openings by ECO family -> variations.
  final familyBuckets = <String, List<_OpeningAcc>>{};
  for (final acc in openingAcc.values) {
    familyBuckets.putIfAbsent(acc.familyName, () => []).add(acc);
  }
  final openingFamilies = <TutorOpeningFamilyStats>[];
  for (final entry in familyBuckets.entries) {
    final variations = entry.value.map((a) => a.toStats()).toList()
      ..sort((a, b) => b.games.compareTo(a.games));
    final combined = _OpeningAcc(
      name: entry.key,
      familyName: entry.key,
      eco: variations.firstOrNull?.eco,
    );
    for (final v in entry.value) {
      combined.merge(v);
    }
    openingFamilies.add(
      TutorOpeningFamilyStats(summary: combined.toStats(), variations: variations.lock),
    );
  }
  openingFamilies.sort((a, b) => b.summary.games.compareTo(a.summary.games));

  // Build White & Black interactive opening move trees.
  final whiteGames = chrono
      .where((g) => g.pov == Side.white && g.openingUciPrefix.isNotEmpty)
      .toList();
  final blackGames = chrono
      .where((g) => g.pov == Side.black && g.openingUciPrefix.isNotEmpty)
      .toList();
  final whiteTree = _buildOpeningTree(whiteGames);
  final blackTree = _buildOpeningTree(blackGames);

  // Pieces
  final totalPieceMoves = pieceAcc.values.fold<int>(0, (sum, p) => sum + p.moves);
  final pieces = TutorPieceType.values
      .map((t) => pieceAcc[t]?.toStats(totalPieceMoves))
      .nonNulls
      .toIList();

  // Variants
  final variants = variantAcc.values.map((v) => v.toStats()).toList()
    ..sort((a, b) => b.games.compareTo(a.games));

  // Phases
  final phases = TutorGamePhase.values.map((p) => phaseAcc[p]?.toStats()).nonNulls.toIList();

  // Buckets
  final castlingStats = castlingAcc.values.map((b) => b.toStats()).toList()
    ..sort((a, b) => b.games.compareTo(a.games));
  final terminationStats = terminationAcc.values.map((b) => b.toStats()).toList()
    ..sort((a, b) => b.games.compareTo(a.games));
  final mateMotifs = mateMotifAcc.values.map((b) => b.toStats()).toList()
    ..sort((a, b) => b.games.compareTo(a.games));
  final opponentBrackets = bracketAcc.values.map((b) => b.toStats()).toList()
    ..sort((a, b) => a.label.compareTo(b.label));

  final scheduleHeatmap = scheduleAcc
      .map((k, v) => MapEntry(k, (games: v.games, scoreRate: v.scoreRate)))
      .lock;

  allMistakes.sort((a, b) {
    final dropCmp = b.winChanceDrop.compareTo(a.winChanceDrop);
    if (dropCmp != 0) return dropCmp;
    return b.gameCreatedAtMs.compareTo(a.gameCreatedAtMs);
  });

  final avgOppRating = oppRatingCount > 0 ? (oppRatingSum / oppRatingCount).round() : null;
  final perfRating = _computePerfRating(chrono);

  return TutorAggregatedInsights(
    totalGames: chrono.length,
    analyzedGames: analyzedGames,
    unanalyzedStandardGames: unanalyzedStandardGames,
    wins: wins,
    draws: draws,
    losses: losses,
    avgAccuracy: accCount > 0 ? accSum / accCount : null,
    avgAcpl: acplCount > 0 ? acplSum / acplCount : null,
    perfRating: perfRating,
    ratingDelta: (firstRating != null && lastRating != null) ? lastRating - firstRating : 0,
    avgPlies: pliesSum / chrono.length,
    goodMoves: goodMoves,
    inaccuracies: inaccuracies,
    mistakes: mistakes,
    blunders: blunders,
    totalEvalMoves: totalEvalMoves,
    avgMoveTimeSec: timeMovesSum > 0 ? (timeMsSum / timeMovesSum) / 1000.0 : null,
    timeTroubleMoves: timeTroubleMoves,
    timeTroubleBlunders: timeTroubleBlunders,
    berserkGames: berserkGames,
    berserkWins: berserkWins,
    clockAdvWinRate: clockAdvGames > 0 ? clockAdvWins / clockAdvGames : null,
    clockDisadvWinRate: clockDisadvGames > 0 ? clockDisadvWins / clockDisadvGames : null,
    advantageGames: advGames,
    convertedGames: convertedGames,
    behindGames: behindGames,
    comebackGames: comebackGames,
    avgOpponentRating: avgOppRating,
    upsetWins: upsetWins,
    bestWinStreak: bestWinStreak,
    worstLossStreak: worstLossStreak,
    currentStreak: currentStreak,
    h2hWins: h2hWins,
    h2hDraws: h2hDraws,
    h2hLosses: h2hLosses,
    openingFamilies: openingFamilies.lock,
    whiteTree: whiteTree,
    blackTree: blackTree,
    pieces: pieces,
    variants: variants.lock,
    phases: phases,
    castlingStats: castlingStats.lock,
    terminationStats: terminationStats.lock,
    mateMotifs: mateMotifs.lock,
    opponentBrackets: opponentBrackets.lock,
    scheduleHeatmap: scheduleHeatmap,
    mistakeBank: allMistakes.take(150).toIList(),
    availablePerfs: availablePerfs.lock,
    availableOpeningFamilies: availableFamilies.lock,
  );
}

/// Builds a custom Lichess Insights matrix (`Metric × Dimension`) from filtered digests.
IList<TutorMatrixRow> buildTutorMatrix({
  required IList<TutorGameDigest> allDigests,
  required TutorFilterState filter,
  required TutorMatrixMetric metric,
  required TutorMatrixDimension dimension,
  DateTime? now,
}) {
  final filtered = filterTutorDigests(allDigests, filter, now: now);
  if (filtered.isEmpty) return const IListConst([]);

  // Dimensions sourced per-piece or per-phase aggregate move-level stats instead of game-level.
  if (dimension == .pieceMoved) {
    return _buildPieceMatrix(filtered, metric);
  }
  if (dimension == .phase) {
    return _buildPhaseMatrix(filtered, metric);
  }

  final buckets = <String, _MatrixAcc>{};
  for (final g in filtered) {
    final key = switch (dimension) {
      .opening => g.openingFamily,
      .color => g.pov == Side.white ? 'White' : 'Black',
      .variant => g.perf.title,
      .timeControl => g.timeControlLabel,
      .castlingSide => g.castlingSide.label,
      .termination => _terminationLabel(g.status),
      .opponentBracket => g.opponentBracket,
      .timeOfDay => TutorTimeOfDay.fromHour(g.hour).label,
      .dayOfWeek => _kWeekdayLabels[(g.weekday - 1).clamp(0, 6)],
      .timeTrouble => g.timeTroubleMoves > 0 ? 'Had time trouble' : 'No time trouble',
      .rated => g.rated ? 'Rated' : 'Casual',
      .pieceMoved || .phase => '',
    };
    buckets.putIfAbsent(key, () => _MatrixAcc(key)).addGame(g);
  }

  final rows = buckets.values.map((b) => b.toRow(metric)).nonNulls.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return rows.take(20).toIList();
}

IList<TutorMatrixRow> _buildPieceMatrix(IList<TutorGameDigest> games, TutorMatrixMetric metric) {
  final rows = <TutorMatrixRow>[];
  for (final pType in TutorPieceType.values) {
    int moves = 0;
    int blunders = 0;
    int mistakes = 0;
    int wins = 0;
    int draws = 0;
    int losses = 0;
    int gamesWithPiece = 0;
    for (final g in games) {
      final pd = g.pieces[pType];
      if (pd == null || pd.moves == 0) continue;
      gamesWithPiece++;
      moves += pd.moves;
      blunders += pd.blunders;
      mistakes += pd.mistakes;
      if (g.outcome == .win) wins++;
      if (g.outcome == .draw) draws++;
      if (g.outcome == .loss) losses++;
    }
    if (gamesWithPiece == 0) continue;
    final double value = switch (metric) {
      .blunderRate => blunders / gamesWithPiece,
      .mistakeRate => mistakes / gamesWithPiece,
      .winRate => wins * 100.0 / gamesWithPiece,
      .drawRate => draws * 100.0 / gamesWithPiece,
      .lossRate => losses * 100.0 / gamesWithPiece,
      .scoreRate => (wins + draws * 0.5) * 100.0 / gamesWithPiece,
      .games => moves.toDouble(),
      _ =>
        moves == 0 ? 0 : (100.0 - ((blunders * 18 + mistakes * 9) * 100.0 / moves)).clamp(0, 100),
    };
    rows.add(
      TutorMatrixRow(
        label: pType.label,
        count: moves,
        value: value,
        wins: wins,
        draws: draws,
        losses: losses,
      ),
    );
  }
  rows.sort((a, b) => b.value.compareTo(a.value));
  return rows.lock;
}

IList<TutorMatrixRow> _buildPhaseMatrix(IList<TutorGameDigest> games, TutorMatrixMetric metric) {
  final rows = <TutorMatrixRow>[];
  for (final phase in TutorGamePhase.values) {
    int gamesWithPhase = 0;
    int evalMoves = 0;
    double acplSum = 0;
    double accSum = 0;
    int accCount = 0;
    int timeSum = 0;
    int timeMoves = 0;
    int blunders = 0;
    int mistakes = 0;
    int wins = 0;
    int draws = 0;
    int losses = 0;
    for (final g in games) {
      final pd = g.phases[phase];
      if (pd == null || pd.moves == 0) continue;
      gamesWithPhase++;
      evalMoves += pd.evalMoves;
      acplSum += pd.acplSum;
      accSum += pd.accuracySum;
      accCount += pd.accuracyCount;
      timeSum += pd.timeMsSum;
      timeMoves += pd.timeMoves;
      blunders += pd.blunders;
      mistakes += pd.mistakes;
      if (g.outcome == .win) wins++;
      if (g.outcome == .draw) draws++;
      if (g.outcome == .loss) losses++;
    }
    if (gamesWithPhase == 0) continue;
    final double? value = switch (metric) {
      .accuracy => accCount > 0 ? accSum / accCount : null,
      .acpl => evalMoves > 0 ? acplSum / evalMoves : null,
      .avgMoveTime => timeMoves > 0 ? (timeSum / timeMoves) / 1000.0 : null,
      .blunderRate => gamesWithPhase > 0 ? blunders / gamesWithPhase : null,
      .mistakeRate => gamesWithPhase > 0 ? mistakes / gamesWithPhase : null,
      .winRate => wins * 100.0 / gamesWithPhase,
      .drawRate => draws * 100.0 / gamesWithPhase,
      .lossRate => losses * 100.0 / gamesWithPhase,
      .scoreRate => (wins + draws * 0.5) * 100.0 / gamesWithPhase,
      .games => gamesWithPhase.toDouble(),
      _ => null,
    };
    if (value == null) continue;
    rows.add(
      TutorMatrixRow(
        label: phase.label,
        count: gamesWithPhase,
        value: value,
        wins: wins,
        draws: draws,
        losses: losses,
      ),
    );
  }
  return rows.lock;
}

TutorOpeningTreeNode _buildOpeningTree(List<TutorGameDigest> games) {
  final root = _MutableTreeNode(uci: '', san: 'Start', ply: 0);
  for (final g in games) {
    root.record(g);
    final sanTokens = (g.movesSan ?? '').split(' ');
    var current = root;
    final limit = math.min(g.openingUciPrefix.length, kTutorOpeningTreeMaxPlies);
    for (int i = 0; i < limit; i++) {
      final uci = g.openingUciPrefix[i];
      final san = i < sanTokens.length ? sanTokens[i] : uci;
      final child = current.children.putIfAbsent(
        uci,
        () => _MutableTreeNode(uci: uci, san: san, ply: i + 1),
      );
      child.record(g);
      current = child;
    }
  }
  return root.freeze();
}

int? _computePerfRating(List<TutorGameDigest> games) {
  int sum = 0;
  int count = 0;
  for (final g in games) {
    final opp = g.opponentRating;
    if (opp == null) continue;
    final delta = switch (g.outcome) {
      .win => 400,
      .draw => 0,
      .loss => -400,
    };
    sum += opp + delta;
    count++;
  }
  return count == 0 ? null : (sum / count).round();
}

String _terminationLabel(String status) => switch (status) {
  'mate' => 'Checkmate',
  'resign' => 'Resignation',
  'outoftime' => 'Flag / Time',
  'timeout' => 'Timeout',
  'draw' => 'Draw agreed',
  'stalemate' => 'Stalemate',
  'insufficientMaterialClaim' => 'Insufficient mat.',
  'variantEnd' => 'Variant end',
  _ => status,
};

extension _TutorInsightsCopy on TutorAggregatedInsights {
  TutorAggregatedInsights copyWithOptions({
    IList<Perf>? availablePerfs,
    IList<String>? availableOpeningFamilies,
  }) => TutorAggregatedInsights(
    totalGames: totalGames,
    analyzedGames: analyzedGames,
    unanalyzedStandardGames: unanalyzedStandardGames,
    wins: wins,
    draws: draws,
    losses: losses,
    avgAccuracy: avgAccuracy,
    avgAcpl: avgAcpl,
    perfRating: perfRating,
    ratingDelta: ratingDelta,
    avgPlies: avgPlies,
    goodMoves: goodMoves,
    inaccuracies: inaccuracies,
    mistakes: mistakes,
    blunders: blunders,
    totalEvalMoves: totalEvalMoves,
    avgMoveTimeSec: avgMoveTimeSec,
    timeTroubleMoves: timeTroubleMoves,
    timeTroubleBlunders: timeTroubleBlunders,
    berserkGames: berserkGames,
    berserkWins: berserkWins,
    clockAdvWinRate: clockAdvWinRate,
    clockDisadvWinRate: clockDisadvWinRate,
    advantageGames: advantageGames,
    convertedGames: convertedGames,
    behindGames: behindGames,
    comebackGames: comebackGames,
    avgOpponentRating: avgOpponentRating,
    upsetWins: upsetWins,
    bestWinStreak: bestWinStreak,
    worstLossStreak: worstLossStreak,
    currentStreak: currentStreak,
    h2hWins: h2hWins,
    h2hDraws: h2hDraws,
    h2hLosses: h2hLosses,
    openingFamilies: openingFamilies,
    whiteTree: whiteTree,
    blackTree: blackTree,
    pieces: pieces,
    variants: variants,
    phases: phases,
    castlingStats: castlingStats,
    terminationStats: terminationStats,
    mateMotifs: mateMotifs,
    opponentBrackets: opponentBrackets,
    scheduleHeatmap: scheduleHeatmap,
    mistakeBank: mistakeBank,
    availablePerfs: availablePerfs ?? this.availablePerfs,
    availableOpeningFamilies: availableOpeningFamilies ?? this.availableOpeningFamilies,
  );
}

class _OpeningAcc({
  required final String name,
  required final String familyName,
  required final String? eco,
}) {
  int games = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;
  int whiteGames = 0;
  int whiteWins = 0;
  int blackGames = 0;
  int blackWins = 0;
  double accSum = 0;
  int accCount = 0;
  double acplSum = 0;
  int acplCount = 0;
  int perfSum = 0;
  int perfCount = 0;
  int blunders = 0;
  int analyzedGames = 0;

  void add(TutorGameDigest g) {
    games++;
    if (g.outcome == .win) wins++;
    if (g.outcome == .draw) draws++;
    if (g.outcome == .loss) losses++;
    if (g.pov == Side.white) {
      whiteGames++;
      if (g.outcome == .win) whiteWins++;
    } else {
      blackGames++;
      if (g.outcome == .win) blackWins++;
    }
    if (g.hasEvals) {
      analyzedGames++;
      blunders += g.blunders;
    }
    if (g.accuracy != null) {
      accSum += g.accuracy!;
      accCount++;
    }
    if (g.acpl != null) {
      acplSum += g.acpl!;
      acplCount++;
    }
    if (g.opponentRating != null) {
      perfSum += g.opponentRating! + (g.outcome == .win ? 400 : (g.outcome == .loss ? -400 : 0));
      perfCount++;
    }
  }

  void merge(_OpeningAcc other) {
    games += other.games;
    wins += other.wins;
    draws += other.draws;
    losses += other.losses;
    whiteGames += other.whiteGames;
    whiteWins += other.whiteWins;
    blackGames += other.blackGames;
    blackWins += other.blackWins;
    accSum += other.accSum;
    accCount += other.accCount;
    acplSum += other.acplSum;
    acplCount += other.acplCount;
    perfSum += other.perfSum;
    perfCount += other.perfCount;
    blunders += other.blunders;
    analyzedGames += other.analyzedGames;
  }

  TutorOpeningStats toStats() => TutorOpeningStats(
    name: name,
    familyName: familyName,
    eco: eco,
    games: games,
    wins: wins,
    draws: draws,
    losses: losses,
    whiteGames: whiteGames,
    whiteWins: whiteWins,
    blackGames: blackGames,
    blackWins: blackWins,
    avgAccuracy: accCount > 0 ? accSum / accCount : null,
    avgAcpl: acplCount > 0 ? acplSum / acplCount : null,
    perfRating: perfCount > 0 ? (perfSum / perfCount).round() : null,
    blunderRatePerGame: analyzedGames > 0 ? blunders / analyzedGames : 0,
    analyzedGames: analyzedGames,
  );
}

class _PieceAcc(final TutorPieceType piece) {
  int moves = 0;
  int captures = 0;
  int lost = 0;
  int survived = 0;
  int gamesCount = 0;
  int goodMoves = 0;
  int inaccuracies = 0;
  int mistakes = 0;
  int blunders = 0;
  final dest = <int, int>{};
  final blunderFrom = <int, int>{};
  final blunderTo = <int, int>{};

  void add(TutorPieceDigest d) {
    gamesCount++;
    moves += d.moves;
    captures += d.captures;
    lost += d.lost;
    survived += d.survived;
    goodMoves += d.goodMoves;
    inaccuracies += d.inaccuracies;
    mistakes += d.mistakes;
    blunders += d.blunders;
    for (final e in d.destSquares.entries) {
      dest[e.key] = (dest[e.key] ?? 0) + e.value;
    }
    for (final e in d.blunderFromSquares.entries) {
      blunderFrom[e.key] = (blunderFrom[e.key] ?? 0) + e.value;
    }
    for (final e in d.blunderToSquares.entries) {
      blunderTo[e.key] = (blunderTo[e.key] ?? 0) + e.value;
    }
  }

  TutorPieceStats toStats(int totalAllMoves) => TutorPieceStats(
    piece: piece,
    moves: moves,
    moveShare: totalAllMoves == 0 ? 0 : moves / totalAllMoves,
    captures: captures,
    lost: lost,
    survived: survived,
    gamesCount: gamesCount,
    goodMoves: goodMoves,
    inaccuracies: inaccuracies,
    mistakes: mistakes,
    blunders: blunders,
    destSquares: dest.lock,
    blunderFromSquares: blunderFrom.lock,
    blunderToSquares: blunderTo.lock,
  );
}

class _VariantAcc(final Perf perf) {
  int games = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;
  double accSum = 0;
  int accCount = 0;
  double acplSum = 0;
  int acplCount = 0;
  int? firstRating;
  int? latestRating;
  int pliesSum = 0;
  int analyzedGames = 0;
  final series = <({int index, int rating})>[];

  void add(TutorGameDigest g) {
    games++;
    if (g.outcome == .win) wins++;
    if (g.outcome == .draw) draws++;
    if (g.outcome == .loss) losses++;
    pliesSum += g.plyCount;
    if (g.hasEvals) analyzedGames++;
    if (g.accuracy != null) {
      accSum += g.accuracy!;
      accCount++;
    }
    if (g.acpl != null) {
      acplSum += g.acpl!;
      acplCount++;
    }
    if (g.userRating != null) {
      firstRating ??= g.userRating;
      latestRating = g.userRating;
      series.add((index: series.length, rating: g.userRating!));
    }
  }

  TutorVariantStats toStats() => TutorVariantStats(
    perf: perf,
    games: games,
    wins: wins,
    draws: draws,
    losses: losses,
    avgAccuracy: accCount > 0 ? accSum / accCount : null,
    avgAcpl: acplCount > 0 ? acplSum / acplCount : null,
    latestRating: latestRating,
    ratingDelta: (firstRating != null && latestRating != null) ? latestRating! - firstRating! : 0,
    avgPlies: games == 0 ? 0 : pliesSum / games,
    analyzedGames: analyzedGames,
    ratingSeries: series.lock,
  );
}

class _PhaseAcc(final TutorGamePhase phase) {
  int moves = 0;
  int evalMoves = 0;
  double acplSum = 0;
  double accSum = 0;
  int accCount = 0;
  int timeSum = 0;
  int timeMoves = 0;
  int blunders = 0;
  int mistakes = 0;
  int inaccuracies = 0;
  int goodMoves = 0;

  void add(TutorPhaseDigest d) {
    moves += d.moves;
    evalMoves += d.evalMoves;
    acplSum += d.acplSum;
    accSum += d.accuracySum;
    accCount += d.accuracyCount;
    timeSum += d.timeMsSum;
    timeMoves += d.timeMoves;
    blunders += d.blunders;
    mistakes += d.mistakes;
    inaccuracies += d.inaccuracies;
    goodMoves += d.goodMoves;
  }

  TutorPhaseStats toStats() => TutorPhaseStats(
    phase: phase,
    moves: moves,
    evalMoves: evalMoves,
    avgAcpl: evalMoves > 0 ? acplSum / evalMoves : null,
    avgAccuracy: accCount > 0 ? accSum / accCount : null,
    avgMoveTimeSec: timeMoves > 0 ? (timeSum / timeMoves) / 1000.0 : null,
    blunders: blunders,
    mistakes: mistakes,
    inaccuracies: inaccuracies,
    goodMoves: goodMoves,
  );
}

class _BucketAcc(final String label) {
  int games = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;
  double accSum = 0;
  int accCount = 0;
  double acplSum = 0;
  int acplCount = 0;
  int blunders = 0;
  int analyzedGames = 0;

  void add(TutorGameDigest g) {
    games++;
    if (g.outcome == .win) wins++;
    if (g.outcome == .draw) draws++;
    if (g.outcome == .loss) losses++;
    if (g.hasEvals) {
      analyzedGames++;
      blunders += g.blunders;
    }
    if (g.accuracy != null) {
      accSum += g.accuracy!;
      accCount++;
    }
    if (g.acpl != null) {
      acplSum += g.acpl!;
      acplCount++;
    }
  }

  TutorBucketStats toStats() => TutorBucketStats(
    label: label,
    games: games,
    wins: wins,
    draws: draws,
    losses: losses,
    avgAccuracy: accCount > 0 ? accSum / accCount : null,
    avgAcpl: acplCount > 0 ? acplSum / acplCount : null,
    blunderRatePerGame: analyzedGames > 0 ? blunders / analyzedGames : 0,
  );
}

class _SimpleRecord() {
  int games = 0;
  double scoreSum = 0;
  void add(TutorGameOutcome outcome) {
    games++;
    scoreSum += outcome.score;
  }

  double get scoreRate => games == 0 ? 0 : scoreSum / games;
}

class _MatrixAcc(final String label) {
  int games = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;
  double accSum = 0;
  int accCount = 0;
  double acplSum = 0;
  int acplCount = 0;
  int blunders = 0;
  int mistakes = 0;
  int analyzed = 0;
  int pliesSum = 0;
  int timeSum = 0;
  int timeMoves = 0;
  int perfSum = 0;
  int perfCount = 0;

  void addGame(TutorGameDigest g) {
    games++;
    if (g.outcome == .win) wins++;
    if (g.outcome == .draw) draws++;
    if (g.outcome == .loss) losses++;
    pliesSum += g.plyCount;
    if (g.hasEvals) {
      analyzed++;
      blunders += g.blunders;
      mistakes += g.mistakes;
    }
    if (g.accuracy != null) {
      accSum += g.accuracy!;
      accCount++;
    }
    if (g.acpl != null) {
      acplSum += g.acpl!;
      acplCount++;
    }
    for (final pd in g.phases.values) {
      timeSum += pd.timeMsSum;
      timeMoves += pd.timeMoves;
    }
    if (g.opponentRating != null) {
      perfSum += g.opponentRating! + (g.outcome == .win ? 400 : (g.outcome == .loss ? -400 : 0));
      perfCount++;
    }
  }

  TutorMatrixRow? toRow(TutorMatrixMetric metric) {
    final double? value = switch (metric) {
      .accuracy => accCount > 0 ? accSum / accCount : null,
      .acpl => acplCount > 0 ? acplSum / acplCount : null,
      .winRate => games > 0 ? wins * 100.0 / games : null,
      .drawRate => games > 0 ? draws * 100.0 / games : null,
      .lossRate => games > 0 ? losses * 100.0 / games : null,
      .scoreRate => games > 0 ? (wins + draws * 0.5) * 100.0 / games : null,
      .blunderRate => analyzed > 0 ? blunders / analyzed : null,
      .mistakeRate => analyzed > 0 ? mistakes / analyzed : null,
      .avgMoveTime => timeMoves > 0 ? (timeSum / timeMoves) / 1000.0 : null,
      .games => games.toDouble(),
      .gameLength => games > 0 ? (pliesSum / games) / 2.0 : null,
      .perfRating => perfCount > 0 ? perfSum / perfCount : null,
    };
    if (value == null) return null;
    return TutorMatrixRow(
      label: label,
      count: games,
      value: value,
      wins: wins,
      draws: draws,
      losses: losses,
    );
  }
}

class _MutableTreeNode({
  required final String uci,
  required final String san,
  required final int ply,
}) {
  int games = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;
  double accSum = 0;
  int accCount = 0;
  final children = <String, _MutableTreeNode>{};

  void record(TutorGameDigest g) {
    games++;
    if (g.outcome == .win) wins++;
    if (g.outcome == .draw) draws++;
    if (g.outcome == .loss) losses++;
    if (g.accuracy != null) {
      accSum += g.accuracy!;
      accCount++;
    }
  }

  TutorOpeningTreeNode freeze() {
    final sorted = children.values.toList()..sort((a, b) => b.games.compareTo(a.games));
    return TutorOpeningTreeNode(
      uci: uci,
      san: san,
      ply: ply,
      games: games,
      wins: wins,
      draws: draws,
      losses: losses,
      avgAccuracy: accCount > 0 ? accSum / accCount : null,
      children: sorted.take(12).map((c) => c.freeze()).toIList(),
    );
  }
}
