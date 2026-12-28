import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:collection/collection.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

part 'eval.freezed.dart';
part 'eval.g.dart';

final _logger = Logger('Eval');

/// Base class for evals.
sealed class const Eval() {
  /// The centipawn score.
  int? get cp;

  /// The mate score.
  int? get mate;

  /// The string to display the eval
  String get evalString => _evalString(cp, mate);

  /// The winning chances for the given [Side].
  ///
  /// 1  = infinitely winning
  /// -1 = infinitely losing
  double winningChances(Side side) => _toPov(side, _toWhiteWinningChances(cp, mate));

  /// The difference, in winning chances, between two [Eval]s.
  ///
  /// 1  = e1 is infinitely better than e2
  /// -1 = e1 is infinitely worse  than e2
  static double winningChancesPovDiff(Side side, Eval e1, Eval e2) =>
      (e1.winningChances(side) - e2.winningChances(side)) / 2;
}

/// The eval from the client side, either from the cloud or the local engine.
sealed class const ClientEval({
  /// The position for which the eval was computed.
  required final Position position,

  /// The depth of the search.
  required final int depth,

  /// The number of nodes searched.
  required final int nodes,

  /// The principal variations.
  required final IList<PvData> pvs,
}) extends Eval {
  /// The best move.
  Move? get bestMove {
    final uci = pvs.firstOrNull?.moves.firstOrNull;
    if (uci == null) return null;
    return Move.parse(uci);
  }

  /// The best moves with their winning chances.
  IList<MoveWithWinningChances> get bestMoves => pvs
      .where((e) => e.moves.isNotEmpty)
      .map((e) => e._firstMoveWithWinningChances(position.turn))
      .nonNulls
      .sorted((a, b) => b.winningChances.compareTo(a.winningChances))
      .toIList();
}

/// The eval coming from other Lichess clients, served from the network.
@freezed
// ignore: freezed_missing_private_empty_constructor
sealed class const CloudEval._({
  required super.position,
  required super.depth,
  required super.nodes,
  required super.pvs,
}) extends ClientEval with _$CloudEval {
  const factory({
    required Position position,
    required int depth,
    required int nodes,
    required IList<PvData> pvs,
  }) = _CloudEval;

  @override
  int? get cp => pvs[0].cp;

  @override
  int? get mate => pvs[0].mate;
}

/// The eval from the local engine.
@freezed
// ignore: freezed_missing_private_empty_constructor
sealed class const LocalEval._({
  required super.position,
  required super.depth,
  required super.nodes,
  required super.pvs,
}) extends ClientEval with _$LocalEval {
  const factory({
    required Position position,
    required int depth,
    required int nodes,
    required IList<PvData> pvs,
    required int millis,
    required Duration searchTime,
    required bool threatMode,
    int? cp,
    int? mate,
  }) = _LocalEval;

  double get knps => nodes / millis;

  bool isBetter(LocalEval other) =>
      depth > other.depth || (depth == other.depth && nodes > other.nodes);
}

/// The eval from an external engine, typically Lichess server side Stockfish.
@Freezed(fromJson: true, toJson: true)
sealed class const ExternalEval._() extends Eval with _$ExternalEval {
  const factory({
    required int? cp,
    required int? mate,
    int? depth,
    UCIMove? bestMove,
    String? variation,
    ({String name, String comment})? judgment,
  }) = _ExternalEval;

  /// Whether this eval has a valid cp or mate value.
  ///
  /// While the server analysis is still pending, the eval may be null.
  bool get hasEval => cp != null || mate != null;

  factory fromPgnEval(PgnEvaluation eval) {
    return ExternalEval(
      cp: eval.pawns != null ? cpFromPawns(eval.pawns!) : null,
      mate: eval.mate,
      depth: eval.depth,
    );
  }

  factory fromJson(Map<String, dynamic> json) => _$ExternalEvalFromJson(json);
}

@freezed
sealed class const PvData._() with _$PvData {
  const factory({required IList<UCIMove> moves, int? mate, int? cp}) = _PvData;

