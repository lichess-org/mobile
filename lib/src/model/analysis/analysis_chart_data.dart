import 'dart:math' as math;

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_opening.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_game_analyzer.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';

/// Series toggleable along the bottom legend of the enhanced analysis graph.
///
/// Order and labels match the desktop LiChess Tools analysis graph.
enum AnalysisChartSeries(final String label) {
  accuracy('Accuracy'),
  local('Local'),
  material('Material'),
  principled('Principled'),
  tension('Tension'),
  potential('Potential'),
  sharpness('Sharpness'),
  brilliance('Brilliance'),
  coordination('Coordination'),
  critical('Critical'),
  moves('Moves');

  static const ISet<AnalysisChartSeries> defaultVisible = ISetConst({
    AnalysisChartSeries.accuracy,
    AnalysisChartSeries.local,
    AnalysisChartSeries.material,
    AnalysisChartSeries.principled,
    AnalysisChartSeries.critical,
    AnalysisChartSeries.moves,
  });

  static const IList<String> defaultVisibleNames = IListConst([
    'accuracy',
    'local',
    'material',
    'principled',
    'critical',
    'moves',
  ]);

  static AnalysisChartSeries? fromName(String name) {
    for (final s in values) {
      if (s.name == name) return s;
    }
    return null;
  }
}

/// Interactive move category rows in the analysis summary table.
enum SummaryMoveCategory() {
  goodMoves,
  inaccuracies,
  mistakes,
  blunders,
}

/// Move evaluation marker kind displayed on the chart when [AnalysisChartSeries.moves] is enabled.
enum ChartMoveMarkerKind() {
  good,
  inaccuracy,
  mistake,
  blunder,
}

/// A single move belonging to a clickable summary category.
typedef SummaryReviewMove = ({
  /// Mainline node index right before the move (0 = root position).
  int beforeNodeIndex,

  /// Mainline node index of the move itself (1-based).
  int moveNodeIndex,

  /// The move played in the game.
  Move playedMove,

  /// Best engine/analysis move(s) from the position right before the move.
  ///
  /// For [SummaryMoveCategory.goodMoves], this contains [playedMove].
  IList<Move> bestMoves,

  /// Which side played the move.
  Side side,

  /// Standard algebraic notation of the played move.
  String san,

  /// Move category.
  SummaryMoveCategory category,
});

/// A move marker plotted directly on the graph for the `Moves` toggle.
typedef ChartMoveMarker = ({int index, double y, ChartMoveMarkerKind kind});

