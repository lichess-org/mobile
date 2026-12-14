import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:material_ui/material_ui.dart';

const _kThrottle = Duration(milliseconds: 350);

const _kThrottleAfterExplorerMove = Duration(milliseconds: 50);

/// A position to request from the opening explorer or the tablebase.
typedef ExplorerRequest = ({String fen, Variant variant});

ExplorerRequest _requestOf(Position position) =>
    (fen: position.fen, variant: Variant.fromRule(position.rule));

/// Throttles the requests of an explorer view: the position is requested immediately, unless the
/// previous one was shown within a short waiting period. The waiting period depends on the kind of
/// interaction (stepping through moves vs interacting directly with the explorer).
///
/// While [isThrottled], the view watches no provider, so that the provider of the previous position
/// is disposed, aborting its request.
mixin ExplorerRequestThrottle<T extends StatefulWidget> on State<T> {
  /// The position shown by [widget].
  Position positionOf(T widget);

  /// The position requested, which lags behind the shown one while throttled.
  late ExplorerRequest requested = _requestOf(positionOf(widget));

  /// Whether the request of the shown position is throttled.
  bool get isThrottled => requested != _requestOf(positionOf(widget));

  Timer? _throttleTimer;
  bool _isExplorerMove = false;

  /// To be called when a move is selected in the explorer.
  void onExplorerMoveSelected() {
    _isExplorerMove = true;
  }

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    final request = _requestOf(positionOf(widget));
    if (request == _requestOf(positionOf(oldWidget))) return;

    final wasThrottling = _throttleTimer?.isActive ?? false;
    _throttleTimer?.cancel();
    if (!wasThrottling) requested = request;
    _throttleTimer = Timer(_isExplorerMove ? _kThrottleAfterExplorerMove : _kThrottle, () {
      if (mounted && requested != request) setState(() => requested = request);
    });
    _isExplorerMove = false;
  }

  @override
  void dispose() {
    _throttleTimer?.cancel();
    super.dispose();
  }
}
