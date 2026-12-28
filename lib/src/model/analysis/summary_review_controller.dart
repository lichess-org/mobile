import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_chart_data.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';

/// Active summary review selection for displaying arrows on the analysis board.
class const SummaryReviewState({
  final Side? side,
  final SummaryMoveCategory? category,
  final int index = 0,
  final SummaryReviewMove? activeMove,
  final UciPath? pinnedPath,
}) {
  static const empty = SummaryReviewState();

  bool isActive(Side s, SummaryMoveCategory c) => side == s && category == c && activeMove != null;

  /// Returns `1`-based label like `2/9` when [s] and [c] are active and have multiple matches.
  String? progressLabel(Side s, SummaryMoveCategory c, int total) {
    if (!isActive(s, c) || total == 0) return null;
    return '${index + 1}/$total';
  }
}

/// Manages clickable summary row cycling and temporary review arrows per [EvaluationContext].
final summaryReviewControllerProvider = NotifierProvider.autoDispose
    .family<SummaryReviewController, SummaryReviewState, EvaluationContext>(
      SummaryReviewController.new,
      name: 'SummaryReviewControllerProvider',
    );

class SummaryReviewController(final EvaluationContext context)
    extends Notifier<SummaryReviewState> {
  @override
  SummaryReviewState build() => SummaryReviewState.empty;

  /// Selects [category] for [side] and cycles to the next matching move if already selected.
  ///
  /// Returns the selected [SummaryReviewMove] so the caller can jump to [SummaryReviewMove.beforeNodeIndex]
  /// and pin the resulting path.
  SummaryReviewMove? tapCategory({
    required Side side,
    required SummaryMoveCategory category,
    required IList<SummaryReviewMove> moves,
  }) {
    if (moves.isEmpty) {
      state = SummaryReviewState.empty;
      return null;
    }

    final nextIndex = (state.side == side && state.category == category)
        ? (state.index + 1) % moves.length
        : 0;
    final selected = moves[nextIndex];
    state = SummaryReviewState(
      side: side,
      category: category,
      index: nextIndex,
      activeMove: selected,
      pinnedPath: state.pinnedPath,
    );
    return selected;
  }

  /// Records the path right before the reviewed move once the controller jumps there.
  void pinPath(UciPath path) {
    if (state.activeMove == null) return;
    state = SummaryReviewState(
      side: state.side,
      category: state.category,
      index: state.index,
      activeMove: state.activeMove,
      pinnedPath: path,
    );
  }

  /// Clears review selection and temporary arrows.
  void clear() {
    if (state.activeMove != null || state.pinnedPath != null) {
      state = SummaryReviewState.empty;
    }
  }

  /// Automatically clears review arrows when the user navigates away from the pinned position.
  void syncWithCurrentPath(UciPath currentPath) {
    final pinned = state.pinnedPath;
    if (pinned != null && pinned != currentPath) {
      state = SummaryReviewState.empty;
    }
  }
}