/// Complete precomputed dataset powering the enhanced analysis graph and summary review rows.
class const AnalysisChartMetrics({
  /// Number of plies on the mainline (length of every per-ply series).
  required final int length,

  /// Human-readable label for each ply (e.g. `1. e4`, `1... e5`).
  required final IList<String> moveLabels,

  /// Server evaluation winning chances for White in `[-1.0, 1.0]`, when available.
  required final IList<double?> serverEvalSpots,

  /// Local Stockfish (or cached cloud) evaluation winning chances for White in `[-1.0, 1.0]`.
  required final IList<double?> localEvalSpots,

  /// Per-move accuracy mapped to `[-1.0, 1.0]` (`100%` → `+1.0`, `0%` → `-1.0`).
  required final IList<double?> accuracySpots,

  /// Raw per-move accuracy in `[0, 100]` for tooltips.
  required final IList<double?> accuracyPercents,

  /// Piece-count balance (White minus Black) scaled to `[-1.0, 1.0]`.
  required final IList<double> materialSpots,

  /// Raw material balance in pawns (White minus Black) for tooltips.
  required final IList<int> materialDiffs,

  /// Classical principles score (center control, development, king safety) in `[-1.0, 1.0]`.
  required final IList<double> principledSpots,

  /// Mutual attack / potential capture tension in `[0.0, 1.0]` plotted on `[-1.0, 1.0]`.
  required final IList<double> tensionSpots,

  /// Tactical/forcing potential (checks, captures, hanging targets) in `[-1.0, 1.0]`.
  required final IList<double> potentialSpots,

  /// Position sharpness (eval volatility & tactical narrowness) in `[-1.0, 1.0]`.
  required final IList<double> sharpnessSpots,

  /// Brilliance score (sound sacrifices / exceptional strong moves) in `[-1.0, 1.0]`.
  required final IList<double> brillianceSpots,

  /// Piece coordination (defended pieces & shared control on key squares) in `[-1.0, 1.0]`.
  required final IList<double> coordinationSpots,

  /// Mainline indices marked as critical turning points.
  required final IList<int> criticalIndices,

  /// Move markers rendered on the graph when [AnalysisChartSeries.moves] is on.
  required final IList<ChartMoveMarker> moveMarkers,

  /// Categorized review moves per player.
  required final IList<SummaryReviewMove> whiteGoodMoves,
  required final IList<SummaryReviewMove> blackGoodMoves,
  required final IList<SummaryReviewMove> whiteInaccuracies,
  required final IList<SummaryReviewMove> blackInaccuracies,
  required final IList<SummaryReviewMove> whiteMistakes,
  required final IList<SummaryReviewMove> blackMistakes,
  required final IList<SummaryReviewMove> whiteBlunders,
  required final IList<SummaryReviewMove> blackBlunders,

  /// Game phase boundaries, if known.
  required final Division? division,

  /// Local accuracy, phase accuracies, error counts, and ACPL aggregated from evaluated plies.
  ///
  /// Used as the summary table fallback when Lichess server `playersAnalysis` is unavailable.
  final PlayersAnalysis? localPlayersAnalysis,

  /// Highest local Stockfish depth present across evaluated plies (for `Local · dX` badges).
  final int? localEvalDepth,
}) {
  bool get isEmpty => length == 0;

  IList<SummaryReviewMove> movesFor(Side side, SummaryMoveCategory category) =>
      switch ((side, category)) {
        (.white, .goodMoves) => whiteGoodMoves,
        (.black, .goodMoves) => blackGoodMoves,
        (.white, .inaccuracies) => whiteInaccuracies,
        (.black, .inaccuracies) => blackInaccuracies,
        (.white, .mistakes) => whiteMistakes,
        (.black, .mistakes) => blackMistakes,
        (.white, .blunders) => whiteBlunders,
        (.black, .blunders) => blackBlunders,
      };
}

