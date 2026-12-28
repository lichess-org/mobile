import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';

/// The kind of tactical highlight shown on a square.
///
/// Ordered from lowest to highest display priority.
enum TacticalOverlayKind() {
  undefended,
  trapped,
  pinned,
  checkableKing,
}

/// Which tactical highlights to compute and display.
typedef TacticalOverlayFlags = ({bool undefended, bool pinned, bool checkableKing, bool trapped});

/// Tactical overlay square sets computed for both sides of a position.
typedef TacticalOverlayResult = ({
  ISet<Square> undefended,
  ISet<Square> pinned,
  ISet<Square> checkableKing,
  ISet<Square> trapped,
});

int _pieceValue(Role role) => switch (role) {
  Role.pawn => 1,
  Role.knight => 3,
  Role.bishop => 3,
  Role.rook => 5,
  Role.queen => 9,
  Role.king => 100,
};

/// Computes undefended, pinned, checkable king, and trapped squares for both sides.
///
/// Only the categories requested by [flags] are computed.
TacticalOverlayResult computeTacticalOverlays(Position position, TacticalOverlayFlags flags) {
  final board = position.board;
  return (
    undefended: flags.undefended ? _findUndefendedPieces(board) : const ISetConst({}),
    pinned: flags.pinned ? _findPinnedPieces(board) : const ISetConst({}),
    checkableKing: flags.checkableKing ? _findCheckableKings(position) : const ISetConst({}),
    trapped: flags.trapped ? _findTrappedPieces(position) : const ISetConst({}),
  );
}

/// Maps each flagged square to its single highest-priority [TacticalOverlayKind].
///
/// Priority order: Checkable king > Pinned > Trapped > Undefended.
IMap<Square, TacticalOverlayKind> computeTacticalOverlayBadges(
  Position position,
  TacticalOverlayFlags flags,
) {
  if (!flags.undefended && !flags.pinned && !flags.checkableKing && !flags.trapped) {
    return const IMapConst({});
  }

  final result = computeTacticalOverlays(position, flags);
  final bySquare = <Square, TacticalOverlayKind>{};

  // Insert from lowest to highest priority so higher-priority kinds overwrite lower ones.
  for (final sq in result.undefended) {
    bySquare[sq] = .undefended;
  }
  for (final sq in result.trapped) {
    bySquare[sq] = .trapped;
  }
  for (final sq in result.pinned) {
    bySquare[sq] = .pinned;
  }
  for (final sq in result.checkableKing) {
    bySquare[sq] = .checkableKing;
  }

  return bySquare.lock;
}

/// Non-king pieces (including pawns) with zero same-color defenders.
ISet<Square> _findUndefendedPieces(Board board) {
  final squares = <Square>{};
  for (final side in Side.values) {
    final nonKings = board.bySide(side).diff(board.piecesOf(side, Role.king));
    for (final sq in nonKings.squares) {
      if (board.attacksTo(sq, side).isEmpty) {
        squares.add(sq);
      }
    }
  }
  return squares.toISet();
}

/// Friendly non-king pieces blocking an enemy slider's attack on a king (absolute pin) or on a
/// higher-value friendly piece (relative pin).
ISet<Square> _findPinnedPieces(Board board) {
  final squares = <Square>{};
  final occupied = board.occupied;

  for (final side in Side.values) {
    final enemy = side.opposite;
    final ownPieces = board.bySide(side);
    final enemySliders = board
        .bySide(enemy)
        .intersect(board.bishops.union(board.rooks).union(board.queens));

    for (final sliderSq in enemySliders.squares) {
      final sliderPiece = board.pieceAt(sliderSq);
      if (sliderPiece == null) continue;

      final sliderAttacks = attacks(sliderPiece, sliderSq, occupied);
      final blockers = sliderAttacks.intersect(ownPieces);

      for (final blockerSq in blockers.squares) {
        final blockerPiece = board.pieceAt(blockerSq);
        if (blockerPiece == null || blockerPiece.role == Role.king) continue;

        final blockerValue = _pieceValue(blockerPiece.role);
        final xRayTargets = attacks(
          sliderPiece,
          sliderSq,
          occupied.withoutSquare(blockerSq),
        ).diff(sliderAttacks).intersect(ownPieces);

        for (final targetSq in xRayTargets.squares) {
          final targetPiece = board.pieceAt(targetSq);
          if (targetPiece == null) continue;
          if (targetPiece.role == Role.king || _pieceValue(targetPiece.role) > blockerValue) {
            squares.add(blockerSq);
            break;
          }
        }
      }
    }
  }

  return squares.toISet();
}

/// Kings that are currently in check or could be checked by an enemy pseudo-legal move.
ISet<Square> _findCheckableKings(Position position) {
  final board = position.board;
  final occupied = board.occupied;
  final squares = <Square>{};

  for (final side in Side.values) {
    final kingSq = board.kingOf(side);
    if (kingSq == null) continue;
    final enemy = side.opposite;

    if (board.attacksTo(kingSq, enemy).isNotEmpty ||
        _hasPseudoLegalCheck(position, kingSq, enemy, occupied)) {
      squares.add(kingSq);
    }
  }

  return squares.toISet();
}

