import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';

part 'work.freezed.dart';

typedef EvalResult = (EvalWork, LocalEval);

/// A position to evaluate, and the settings to evaluate it with.
@freezed
sealed class const EvalWork._() with _$EvalWork {
  const factory({
    /// Identifier to associate this work with a game, puzzle, etc.
    required StringId id,

    required Variant variant,
    required int threads,

    /// The path in the position tree. Nullable for contexts without a tree (e.g., offline games).
    UciPath? path,

    /// How long the engine may search.
    required Duration searchTime,

    /// The number of principal variations to compute.
    required int multiPv,

    /// Whether to pretend it is the opposite side's turn.
    required bool threatMode,

    bool? isDeeper,
    required Position initialPosition,
    required IList<Step> steps,
  }) = _EvalWork;

  /// The position to evaluate.
  Position get position => steps.lastOrNull?.position ?? initialPosition;

  IList<UCIMove> get uciMoves => IList([
    for (final (i, step) in steps.indexed)
      (i == 0 ? initialPosition : steps[i - 1].position).normalizeMove(step.sanMove.move).uci,
  ]);

  /// Cached eval for the work position.
  ClientEval? get evalCache => steps.lastOrNull?.eval;
}

@freezed
sealed class const Step._() with _$Step {
  const factory({required Position position, required SanMove sanMove, ClientEval? eval}) = _Step;

  factory fromNode(Branch node) {
    return Step(position: node.position, sanMove: node.sanMove, eval: node.eval);
  }
}