/// Computes all curves, markers, and clickable summary move lists for [root]'s mainline.
///
/// [localEvals] provides progressive background local Stockfish evaluations keyed by 0-based
/// mainline move index (`0` = first move after [root]). Cached `node.eval` values are used as well.
AnalysisChartMetrics computeAnalysisChartMetrics({
  required ViewRoot root,
  required IList<ExternalEval>? acplChartData,
  required IMap<int, LocalEval> localEvals,
  required Division? division,
}) {
  final mainline = root.mainline.toList(growable: false);
  final length = mainline.length;
  if (length == 0) {
    return AnalysisChartMetrics(
      length: 0,
      moveLabels: const IListConst([]),
      serverEvalSpots: const IListConst([]),
      localEvalSpots: const IListConst([]),
      accuracySpots: const IListConst([]),
      accuracyPercents: const IListConst([]),
      materialSpots: const IListConst([]),
      materialDiffs: const IListConst([]),
      principledSpots: const IListConst([]),
      tensionSpots: const IListConst([]),
      potentialSpots: const IListConst([]),
      sharpnessSpots: const IListConst([]),
      brillianceSpots: const IListConst([]),
      coordinationSpots: const IListConst([]),
      criticalIndices: const IListConst([]),
      moveMarkers: const IListConst([]),
      whiteGoodMoves: const IListConst([]),
      blackGoodMoves: const IListConst([]),
      whiteInaccuracies: const IListConst([]),
      blackInaccuracies: const IListConst([]),
      whiteMistakes: const IListConst([]),
      blackMistakes: const IListConst([]),
      whiteBlunders: const IListConst([]),
      blackBlunders: const IListConst([]),
      division: division,
    );
  }

  final moveLabels = List<String>.filled(length, '');
  final serverEvalSpots = List<double?>.filled(length, null);
  final localEvalSpots = List<double?>.filled(length, null);
  final accuracySpots = List<double?>.filled(length, null);
  final accuracyPercents = List<double?>.filled(length, null);
  final materialSpots = List<double>.filled(length, 0);
  final materialDiffs = List<int>.filled(length, 0);
  final principledSpots = List<double>.filled(length, 0);
  final tensionSpots = List<double>.filled(length, 0);
  final potentialSpots = List<double>.filled(length, 0);
  final sharpnessSpots = List<double>.filled(length, 0);
  final brillianceSpots = List<double>.filled(length, 0);
  final coordinationSpots = List<double>.filled(length, 0);
  final criticalIndices = <int>[];
  final moveMarkers = <ChartMoveMarker>[];

  final whiteGoodMoves = <SummaryReviewMove>[];
  final blackGoodMoves = <SummaryReviewMove>[];
  final whiteInaccuracies = <SummaryReviewMove>[];
  final blackInaccuracies = <SummaryReviewMove>[];
  final whiteMistakes = <SummaryReviewMove>[];
  final blackMistakes = <SummaryReviewMove>[];
  final whiteBlunders = <SummaryReviewMove>[];
  final blackBlunders = <SummaryReviewMove>[];

  // Extract root eval as baseline for the very first move.
  final rootLocalEval = root.eval;
  final rootWinChance = rootLocalEval?.winningChances(Side.white) ?? 0.0;
  final rootCpWhite = _clampedCpWhite(rootLocalEval, root.position) ?? 0;
  final rootMaterial = _materialBalance(root.position.board);

  // Track previous node references and evaluations strictly from the immediately preceding ply so
  // partial/out-of-order parallel scans never blame a move for an earlier ply's eval swing.
  ViewNode parentNode = root;
  double? prevBestWinChance = rootWinChance;
  int? prevCpWhite = rootCpWhite;
  int prevMaterial = rootMaterial;

  // Local summary accumulators (matching Tutor's accuracy, ACPL, and phase breakdown).
  int? maxLocalDepth = rootLocalEval is LocalEval ? rootLocalEval.depth : null;
  int? computedMiddlePly = division?.middlegame;
  int? computedEndPly = division?.endgame;
  double whiteAccSum = 0;
  int whiteAccCount = 0;
  double blackAccSum = 0;
  int blackAccCount = 0;
  int whiteCpLossSum = 0;
  int whiteCpLossCount = 0;
  int blackCpLossSum = 0;
  int blackCpLossCount = 0;
  final whitePhaseAccSum = <TutorGamePhase, double>{};
  final whitePhaseAccCount = <TutorGamePhase, int>{};
  final blackPhaseAccSum = <TutorGamePhase, double>{};
  final blackPhaseAccCount = <TutorGamePhase, int>{};

  // Keep track of opening book end to avoid labeling standard opening book moves as Good Moves.
  var lastOpeningPly = -1;
  for (var i = 0; i < length; i++) {
    if (mainline[i].opening != null) {
      lastOpeningPly = i;
    }
  }

  for (var i = 0; i < length; i++) {
    final node = mainline[i];
    final prevPos = parentNode.position;
    final pos = node.position;
    final side = prevPos.turn;
    final fullMove = prevPos.fullmoves;
    moveLabels[i] = side == .white
        ? '$fullMove. ${node.sanMove.san}'
        : '$fullMove... ${node.sanMove.san}';

    // Server eval spot.
    final serverEval = acplChartData != null && i < acplChartData.length
        ? acplChartData[i]
        : node.serverEval;
    final serverWc = serverEval != null && (serverEval.hasEval)
        ? serverEval.winningChances(Side.white)
        : (pos.isCheckmate ? (pos.turn == .white ? -1.0 : 1.0) : null);
    serverEvalSpots[i] = serverWc;

    // Local eval spot (from live background scan or cached node.eval).
    final nodeEval = localEvals.get(i) ?? node.eval;
    if (nodeEval is LocalEval && (maxLocalDepth == null || nodeEval.depth > maxLocalDepth)) {
      maxLocalDepth = nodeEval.depth;
    }
    final localWc = nodeEval != null
        ? nodeEval.winningChances(Side.white)
        : (pos.isCheckmate ? (pos.turn == .white ? -1.0 : 1.0) : null);
    localEvalSpots[i] = localWc;

    // Combined winning chances (prefer server eval when present, else local).
    final currentWc = serverWc ?? localWc;
    final currentCpWhite = _clampedCpWhite(serverEval, pos) ?? _clampedCpWhite(nodeEval, pos);

    // Track heuristic phase boundaries when Lichess server division is unavailable.
    if (computedMiddlePly == null && i >= 12 && isMiddlegameStart(pos, i)) {
      computedMiddlePly = i;
    }
    if (computedEndPly == null &&
        computedMiddlePly != null &&
        i > computedMiddlePly &&
        isEndgameStart(pos)) {
      computedEndPly = i;
    }
    final phase = phaseAtPly(i, computedMiddlePly, computedEndPly);

    // Material balance.
    final mat = _materialBalance(pos.board);
    materialDiffs[i] = mat;
    materialSpots[i] = (mat / 12.0).clamp(-1.0, 1.0);

    // Principled (center control, minor piece development, king safety/castling).
    principledSpots[i] = _principledScore(pos).clamp(-1.0, 1.0);

    // Tension (mutual piece attacks / potential captures).
    final tensionRaw = _tensionScore(pos.board);
    tensionSpots[i] = (tensionRaw * 2.0 - 1.0).clamp(-1.0, 1.0);

    // Potential (checks, captures, hanging targets, promotions).
    final potentialRaw = _potentialScore(pos);
    potentialSpots[i] = (potentialRaw * 2.0 - 1.0).clamp(-1.0, 1.0);

    // Coordination (defended friendly pieces & shared control of central/key squares).
    final coordRaw = _coordinationScore(pos.board);
    coordinationSpots[i] = coordRaw.clamp(-1.0, 1.0);

    // Winning-chance drop from the mover's perspective (`>= 0`).
    double? povLoss;
    double? accuracyPercent;
    if (prevBestWinChance != null && currentWc != null) {
      final beforePov = side == .white ? prevBestWinChance : -prevBestWinChance;
      final afterPov = side == .white ? currentWc : -currentWc;
      // Convert from [-1, 1] scale to [0, 100] percent scale like Lichess.
      final beforePct = (beforePov + 1.0) * 50.0;
      final afterPct = (afterPov + 1.0) * 50.0;
      final dropPct = math.max(0.0, beforePct - afterPct);
      povLoss = math.max(0.0, (beforePov - afterPov) / 2.0);
      accuracyPercent = tutorMoveAccuracy(dropPct);
      accuracyPercents[i] = accuracyPercent;
      accuracySpots[i] = ((accuracyPercent / 50.0) - 1.0).clamp(-1.0, 1.0);

      if (side == .white) {
        whiteAccSum += accuracyPercent;
        whiteAccCount++;
        whitePhaseAccSum[phase] = (whitePhaseAccSum[phase] ?? 0) + accuracyPercent;
        whitePhaseAccCount[phase] = (whitePhaseAccCount[phase] ?? 0) + 1;
      } else {
        blackAccSum += accuracyPercent;
        blackAccCount++;
        blackPhaseAccSum[phase] = (blackPhaseAccSum[phase] ?? 0) + accuracyPercent;
        blackPhaseAccCount[phase] = (blackPhaseAccCount[phase] ?? 0) + 1;
      }
    }

    if (prevCpWhite != null && currentCpWhite != null) {
      final rawCpDiff = side == .white
          ? prevCpWhite - currentCpWhite
          : currentCpWhite - prevCpWhite;
      final cpLoss = math.max(0, rawCpDiff);
      if (side == .white) {
        whiteCpLossSum += cpLoss;
        whiteCpLossCount++;
      } else {
        blackCpLossSum += cpLoss;
        blackCpLossCount++;
      }
    }

    // Sharpness (combination of tactical tension, potential, and eval swing).
    final swing = (prevBestWinChance != null && currentWc != null)
        ? (currentWc - prevBestWinChance).abs()
        : 0.0;
    final sharpnessRaw = (tensionRaw * 0.35 + potentialRaw * 0.35 + swing.clamp(0.0, 1.0) * 0.6)
        .clamp(0.0, 1.0);
    sharpnessSpots[i] = (sharpnessRaw * 2.0 - 1.0).clamp(-1.0, 1.0);

    // Brilliance (sound material sacrifice or sharp non-trivial move that holds/gains).
    final matChangeForMover = side == .white ? (mat - prevMaterial) : (prevMaterial - mat);
    final isSacrifice = matChangeForMover <= -2;
    final isSoundMove = povLoss != null && povLoss <= 0.03;
    final isBrilliantHeuristic = isSacrifice && isSoundMove;
    final isExceptionalMove =
        isSoundMove &&
        (pos.isCheck || (swing >= 0.05 && tensionRaw >= 0.35) || (node.nags?.contains(3) == true));
    final brillianceRaw = isBrilliantHeuristic
        ? 0.95
        : (node.nags?.contains(3) == true
              ? 1.0
              : (isExceptionalMove ? 0.55 : (node.nags?.contains(1) == true ? 0.45 : 0.0)));
    brillianceSpots[i] = (brillianceRaw * 2.0 - 1.0).clamp(-1.0, 1.0);

    // Critical turning point: sharp eval swing OR very narrow position with high loss/forcing check.
    if (swing >= 0.28 ||
        (prevBestWinChance != null &&
            currentWc != null &&
            prevBestWinChance.sign != currentWc.sign &&
            swing >= 0.18)) {
      criticalIndices.add(i);
    }

    // Classify review moves (Good Moves / Inaccuracies / Mistakes / Blunders).
    final nags = node.nags;
    final parentLocalEval = i > 0
        ? localEvals.get(i - 1)
        : (rootLocalEval is LocalEval ? rootLocalEval : null);
    final bestMoves = _extractBestMoves(
      parentNode: parentNode,
      parentLocalEval: parentLocalEval,
      serverEval: serverEval,
      playedMove: node.sanMove.move,
    );

    final markerY = currentWc ?? 0.0;
    final hasExplicitBlunderNag = nags?.contains(4) == true;
    final hasExplicitMistakeNag = nags?.contains(2) == true;
    final hasExplicitInaccuracyNag = nags?.contains(6) == true;
    final useLocalErrorThresholds = serverEval == null && povLoss != null;

    final isBlunder =
        hasExplicitBlunderNag || (useLocalErrorThresholds && povLoss >= kTutorBlunderDrop);
    final isMistake =
        !isBlunder &&
        (hasExplicitMistakeNag || (useLocalErrorThresholds && povLoss >= kTutorMistakeDrop));
    final isInaccuracy =
        !isBlunder &&
        !isMistake &&
        (hasExplicitInaccuracyNag || (useLocalErrorThresholds && povLoss >= kTutorInaccuracyDrop));

    if (isBlunder) {
      moveMarkers.add((index: i, y: markerY, kind: .blunder));
      final entry = (
        beforeNodeIndex: i,
        moveNodeIndex: i + 1,
        playedMove: node.sanMove.move,
        bestMoves: bestMoves,
        side: side,
        san: node.sanMove.san,
        category: SummaryMoveCategory.blunders,
      );
      (side == .white ? whiteBlunders : blackBlunders).add(entry);
    } else if (isMistake) {
      moveMarkers.add((index: i, y: markerY, kind: .mistake));
      final entry = (
        beforeNodeIndex: i,
        moveNodeIndex: i + 1,
        playedMove: node.sanMove.move,
        bestMoves: bestMoves,
        side: side,
        san: node.sanMove.san,
        category: SummaryMoveCategory.mistakes,
      );
      (side == .white ? whiteMistakes : blackMistakes).add(entry);
    } else if (isInaccuracy) {
      moveMarkers.add((index: i, y: markerY, kind: .inaccuracy));
      final entry = (
        beforeNodeIndex: i,
        moveNodeIndex: i + 1,
        playedMove: node.sanMove.move,
        bestMoves: bestMoves,
        side: side,
        san: node.sanMove.san,
        category: SummaryMoveCategory.inaccuracies,
      );
      (side == .white ? whiteInaccuracies : blackInaccuracies).add(entry);
    } else {
      // Good Moves: combine explicit NAGs (!, !!, !?) with local detection:
      // minimal win-chance loss (<= 0.02) in non-trivial, non-forced, non-book positions that
      // gain advantage or find a sharp best move.
      final hasExplicitGoodNag =
          nags != null && (nags.contains(1) || nags.contains(3) || nags.contains(5));
      final isForcedSingleMove = _legalMoveCount(prevPos) <= 1;
      final isBookMove = i <= lastOpeningPly || (i < 6 && node.opening != null);
      final isNonTrivial = !isForcedSingleMove && !isBookMove;
      final prevAbs = prevBestWinChance?.abs() ?? 0.0;
      final isSharpOrGaining =
          tensionRaw >= 0.25 ||
          potentialRaw >= 0.28 ||
          isSacrifice ||
          pos.isCheck ||
          prevAbs < 0.85;
      final isLocallyGood =
          isNonTrivial &&
          povLoss != null &&
          povLoss <= 0.02 &&
          isSharpOrGaining &&
          (bestMoves.isEmpty ||
              bestMoves.any(
                (m) => prevPos.normalizeMove(m).uci == prevPos.normalizeMove(node.sanMove.move).uci,
              ) ||
              (currentWc != null &&
                  prevBestWinChance != null &&
                  (side == .white
                          ? currentWc - prevBestWinChance
                          : prevBestWinChance - currentWc) >=
                      0.02));

      if (hasExplicitGoodNag || isLocallyGood) {
        moveMarkers.add((index: i, y: markerY, kind: .good));
        final entry = (
          beforeNodeIndex: i,
          moveNodeIndex: i + 1,
          playedMove: node.sanMove.move,
          bestMoves: IList([node.sanMove.move]),
          side: side,
          san: node.sanMove.san,
          category: SummaryMoveCategory.goodMoves,
        );
        (side == .white ? whiteGoodMoves : blackGoodMoves).add(entry);
      }
    }

    parentNode = node;
    prevBestWinChance = currentWc;
    prevCpWhite = currentCpWhite;
    prevMaterial = mat;
  }

  final hasLocalSummaryStats = whiteAccCount > 0 || blackAccCount > 0;
  final PlayersAnalysis? localPlayersAnalysis = hasLocalSummaryStats
      ? (
          white: _buildLocalPlayerAnalysis(
            inaccuracies: whiteInaccuracies.length,
            mistakes: whiteMistakes.length,
            blunders: whiteBlunders.length,
            accSum: whiteAccSum,
            accCount: whiteAccCount,
            cpLossSum: whiteCpLossSum,
            cpLossCount: whiteCpLossCount,
            phaseAccSum: whitePhaseAccSum,
            phaseAccCount: whitePhaseAccCount,
          ),
          black: _buildLocalPlayerAnalysis(
            inaccuracies: blackInaccuracies.length,
            mistakes: blackMistakes.length,
            blunders: blackBlunders.length,
            accSum: blackAccSum,
            accCount: blackAccCount,
            cpLossSum: blackCpLossSum,
            cpLossCount: blackCpLossCount,
            phaseAccSum: blackPhaseAccSum,
            phaseAccCount: blackPhaseAccCount,
          ),
        )
      : null;

  return AnalysisChartMetrics(
    length: length,
    moveLabels: moveLabels.lock,
    serverEvalSpots: serverEvalSpots.lock,
    localEvalSpots: localEvalSpots.lock,
    accuracySpots: accuracySpots.lock,
    accuracyPercents: accuracyPercents.lock,
    materialSpots: materialSpots.lock,
    materialDiffs: materialDiffs.lock,
    principledSpots: principledSpots.lock,
    tensionSpots: tensionSpots.lock,
    potentialSpots: potentialSpots.lock,
    sharpnessSpots: sharpnessSpots.lock,
    brillianceSpots: brillianceSpots.lock,
    coordinationSpots: coordinationSpots.lock,
    criticalIndices: criticalIndices.lock,
    moveMarkers: moveMarkers.lock,
    whiteGoodMoves: whiteGoodMoves.lock,
    blackGoodMoves: blackGoodMoves.lock,
    whiteInaccuracies: whiteInaccuracies.lock,
    blackInaccuracies: blackInaccuracies.lock,
    whiteMistakes: whiteMistakes.lock,
    blackMistakes: blackMistakes.lock,
    whiteBlunders: whiteBlunders.lock,
    blackBlunders: blackBlunders.lock,
    division: division,
    localPlayersAnalysis: localPlayersAnalysis,
    localEvalDepth: maxLocalDepth,
  );
}

