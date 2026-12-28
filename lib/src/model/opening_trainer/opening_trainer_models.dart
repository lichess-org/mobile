import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:meta/meta.dart';

/// How the user chooses which side to drill for an opening.
enum OpeningTrainerSideChoice() {
  auto,
  white,
  black,
  both;

  String get label => switch (this) {
    .auto => 'Auto',
    .white => 'White',
    .black => 'Black',
    .both => 'Both',
  };
}

/// Optional Opening Explorer source for opponent replies while inside the opening.
enum OpeningExplorerSource() {
  off,
  masters,
  lichess;

  String get label => switch (this) {
    .off => 'Line only',
    .masters => 'Masters DB',
    .lichess => 'Lichess DB',
  };
}

enum OpeningTrainerPhase() {
  inBook,
  outOfBook,
  evaluatingUserMove,
  computerThinking,
  computingBestMove,
  gameOver,
}

enum OpeningTrainerFeedback() {
  none,
  good,
  incorrect,
  sawBestMove,
  outOfBookTransition,
  explorerDeviation,
}

/// A single named opening line loaded from `assets/chess_openings.db`.
@immutable
class const OpeningLine({
  required final String eco,
  required final String name,
  required final String epd,
  required final String pgnMoves,
  required final String uciMoves,
}) {
  /// Stable identifier combining ECO code and exact move sequence.
  String get id => '$eco|$uciMoves';

  /// The family name (text before the first `:`, or the full name).
  String get familyName {
    final idx = name.indexOf(':');
    return idx == -1 ? name.trim() : name.substring(0, idx).trim();
  }

  /// The variation name (text after the first `:`), or `null` for a root family entry.
  String? get variationName {
    final idx = name.indexOf(':');
    if (idx == -1) return null;
    final sub = name.substring(idx + 1).trim();
    return sub.isEmpty ? null : sub;
  }

  /// UCI move tokens in order.
  IList<UCIMove> get uciList {
    final trimmed = uciMoves.trim();
    if (trimmed.isEmpty) return const IListConst([]);
    return trimmed.split(RegExp(r'\s+')).lock;
  }

  /// Number of half-moves (plies) in this opening line.
  int get plyCount => uciList.length;

  /// Full move count rounded up (e.g. 3 plies -> 2 moves).
  int get moveCount => (plyCount + 1) ~/ 2;

  /// Suggested side to train: the side that played the final move of the line.
  Side get suggestedSide => plyCount.isOdd ? Side.white : Side.black;

  /// Resolves [choice] into a concrete starting [Side] for a drill session.
  Side resolveSide(OpeningTrainerSideChoice choice) => switch (choice) {
    .auto => suggestedSide,
    .white => Side.white,
    .black => Side.black,
    .both => suggestedSide,
  };

  /// Display label combining ECO code and full opening name.
  String get displayTitle => eco.isNotEmpty ? '$eco $name' : name;

  /// Builds a minimal PGN string with opening headers and mainline moves.
  String toPgn() {
    final buffer = StringBuffer();
    if (eco.isNotEmpty) {
      buffer.writeln('[ECO "$eco"]');
    }
    if (name.isNotEmpty) {
      buffer.writeln('[Opening "${name.replaceAll('"', r'\"')}"]');
    }
    if (buffer.isNotEmpty) {
      buffer.writeln();
    }
    buffer.write(pgnMoves.trim());
    return buffer.toString();
  }

  /// Parses [uciMoves] into legal [Move] objects starting from the initial standard position.
  IList<Move> parseMoves() {
    Position pos = Chess.initial;
    final parsed = <Move>[];
    for (final uci in uciList) {
      final move = Move.parse(uci);
      if (move == null || !pos.isLegal(move)) break;
      parsed.add(move);
      pos = pos.playUnchecked(move);
    }
    return parsed.lock;
  }

  /// Converts a [FullOpening] into an [OpeningLine].
  factory fromFullOpening(FullOpening opening) => OpeningLine(
    eco: opening.eco,
    name: opening.name,
    epd: opening.fen,
    pgnMoves: opening.pgnMoves,
    uciMoves: opening.uciMoves,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is OpeningLine && other.id == id);

  @override
  int get hashCode => id.hashCode;
}

/// Group of [OpeningLine] variations sharing a parent [familyName].
@immutable
class const OpeningFamily({
  required final String name,
  required final String ecoRange,
  required final IList<OpeningLine> lines,
}) {
  /// The first ECO volume letter (A–E) represented in this family.
  String get volumeLetter => lines.isEmpty ? '' : lines.first.eco.substring(0, 1);

  /// Distinct ECO volume letters present across [lines].
  ISet<String> get volumes => {
    for (final line in lines)
      if (line.eco.isNotEmpty) line.eco.substring(0, 1),
  }.lock;
}

/// One ply entry stored in the opening trainer session history.
@immutable
class const OpeningMoveEntry({
  required final Position position,
  final Move? lastMove,
  final String? san,
});

/// Configuration passed when launching an opening training session.
@immutable
class const OpeningTrainerArgs({
  required final OpeningLine line,
  required final Side side,
  final OpeningTrainerSideChoice sideChoice = .auto,
  final OpeningExplorerSource explorerSource = .off,
  final bool startInPreview = false,
}) {
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OpeningTrainerArgs &&
          other.line == line &&
          other.side == side &&
          other.sideChoice == sideChoice &&
          other.explorerSource == explorerSource &&
          other.startInPreview == startInPreview);

  @override
  int get hashCode => Object.hash(line, side, sideChoice, explorerSource, startInPreview);
}

/// Snapshot of the book portion summary displayed when leaving book or completing the line.
@immutable
class const OpeningBookSummary({
  required final int totalUserPlies,
  required final int cleanPlies,
  required final int mistakes,
  required final bool deviatedByExplorer,
}) {
  /// Percentage of user book moves solved cleanly on the first attempt without mistakes or reveal.
  double get accuracy => totalUserPlies == 0 ? 100.0 : (cleanPlies / totalUserPlies) * 100.0;

  int get roundedAccuracy => accuracy.round();
}
