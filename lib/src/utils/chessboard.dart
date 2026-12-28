import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/widgets.dart';

/// Computes the set of squares that should have an atomic explosion animation
/// after [move] was played from [positionBefore].
///
/// Returns `null` if [positionBefore] is not an atomic position, [move] is
/// null, or the move was not a capture (no explosion occurs).
Set<Square>? atomicExplosionSquares(Position positionBefore, Move? move) {
  if (move == null || positionBefore is! Atomic) return null;
  final squareSet = positionBefore.explosionSquares(move);
  return squareSet.isEmpty ? null : squareSet.squares.toSet();
}

/// Preload piece images from the specified [PieceSet] into Chessground's image cache.
///
/// This method clears the cache before loading the images.
Future<void> precachePieceImages(PieceSet pieceSet) {
  ChessgroundImages.instance.clear();
  return loadPieceImages(pieceSet);
}

/// Loads the images of [pieceSet] that are neither in Chessground's image cache nor being loaded.
Future<void> loadPieceImages(PieceSet pieceSet) async {
  try {
    final devicePixelRatio =
        WidgetsBinding.instance.platformDispatcher.implicitView?.devicePixelRatio ?? 1.0;

    await Future.wait([
      for (final asset in pieceSet.assets.values)
        ChessgroundImages.instance.load(asset, devicePixelRatio: devicePixelRatio),
    ]);
  } catch (e) {
    debugPrint('Failed to preload piece images: $e');
  }
}