int? _clampedCpWhite(Eval? eval, Position position) {
  if (eval != null) {
    final mate = eval.mate;
    if (mate != null) return mate > 0 ? 1000 : -1000;
    final cp = eval.cp;
    if (cp != null) return cp.clamp(-1000, 1000);
  }
  if (position.isCheckmate) {
    return position.turn == .white ? -1000 : 1000;
  }
  return null;
}

PlayerAnalysis _buildLocalPlayerAnalysis({
  required int inaccuracies,
  required int mistakes,
  required int blunders,
  required double accSum,
  required int accCount,
  required int cpLossSum,
  required int cpLossCount,
  required Map<TutorGamePhase, double> phaseAccSum,
  required Map<TutorGamePhase, int> phaseAccCount,
}) {
  int? phaseAvg(TutorGamePhase phase) {
    final count = phaseAccCount[phase] ?? 0;
    if (count == 0) return null;
    return ((phaseAccSum[phase] ?? 0) / count).round();
  }

  final opening = phaseAvg(.opening);
  final middlegame = phaseAvg(.middlegame);
  final endgame = phaseAvg(.endgame);
  final hasPhases = opening != null || middlegame != null || endgame != null;

  return PlayerAnalysis(
    inaccuracies: inaccuracies,
    mistakes: mistakes,
    blunders: blunders,
    accuracy: accCount > 0 ? (accSum / accCount).round() : null,
    acpl: cpLossCount > 0 ? (cpLossSum / cpLossCount).round() : null,
    phases: hasPhases ? (opening: opening, middlegame: middlegame, endgame: endgame) : null,
  );
}

