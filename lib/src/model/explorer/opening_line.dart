
import 'package:dartchess/dartchess.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';

/// A validated opening line replayed from the bundled UCI moves.
class const OpeningLine({required final Position position, required final String pgn}) {
  factory fromOpening(FullOpening opening) {
    final trimmedUci = opening.uciMoves.trim();

    if (trimmedUci.isEmpty) {
      throw const FormatException('The opening has no moves.');
    }

    final uciMoves = trimmedUci.split(RegExp(r'\s+'));

    Position position = Chess.fromSetup(Setup.standard);
    final pgnTokens = <String>[];

    for (final uci in uciMoves) {
      final move = Move.parse(uci);
      if (move == null || !position.isLegal(move)) {
        throw FormatException('Invalid opening move: $uci');
      }

      final moveNumber = position.fullmoves;
      final isWhiteMove = position.turn == Side.white;
      final (nextPosition, san) = position.makeSan(move);

      pgnTokens.addAll([
        if (isWhiteMove) '$moveNumber.' else if (pgnTokens.isEmpty) '$moveNumber...',
        san,
      ]);

      position = nextPosition;
    }

    if (fenToEpd(position.fen) != fenToEpd(opening.fen)) {
      throw const FormatException('The opening moves do not match the stored position.');
    }

    return OpeningLine(position: position, pgn: pgnTokens.join(' '));
  }
}
