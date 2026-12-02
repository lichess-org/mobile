import 'package:dartchess/dartchess.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer.dart';

/// Winning chances loss at or above which a move is a blunder.
const kMoveQualityBlunderThreshold = 0.24;

/// Winning chances loss at or above which a move is a mistake.
const kMoveQualityMistakeThreshold = 0.11;

/// Winning chances loss at or above which a move is an inaccuracy.
const kMoveQualityInaccuracyThreshold = 0.05;

/// Winning chances loss below which a non-best move is excellent.
const kMoveQualityExcellentThreshold = 0.03;

/// Winning chances loss below which a non-best move is strong.
const kMoveQualityStrongThreshold = 0.015;

/// Winning chances at or above which a position is considered winning.
const kMoveQualityWinningThreshold = 0.5;

/// Minimum loss for a winning position thrown away to count as a missed win.
const kMoveQualityMissedWinLossThreshold = 0.15;

/// Gap between the best and second best move for a best move to be brilliant.
const kMoveQualityBrilliantGapThreshold = 0.10;

/// The quality of a move in game analysis.
///
/// Classified from the evaluations before and after the move, the best move
/// suggested by the engine, and whether the move is known theory. The order
/// of the values is roughly worst to best, except [MoveQuality.book] which is
/// neutral: a theoretical move is shown instead of the good/best band it
/// would otherwise fall in.
enum MoveQuality() {
  /// A move that loses a lot of winning chances (loss >= 0.24).
  blunder,

  /// A move that throws away a winning position without losing outright.
  missedWin,

  /// A move that loses a significant amount (0.11 <= loss < 0.24).
  mistake,

  /// A move that loses a small amount (0.05 <= loss < 0.11).
  inaccuracy,

  /// A move played in master theory.
  book,

  /// A move close to the best (0.03 <= loss < 0.05).
  good,

  /// A move very close to the best (0.015 <= loss < 0.03).
  excellent,

  /// A move essentially as good as the best, but not the engine's first choice.
  strong,

  /// The engine's best move.
  best,

  /// The only move that keeps or gains the advantage.
  brilliant;

  /// English label, hardcoded until the feature is stable (see AGENTS.md).
  String get label => switch (this) {
    .blunder => 'Blunder',
    .missedWin => 'Missed win',
    .mistake => 'Mistake',
    .inaccuracy => 'Inaccuracy',
    .book => 'Book move',
    .good => 'Good move',
    .excellent => 'Excellent move',
    .strong => 'Strong move',
    .best => 'Best move',
    .brilliant => 'Brilliant move',
  };

  /// PGN annotation symbol for this quality.
  String get symbol => switch (this) {
    .blunder => '??',
    .missedWin => '?',
    .mistake => '?',
    .inaccuracy => '?!',
    .book => '□',
    .good => '!',
    .excellent => '!',
    .strong => '!',
    .best => '!',
    .brilliant => '!!',
  };

  /// Numeric Annotation Glyph for this quality, when one exists.
  int? get nag => switch (this) {
    .blunder => 4,
    .missedWin => null,
    .mistake => 2,
    .inaccuracy => 6,
    .book => 8,
    .good => 1,
    .excellent => 1,
    .strong => 1,
    .best => 1,
    .brilliant => 3,
  };

  /// Maps a server judgment name (e.g. 'Blunder') to a quality, if known.
  static MoveQuality? fromServerJudgmentName(String? name) {
    if (name == null) return null;
    return switch (name.toLowerCase()) {
      'blunder' => MoveQuality.blunder,
      'missed win' || 'missedwin' || 'missed opportunity' => MoveQuality.missedWin,
      'mistake' => MoveQuality.mistake,
      'inaccuracy' => MoveQuality.inaccuracy,
      'book' || 'book move' || 'theoretical' || 'theory' => MoveQuality.book,
      'good' || 'good move' => MoveQuality.good,
      'excellent' || 'excellent move' => MoveQuality.excellent,
      'strong' || 'strong move' => MoveQuality.strong,
      'best' || 'best move' => MoveQuality.best,
      'brilliant' || 'brilliant move' => MoveQuality.brilliant,
      _ => null,
    };
  }

  /// Maps unambiguous NAGs to a quality.
  ///
  /// NAG 1 ('!') is ambiguous between good/excellent/strong/best, so it maps
  /// to null and the evaluation-based classification decides instead.
  static MoveQuality? fromNags(Iterable<int>? nags) {
    if (nags == null) return null;
    for (final nag in nags) {
      final quality = switch (nag) {
        4 => MoveQuality.blunder,
        2 => MoveQuality.mistake,
        6 => MoveQuality.inaccuracy,
        3 => MoveQuality.brilliant,
        8 => MoveQuality.book,
        _ => null,
      };
      if (quality != null) return quality;
    }
    return null;
  }
}

/// Whether [eval] carries a usable score.
bool _hasEval(Eval? eval) => eval != null && (eval.cp != null || eval.mate != null);