/// Matches a game's opening name against Lichess's puzzle openings list.
///
/// Exact variation name is tried first (case-insensitive), then the parent family name before `:`.
/// Returns `null` if no match exists.
PuzzleOpeningData? matchRecommendedPuzzleOpening({
  required String? openingName,
  required IList<PuzzleOpeningFamily> families,
}) {
  final raw = openingName?.trim();
  if (raw == null || raw.isEmpty || families.isEmpty) return null;

  final normalized = raw.toLowerCase();
  final familyPart = normalized.contains(':') ? normalized.split(':').first.trim() : normalized;

  // 1. Exact variation match.
  for (final family in families) {
    if (family.name.toLowerCase() == normalized) {
      return (key: family.key, name: family.name, count: family.count);
    }
    for (final opening in family.openings) {
      if (opening.name.toLowerCase() == normalized) {
        return opening;
      }
    }
  }

  // 2. Parent family match.
  for (final family in families) {
    if (family.name.toLowerCase() == familyPart) {
      return (key: family.key, name: family.name, count: family.count);
    }
    for (final opening in family.openings) {
      if (opening.name.toLowerCase() == familyPart) {
        return opening;
      }
    }
  }

  return null;
}

int _pieceValue(Role role) => switch (role) {
  .pawn => 1,
  .knight => 3,
  .bishop => 3,
  .rook => 5,
  .queen => 9,
  .king => 0,
};