  String get evalString => _evalString(cp, mate);

  double winningChances(Side side) => _toPov(side, _toWhiteWinningChances(cp, mate));

  Side? get winningSide {
    if (mate != null) {
      return mate! > 0 ? Side.white : Side.black;
    } else if (cp != null) {
      return cp! > 0 ? Side.white : Side.black;
    } else {
      return null;
    }
  }

  List<String> sanMoves(Position fromPosition) {
    Position pos = fromPosition;
    final List<String> res = [];
    for (final uciMove in moves.sublist(0, math.min(12, moves.length))) {
      final move = Move.parse(uciMove);
      final movesString = moves.join(' ');
      if (move == null) {
        LichessBinding.instance.firebaseCrashlytics.recordError(
          'Invalid UCI move: "$uciMove" in PV: $movesString for position: ${pos.fen} rule: ${pos.rule}',
          null,
          reason: 'Failed to parse UCI move from PV',
        );
        _logger.warning(
          'Invalid UCI move: "$uciMove" in PV: $movesString for position: ${pos.fen}',
        );
        break;
      }
      if (!pos.isLegal(move)) {
        // Stockfish can occasionally emit PV moves that become illegal in the resulting position
        // due to transposition table hash collisions. This is expected engine behavior; just
        // truncate the PV here.
        _logger.warning('Illegal move: $uciMove in PV: $movesString for position: ${pos.fen}');
        break;
      }
      final (newPos, san) = pos.makeSanUnchecked(move);
      res.add(san);
      pos = newPos;
    }
    return res;
  }

  MoveWithWinningChances? _firstMoveWithWinningChances(Side sideToMove) {
    final uciMove = (moves.isNotEmpty) ? Move.parse(moves.first) : null;
    return (uciMove != null)
        ? (move: uciMove, winningChances: _toPov(sideToMove, _toWhiteWinningChances(cp, mate)))
        : null;
  }
}

typedef MoveWithWinningChances = ({Move move, double winningChances});

ISet<Shape> moveShapes({
  required Move move,
  required Color color,
  required Side sideToMove,
  required PieceAssets pieceAssets,
  double scale = 1.0,
}) => switch (move) {
  NormalMove(from: _, to: _, promotion: final promRole) => {
    Arrow(color: color, orig: move.from, dest: move.to, scale: scale),
    if (promRole != null)
      PieceShape(
        color: color,
        orig: move.to,
        pieceAssets: pieceAssets,
        piece: Piece(color: sideToMove, role: promRole),
      ),
  }.toISet(),
  DropMove(:final role, to: _) => {
    Circle(color: color, orig: move.to, scale: scale),
    PieceShape(
      color: color,
      orig: move.to,
      pieceAssets: pieceAssets,
      opacity: 0.5,
      piece: Piece(color: sideToMove, role: role),
    ),
  }.toISet(),
};

ISet<Shape> computeBestMoveShapes(
  IList<MoveWithWinningChances> moves,
  Side sideToMove,
  PieceAssets pieceAssets, {

  /// Color for the best move arrow (index 0)
  required Color bestMoveColor,

  /// Color for the next best moves arrows (when Stockfish MultiPv > 1)
  required Color nextBestMovesColor,
}) {
  // Scale down moves with index > 0 both by their rank (so 2nd, 3rd, 4th... are progressively
  // thinner even when evaluations are close) and by how much worse their winning chances are.
  double scaleArrowAgainstBestMove(int index) {
    const minScale = 0.15;
    const rankScales = [1.0, 0.72, 0.50, 0.35, 0.24];
    const winningDiffScaleFactor = 2.5;

    final rankScale = index < rankScales.length ? rankScales[index] : minScale;
    final bestMove = moves[0];
    final winningDiffComparedToBestMove = bestMove.winningChances - moves[index].winningChances;
    // Force minimum scale if the best move is significantly better than this move
    final evalScale = winningDiffComparedToBestMove > 0.3
        ? minScale
        : clampDouble(
            math.max(minScale, 1.0 - winningDiffScaleFactor * winningDiffComparedToBestMove),
            0,
            1,
          );
    return math.max(minScale, math.min(rankScale, evalScale));
  }

  return ISet(
    moves
        .mapIndexed((i, m) {
          final move = m.move;
          // Same colors as in the Web UI with a slightly different opacity
          // The best move has a different color than the other moves
          final color = (i == 0) ? bestMoveColor : nextBestMovesColor;

          return moveShapes(
            move: move,
            color: color,
            scale: scaleArrowAgainstBestMove(i),
            sideToMove: sideToMove,
            pieceAssets: pieceAssets,
          );
        })
        .expand((e) => e),
  );
}