/// Classifies a played move from the evaluations around it.
///
/// [evalBefore] is the evaluation of the position before the move and
/// [evalAfter] the evaluation after it. Both may be local/cloud
/// ([ClientEval], with principal variations) or server ([ExternalEval],
/// score only). [moverSide] is the side that played [playedMove].
///
/// Returns null when there is not enough information to judge the move.
MoveQuality? classifyMoveQuality({
  required Eval? evalBefore,
  required Eval? evalAfter,
  required Move playedMove,
  required Side moverSide,
  bool isBookMove = false,
  String? serverJudgmentName,
  Iterable<int>? nags,
}) {
  final fromServer = MoveQuality.fromServerJudgmentName(serverJudgmentName);
  if (fromServer != null) return fromServer;

  final fromNag = MoveQuality.fromNags(nags);
  if (fromNag != null) return fromNag;

  if (!_hasEval(evalBefore) || !_hasEval(evalAfter)) return null;

  final winBefore = evalBefore!.winningChances(moverSide);
  final winAfter = evalAfter!.winningChances(moverSide);
  final loss = winBefore - winAfter;

  // A theoretical move is shown as such unless it is clearly bad.
  if (isBookMove && loss < kMoveQualityMistakeThreshold) return .book;

  // A winning position thrown away is a missed win, unless the position is
  // now clearly losing by a huge margin, which is a blunder.
  if (winBefore >= kMoveQualityWinningThreshold &&
      winAfter < kMoveQualityWinningThreshold &&
      loss >= kMoveQualityMissedWinLossThreshold) {
    if (evalBefore.mate != null) return .missedWin;
    if (loss < 0.35 || winAfter >= -0.2) return .missedWin;
  }

  if (loss >= kMoveQualityBlunderThreshold) return .blunder;
  if (loss >= kMoveQualityMistakeThreshold) return .mistake;
  if (loss >= kMoveQualityInaccuracyThreshold) return .inaccuracy;

  // Good band: subdivide by whether the move is the engine's best.
  final bestInfo = _bestMoveInfo(evalBefore, playedMove);
  if (bestInfo.isBest == true) {
    if (_isBrilliant(
      evalAfter: evalAfter,
      winBefore: winBefore,
      winAfter: winAfter,
      secondBestGap: bestInfo.secondBestGap,
    )) {
      return .brilliant;
    }
    return .best;
  }
  if (bestInfo.isBest == false) {
    if (loss < kMoveQualityStrongThreshold) return .strong;
    if (loss < kMoveQualityExcellentThreshold) return .excellent;
    return .good;
  }

  // No principal variations (server eval): judge by loss alone.
  if (loss < 0.02) return .excellent;
  return .good;
}

/// Whether [playedMove] is the best move of [evalBefore], and the gap to the
/// second best move when known.
({bool? isBest, double? secondBestGap}) _bestMoveInfo(Eval evalBefore, Move playedMove) {
  if (evalBefore is! ClientEval) return (isBest: null, secondBestGap: null);
  final bestMove = evalBefore.bestMove;
  if (bestMove == null) return (isBest: null, secondBestGap: null);
  final isBest = normalizeUci(playedMove.uci) == normalizeUci(bestMove.uci);
  final bestMoves = evalBefore.bestMoves;
  final secondBestGap = bestMoves.length >= 2
      ? bestMoves[0].winningChances - bestMoves[1].winningChances
      : null;
  return (isBest: isBest, secondBestGap: secondBestGap);
}

/// Whether a best move is brilliant: clearly better than the alternatives,
/// or the only move that wins or does not lose.
bool _isBrilliant({
  required Eval evalAfter,
  required double winBefore,
  required double winAfter,
  required double? secondBestGap,
}) {
  if (secondBestGap != null && secondBestGap >= kMoveQualityBrilliantGapThreshold) return true;
  // The only move that turns a bad position into a winning one.
  if (winBefore < 0.2 && winAfter > 0.4) return true;
  // A short forced mate found from a non-winning position.
  final mate = evalAfter.mate;
  if (mate != null && mate.abs() <= 3 && winBefore < kMoveQualityWinningThreshold) {
    return true;
  }
  return false;
}

/// Classifies the move that leads to [branch], given the evaluation before it.
MoveQuality? qualityForBranch({
  required ViewBranch branch,
  required Eval? evalBefore,
  bool isBookMove = false,
}) {
  final evalAfter = branch.eval ?? branch.serverEval;
  return classifyMoveQuality(
    evalBefore: evalBefore,
    evalAfter: evalAfter,
    playedMove: branch.sanMove.move,
    moverSide: branch.position.turn.opposite,
    isBookMove: isBookMove,
    nags: branch.nags,
  );
}

/// Classifies the move at [path] in [root], or null at the root position.
MoveQuality? qualityForPath({
  required ViewRoot root,
  required UciPath path,
  bool isBookMove = false,
}) {
  if (path.isEmpty) return null;
  final branches = root.branchesOn(path).toList();
  if (branches.isEmpty) return null;
  final branch = branches.last;
  final parentBranch = branches.length >= 2 ? branches[branches.length - 2] : null;
  final evalBefore = parentBranch != null
      ? (parentBranch.eval ?? parentBranch.serverEval)
      : root.eval;
  return qualityForBranch(branch: branch, evalBefore: evalBefore, isBookMove: isBookMove);
}

/// Whether [playedMove] is played in the master database for [entry].
bool isBookMoveFromExplorer(OpeningExplorerEntry? entry, Move playedMove) {
  if (entry == null) return false;
  final uci = normalizeUci(playedMove.uci);
  return entry.moves.any((move) => normalizeUci(move.uci) == uci);
}