int _materialBalance(Board board) {
  var total = 0;
  for (final entry in board.pieces) {
    final val = _pieceValue(entry.$2.role);
    total += entry.$2.color == .white ? val : -val;
  }
  return total;
}

const _centerSquares = <Square>[Square.e4, Square.d4, Square.e5, Square.d5];

const _extendedCenterSquares = <Square>[
  Square.c3,
  Square.d3,
  Square.e3,
  Square.f3,
  Square.c4,
  Square.f4,
  Square.c5,
  Square.f5,
  Square.c6,
  Square.d6,
  Square.e6,
  Square.f6,
];

/// Estimates classical positional principles balance (White minus Black) in roughly `[-1, 1]`.
double _principledScore(Position pos) {
  final board = pos.board;
  double scoreFor(Side side) {
    var score = 0.0;

    // 1. Center occupation and control.
    for (final sq in _centerSquares) {
      final piece = board.pieceAt(sq);
      if (piece != null && piece.color == side) {
        score += piece.role == .pawn ? 0.8 : 0.45;
      }
      if (board.attacksTo(sq, side).isNotEmpty) {
        score += 0.25;
      }
    }
    for (final sq in _extendedCenterSquares) {
      final piece = board.pieceAt(sq);
      if (piece != null && piece.color == side && piece.role != .king) {
        score += 0.12;
      }
    }

    // 2. Minor piece development (off starting back rank).
    final backRank = side == .white ? Rank.first : Rank.eighth;
    for (final sq in board.piecesOf(side, .knight).squares) {
      if (sq.rank != backRank) score += 0.45;
    }
    for (final sq in board.piecesOf(side, .bishop).squares) {
      if (sq.rank != backRank) score += 0.45;
    }

    // 3. King safety (castled-like shelter on g/h/a/b files with nearby pawns).
    final king = board.kingOf(side);
    if (king != null) {
      final kingRank = king.rank;
      if (kingRank == backRank &&
          (king.file == File.g || king.file == File.c || king.file == File.b)) {
        score += 0.7;
      } else if (kingRank != backRank && pos.fullmoves < 18) {
        score -= 0.4;
      }
    }

    return score;
  }

  final diff = scoreFor(.white) - scoreFor(.black);
  return (diff / 4.5).clamp(-1.0, 1.0);
}