/// Computes follow-up arrow shapes (plies 2..[maxSteps]) for the single best [PvData] line.
///
/// The first move of the line is omitted because [computeBestMoveShapes] already draws it.
/// Stops early if a PV move fails to parse or is illegal in the resulting position.
ISet<Shape> computeBestMovePvShapes(
  PvData pv,
  Position fromPosition,
  PieceAssets pieceAssets, {
  required Color bestMoveColor,
  required Color opponentReplyColor,
  int maxSteps = 3,
}) {
  if (pv.moves.length < 2 || maxSteps < 2) return const ISetConst({});

  const stepScales = [1.0, 0.72, 0.48, 0.34];
  final shapes = <Shape>{};
  var pos = fromPosition;
  final limit = math.min(maxSteps, pv.moves.length);

  for (var i = 0; i < limit; i++) {
    final move = Move.parse(pv.moves[i]);
    if (move == null || !pos.isLegal(move)) break;

    if (i > 0) {
      final isSameSide = i.isEven;
      final baseColor = isSameSide ? bestMoveColor : opponentReplyColor;
      final opacityFactor = isSameSide ? 0.72 : 0.85;
      final color = baseColor.withValues(alpha: baseColor.a * opacityFactor);
      final scale = i < stepScales.length ? stepScales[i] : 0.25;

      shapes.addAll(
        moveShapes(
          move: move,
          color: color,
          scale: scale,
          sideToMove: pos.turn,
          pieceAssets: pieceAssets,
        ),
      );
    }

    pos = pos.playUnchecked(move);
  }

  return shapes.toISet();
}

double cpToPawns(int cp) => cp / 100;

int cpFromPawns(double pawns) => (pawns * 100).round();

double _cpWinningChances(int cp) => _rawWinningChances(math.min(math.max(-1000, cp), 1000));

double _mateWinningChances(int mate) {
  final cp = (21 - math.min(10, mate.abs())) * 100;
  final signed = cp * (mate > 0 ? 1 : -1);
  return _rawWinningChances(signed);
}

double _toPov(Side side, double diff) => side == Side.white ? diff : -diff;

double _rawWinningChances(num cp) {
  // https://github.com/lichess-org/lila/pull/11148
  const multiplier = -0.00368208;
  return 2 / (1 + math.exp(multiplier * cp)) - 1;
}

/// Maximum absolute centipawn value displayed in evaluations.
///
/// Values above this magnitude (e.g. tablebase scores like +200) are clamped
/// to +/-99 pawns when rendered, since such large advantages have little
/// practical value for human consumption. Mate scores are unaffected.
const int _maxDisplayedCp = 9900;

String _evalString(int? cp, int? mate) {
  if (cp != null) {
    final clamped = cp.clamp(-_maxDisplayedCp, _maxDisplayedCp);
    final e = cpToPawns(clamped);
    final s = e.toStringAsFixed(1);
    if (s == '0.0' || s == '-0.0') {
      return '0.0';
    }
    return e > 0 ? '+$s' : s;
  } else if (mate != null) {
    return '#$mate';
  } else {
    return '-';
  }
}

double _toWhiteWinningChances(int? cp, int? mate) {
  if (mate != null) {
    return _mateWinningChances(mate);
  } else if (cp != null) {
    return _cpWinningChances(cp);
  } else {
    return 0;
  }
}