bool _hasPseudoLegalCheck(Position position, Square kingSq, Side attacker, SquareSet occupied) {
  final board = position.board;
  final defender = attacker.opposite;
  final defenderPieces = board.bySide(defender);
  final attackerPieces = board.bySide(attacker);
  final sliders = attackerPieces.intersect(board.bishops.union(board.rooks).union(board.queens));

  for (final from in attackerPieces.squares) {
    final piece = board.pieceAt(from);
    if (piece == null) continue;

    final destinations = piece.role == Role.pawn
        ? _pseudoLegalPawnDestinations(position, from, attacker, occupied, defenderPieces)
        : attacks(piece, from, occupied).diff(attackerPieces);

    for (final to in destinations.squares) {
      if (to == kingSq) continue;

      final isEnPassant =
          piece.role == Role.pawn &&
          position.turn == attacker &&
          position.epSquare != null &&
          to == position.epSquare;

      var nextOccupied = occupied.withoutSquare(from).withSquare(to);
      if (isEnPassant) {
        final capturedPawnSq = Square.fromCoords(to.file, from.rank);
        nextOccupied = nextOccupied.withoutSquare(capturedPawnSq);
      }

      // Direct check from the moved piece (accounting for queen/knight pawn promotions).
      if (piece.role == Role.pawn && (to.rank == Rank.first || to.rank == Rank.eighth)) {
        if (attacks(Piece(color: attacker, role: Role.queen), to, nextOccupied).has(kingSq) ||
            attacks(Piece(color: attacker, role: Role.knight), to, nextOccupied).has(kingSq)) {
          return true;
        }
      } else if (piece.role != Role.king && attacks(piece, to, nextOccupied).has(kingSq)) {
        return true;
      }

      // Discovered check from any other enemy sliding piece.
      for (final sliderSq in sliders.squares) {
        if (sliderSq == from) continue;
        final sliderPiece = board.pieceAt(sliderSq);
        if (sliderPiece == null) continue;
        if (attacks(sliderPiece, sliderSq, nextOccupied).has(kingSq)) {
          return true;
        }
      }
    }
  }

  return false;
}

SquareSet _pseudoLegalPawnDestinations(
  Position position,
  Square from,
  Side side,
  SquareSet occupied,
  SquareSet defenderPieces,
) {
  final dir = side == Side.white ? 1 : -1;
  final startRank = side == Side.white ? Rank.second : Rank.seventh;
  var targets = SquareSet.empty;

  final nextRankIndex = from.rank.value + dir;
  if (nextRankIndex >= 0 && nextRankIndex < 8) {
    final oneStep = Square.fromCoords(from.file, Rank.values[nextRankIndex]);
    if (!occupied.has(oneStep)) {
      targets = targets.withSquare(oneStep);
      final doubleRankIndex = from.rank.value + 2 * dir;
      if (from.rank == startRank && doubleRankIndex >= 0 && doubleRankIndex < 8) {
        final twoStep = Square.fromCoords(from.file, Rank.values[doubleRankIndex]);
        if (!occupied.has(twoStep)) {
          targets = targets.withSquare(twoStep);
        }
      }
    }
  }

  var captureSquares = defenderPieces;
  if (position.turn == side && position.epSquare != null) {
    captureSquares = captureSquares.withSquare(position.epSquare!);
  }
  return targets.union(pawnAttacks(side, from).intersect(captureSquares));
}

/// Non-king pieces (including pawns) with zero safe legal moves.
///
/// A destination is safe if it is unattacked, or if it is defended and every enemy attacker has
/// value greater than or equal to the moved piece.
ISet<Square> _findTrappedPieces(Position position) {
  final board = position.board;
  final squares = <Square>{};

  for (final side in Side.values) {
    final sidePos = _positionForSide(position, side);
    if (sidePos == null) continue;

    final nonKings = board.bySide(side).diff(board.piecesOf(side, Role.king));
    for (final from in nonKings.squares) {
      final piece = board.pieceAt(from);
      if (piece == null) continue;

      final legalDestinations = sidePos.legalMovesOf(from);
      if (legalDestinations.isEmpty) {
        squares.add(from);
        continue;
      }

      var hasSafeMove = false;
      for (final to in legalDestinations.squares) {
        if (_isSafeDestination(sidePos, from, to, piece)) {
          hasSafeMove = true;
          break;
        }
      }
      if (!hasSafeMove) {
        squares.add(from);
      }
    }
  }

  return squares.toISet();
}

Position? _positionForSide(Position position, Side side) {
  if (position.turn == side) return position;
  final kingSq = position.board.kingOf(side);
  if (kingSq != null && position.board.attacksTo(kingSq, side.opposite).isNotEmpty) {
    return null;
  }
  return position.copyWith(turn: side, epSquare: null);
}

bool _isSafeDestination(Position sidePos, Square from, Square to, Piece piece) {
  final side = piece.color;
  final enemy = side.opposite;
  final isEnPassant = piece.role == Role.pawn && sidePos.epSquare != null && to == sidePos.epSquare;

  final isPromotion = piece.role == Role.pawn && (to.rank == Rank.first || to.rank == Rank.eighth);
  final movedPiece = isPromotion ? Piece(color: side, role: Role.queen) : piece;
  final movedValue = _pieceValue(movedPiece.role);

  var afterBoard = sidePos.board.removePieceAt(from).setPieceAt(to, movedPiece);
  if (isEnPassant) {
    afterBoard = afterBoard.removePieceAt(Square.fromCoords(to.file, from.rank));
  }

  final enemyAttackers = afterBoard.attacksTo(to, enemy);
  if (enemyAttackers.isEmpty) return true;

  for (final attackerSq in enemyAttackers.squares) {
    final attackerPiece = afterBoard.pieceAt(attackerSq);
    if (attackerPiece != null && _pieceValue(attackerPiece.role) < movedValue) {
      return false;
    }
  }

  // Only attacked by equal-or-higher-value pieces: safe if defended.
  return afterBoard.attacksTo(to, side).isNotEmpty;
}