/// Estimates tactical tension in `[0, 1]` from pieces attacking enemy pieces.
double _tensionScore(Board board) {
  var attacks = 0;
  var totalPieces = 0;
  for (final (sq, piece) in board.pieces) {
    if (piece.role == .king) continue;
    totalPieces++;
    if (board.attacksTo(sq, piece.color.opposite).isNotEmpty) {
      attacks++;
    }
  }
  if (totalPieces == 0) return 0.0;
  return (attacks / math.max(6.0, totalPieces * 0.55)).clamp(0.0, 1.0);
}

/// Estimates forcing tactical potential in `[0, 1]` (checks, hanging pieces, captures).
double _potentialScore(Position pos) {
  final board = pos.board;
  var score = 0.0;
  if (pos.isCheck) score += 0.35;

  var hanging = 0;
  var legalCaptures = 0;
  for (final (sq, piece) in board.pieces) {
    if (piece.role == .king) continue;
    final attackers = board.attacksTo(sq, piece.color.opposite);
    if (attackers.isEmpty) continue;
    final defenders = board.attacksTo(sq, piece.color);
    if (defenders.isEmpty) {
      hanging++;
    }
  }

  final enemyPieces = board.bySide(pos.turn.opposite);
  for (final targets in pos.legalMoves.values) {
    legalCaptures += targets.intersect(enemyPieces).size;
  }

  score += (hanging * 0.16).clamp(0.0, 0.4);
  score += (legalCaptures * 0.045).clamp(0.0, 0.45);
  return score.clamp(0.0, 1.0);
}

/// Estimates piece coordination balance (White minus Black) in `[-1, 1]`.
double _coordinationScore(Board board) {
  double coordFor(Side side) {
    var defended = 0.0;
    var count = 0;
    for (final (sq, piece) in board.pieces) {
      if (piece.color != side || piece.role == .king) continue;
      count++;
      final defenders = board.attacksTo(sq, side).size;
      if (defenders > 0) {
        defended += math.min(2, defenders) * 0.65;
      }
    }
    if (count == 0) return 0.0;
    return defended / count;
  }

  // Average normalized slightly toward White minus Black so it sits nicely around 0.
  final whiteCoord = coordFor(.white);
  final blackCoord = coordFor(.black);
  return ((whiteCoord - blackCoord) * 1.4).clamp(-1.0, 1.0);
}

int _legalMoveCount(Position pos) {
  var count = 0;
  for (final targets in pos.legalMoves.values) {
    count += targets.size;
  }
  return count;
}

IList<Move> _extractBestMoves({
  required ViewNode parentNode,
  required LocalEval? parentLocalEval,
  required ExternalEval? serverEval,
  required Move playedMove,
}) {
  final parentPos = parentNode.position;
  final result = <Move>[];
  final seenUci = <String>{};

  void addCandidate(Move? move) {
    if (move == null) return;
    final normalized = parentPos.isLegal(move) ? move : parentPos.normalizeMove(move);
    if (!parentPos.isLegal(normalized)) return;
    if (seenUci.add(normalized.uci)) {
      result.add(normalized);
    }
  }

  // 1. Computer analysis variations branching off the parent node (skipping index 0 = mainline).
  for (final child in parentNode.children.skip(1)) {
    if (child.isComputerVariation) {
      addCandidate(child.sanMove.move);
    }
  }

  // 2. Server eval explicit bestMove, if present.
  if (serverEval?.bestMove case final uci?) {
    addCandidate(Move.parse(uci));
  }

  // 3. Local/cloud Stockfish eval on parent node (from live background scan or user analysis).
  final localEval = parentLocalEval ?? parentNode.eval;
  if (localEval != null) {
    for (final pv in localEval.pvs) {
      final first = pv.moves.firstOrNull;
      if (first != null) {
        addCandidate(Move.parse(first));
      }
    }
  }

  // Don't include the played mistake itself as a "best move" if we have alternatives.
  final playedNormalizedUci = parentPos.normalizeMove(playedMove).uci;
  final filtered = result.where((m) => m.uci != playedNormalizedUci).toList();
  return (filtered.isNotEmpty ? filtered : result).take(3).toIList();
}
