import 'dart:async';

import 'package:collection/collection.dart';
import 'package:dartchess/dartchess.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_summary.dart';
import 'package:lichess_mobile/src/model/analysis/common_analysis_state.dart';
import 'package:lichess_mobile/src/model/analysis/opening_explorer_mixin.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_preferences.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_repository.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/socket.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_mixin.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/service/move_feedback.dart';
import 'package:lichess_mobile/src/utils/json.dart';
import 'package:lichess_mobile/src/utils/rate_limit.dart';
import 'package:logging/logging.dart';

part 'broadcast_analysis_controller.freezed.dart';

final _logger = Logger('BroadcastAnalysisController');

typedef BroadcastAnalysisControllerParams = ({BroadcastRoundId roundId, BroadcastGameId gameId});

/// A provider for [BroadcastAnalysisController].
final broadcastAnalysisControllerProvider = AsyncNotifierProvider.autoDispose
    .family<BroadcastAnalysisController, BroadcastAnalysisState, BroadcastAnalysisControllerParams>(
      BroadcastAnalysisController.new,
      name: 'BroadcastAnalysisControllerProvider',
    );

class BroadcastAnalysisController(final BroadcastAnalysisControllerParams params)
    extends AsyncNotifier<BroadcastAnalysisState>
    with EngineEvaluationMixin, OpeningExplorerMixin<BroadcastAnalysisState>
    implements PgnTreeNotifier {
  static Uri broadcastSocketUri(BroadcastRoundId broadcastRoundId) =>
      Uri(path: 'study/$broadcastRoundId/socket/v6');

  AppLifecycleListener? _appLifecycleListener;
  StreamSubscription<SocketEvent>? _subscription;
  StreamSubscription<void>? _socketOpenSubscription;

  late SocketClient _socketClient;

  /// Whether the board jumped to a new live move that is not evaluated yet, see [_reloadPgn].
  bool _isEvalPending = false;

  late Root _root;

  final _syncDebouncer = Debouncer(const Duration(milliseconds: 150));

  Object? _key = Object();

  @override
  @protected
  SocketClient get socketClient => _socketClient;

  @override
  @protected
  Root get positionTree => _root;

  @override
  Future<BroadcastAnalysisState> build() async {
    ref.onDispose(() {
      _key = null;
      _subscription?.cancel();
      _socketOpenSubscription?.cancel();
      _appLifecycleListener?.dispose();
      _syncDebouncer.cancel();
    });

    _socketClient = ref
        .watch(socketPoolProvider)
        .open(BroadcastAnalysisController.broadcastSocketUri(params.roundId));

    _subscription = _socketClient.stream.listen(_handleSocketEvent);

    _socketOpenSubscription = _socketClient.connectedStream.listen((_) {
      if (!ref.mounted) return;
      _requestPendingEval();
      if (state.value?.isNewOrOngoing == true) {
        _syncDebouncer(() {
          _reloadPgn();
        });
      }
    });

    _appLifecycleListener = AppLifecycleListener(
      onResume: () {
        if (!ref.mounted) return;
        if (state.value?.isNewOrOngoing == true) {
          _syncDebouncer(() {
            _reloadPgn();
          });
        }
      },
    );

    late BroadcastGamePgnWithAnalysisSummary pgnWithAnalysisSummary;
    Future<void> connection;
    do {
      connection = _socketClient.firstConnection;
      await connection;
      pgnWithAnalysisSummary = await ref
          .read(broadcastRepositoryProvider)
          .getGamePgn(params.roundId, params.gameId);
      // The socket was closed meanwhile: moves may have been missed, so load the game again.
    } while (connection != _socketClient.firstConnection);

    final game = PgnGame.parsePgn(pgnWithAnalysisSummary.pgn);
    final pgnHeaders = IMap(game.headers);
    final rootComments = IList(game.comments.map((c) => PgnComment.fromPgn(c)));

    _root = Root.fromPgnGame(game, isLichessAnalysis: true);
    final currentPath = _root.mainlinePath;
    final currentNode = _root.nodeAt(currentPath);
    final lastMove = _root.branchAt(currentPath)?.sanMove.move;

    // don't use ref.watch here: we don't want to invalidate state when the
    // analysis preferences change
    final prefs = ref.read(broadcastPreferencesProvider);

    final initialBranchOpening = currentBranchOpeningAt(currentPath);

    final broadcastState = BroadcastAnalysisState(
      id: params.gameId,
      currentPath: currentPath,
      broadcastPath: currentPath,
      isOnMainline: _root.isOnMainline(currentPath),
      root: _root.view,
      currentNode: AnalysisCurrentNode.fromNode(currentNode),
      currentBranchOpening: initialBranchOpening,
      pgnHeaders: pgnHeaders,
      pgnRootComments: rootComments,
      lastMove: lastMove,
      pov: Side.white,
      isServerAnalysisEnabled: prefs.enableServerAnalysis,
      clocks: _getClocks(currentPath),
      analysisSummary: pgnWithAnalysisSummary.analysisSummary,
      acplChartData: _makeAcplChartData(),
    );

    // We need to define the state value in the build method because `sendEvalGetEvent` and
    // `debouncedStartEngineEval` require the state to have a value.
    state = AsyncData(broadcastState);

    if (state.requireValue.isEngineAvailable(evaluationPrefs)) {
      requestEval();
    }

    return broadcastState;
  }

  /// Reopens the socket of the round if another screen took it.
  ///
  /// The app has a single active socket. Opening a game of another round closes this one, but this
  /// controller is kept alive by its screen, further down in the navigation stack: [build], which
  /// opens the socket, doesn't run again when coming back. Without this the board stays frozen.
  ///
  /// The moves missed in the meantime are loaded by [_reloadPgn] once the socket is connected.
  ///
  /// The screen must only call this while it is the top route: it would otherwise take the socket
  /// from the screen on top of it.
  void reopenSocketIfNeeded() {
    // The load failed: neither the reconnection nor the socket events would load it again.
    if (state.hasError && !state.hasValue && !state.isLoading) {
      ref.invalidateSelf();
      return;
    }

    final pool = ref.read(socketPoolProvider);
    if (pool.currentClient.route != _socketClient.route) {
      // The client is the same as before, so the stream subscriptions are still valid.
      pool.open(_socketClient.route);
    }
  }

  Future<void> _reloadPgn() async {
    if (!state.hasValue) return;
    final key = _key;

    final BroadcastGamePgnWithAnalysisSummary pgnWithAnalysisSummary = await ref
        .read(broadcastRepositoryProvider)
        .getGamePgn(params.roundId, params.gameId);

    // check provider is still mounted
    if (key == _key) {
      final curState = state.requireValue;
      final wasOnLivePath = curState.broadcastLivePath == curState.currentPath;
      final game = PgnGame.parsePgn(pgnWithAnalysisSummary.pgn);
      final pgnHeaders = IMap(game.headers);
      final rootComments = IList(game.comments.map((c) => PgnComment.fromPgn(c)));

      final newRoot = Root.fromPgnGame(game, isLichessAnalysis: true);

      final broadcastPath = newRoot.mainlinePath;
      final lastMove = wasOnLivePath
          ? newRoot.branchAt(broadcastPath)?.sanMove.move
          : curState.lastMove;

      newRoot.merge(_root);

      _root = newRoot;

      final newCurrentPath = wasOnLivePath ? broadcastPath : curState.currentPath;
      final newCurrentNode = wasOnLivePath
          ? AnalysisCurrentNode.fromNode(_root.nodeAt(newCurrentPath))
          : curState.currentNode;

      state = AsyncData(
        state.requireValue.copyWith(
          currentNode: newCurrentNode,
          currentPath: newCurrentPath,
          pgnHeaders: pgnHeaders,
          pgnRootComments: rootComments,
          broadcastPath: broadcastPath,
          root: _root.view,
          currentBranchOpening: currentBranchOpeningAt(newCurrentPath),
          lastMove: lastMove,
          clocks: _getClocks(newCurrentPath),
          analysisSummary: pgnWithAnalysisSummary.analysisSummary,
          acplChartData: _makeAcplChartData(),
        ),
      );

      // Moves were missed and the user was following the game: the board jumped to the new live
      // move without going through [_setPath], so look up the openings of the missed moves and
      // request the evaluation of the new position here.
      if (newCurrentPath != curState.currentPath) {
        state = AsyncData(state.requireValue.copyWith(engineInThreatMode: false));
        initMainlineOpenings();
        _isEvalPending = true;
        _requestPendingEval();
      }
    }
  }

  /// Requests the evaluation of the live move the board jumped to, if any.
  ///
  /// The game is also reloaded when the app is resumed, even under a screen of another round, which
  /// has the socket and may be using the engine: the evaluation then waits for the socket.
  void _requestPendingEval() {
    if (!_isEvalPending || !state.hasValue) return;
    if (ref.read(socketPoolProvider).currentClient.route != _socketClient.route) return;
    _isEvalPending = false;
    requestEval();
  }

  @override
  void onCurrentPathEvalChanged(bool isSameEvalString) {
    _refreshCurrentNode(recomputeRootView: !isSameEvalString);
  }

  void _refreshCurrentNode({bool recomputeRootView = false}) {
    state = AsyncData(
      state.requireValue.copyWith(
        root: recomputeRootView ? _root.view : state.requireValue.root,
        currentNode: AnalysisCurrentNode.fromNode(_root.nodeAt(state.requireValue.currentPath)),
      ),
    );
  }

  void _handleSocketEvent(SocketEvent event) {
    if (!state.hasValue) return;

    switch (event.topic) {
      // Sent when a node is recevied from the broadcast
      case 'addNode':
        _handleAddNodeEvent(event);
      // Sent when a pgn tag changes
      case 'setTags':
        _handleSetTagsEvent(event);
    }
  }

  void _handleAddNodeEvent(SocketEvent event) {
    final broadcastGameId = pick(event.data, 'p', 'chapterId').asBroadcastGameIdOrThrow();

    // We check if the event is for this game
    if (broadcastGameId != params.gameId) return;

    // The path of the last and current move of the broadcasted game
    // Its value is "!" if the path is identical to one of the node that was received
    final currentPath = pick(event.data, 'relayPath').asUciPathOrNull();

    // We check that the event we received is for the last move of the game
    if (currentPath?.value != '!') return;

    // The path for the node that was received
    final path = pick(event.data, 'p', 'path').asUciPathOrThrow();
    final uciMove = pick(event.data, 'n', 'uci').asUciMoveOrThrow();
    final clock = pick(event.data, 'n', 'clock').asDurationFromCentiSecondsOrNull();

    final (UciPath? newPath, bool isNewNode) result;
    try {
      result = _root.addMoveAt(path, uciMove, clock: clock);
    } on PlayException catch (e, st) {
      _logger.warning('Could not add broadcast move $uciMove at $path:', e, st);
      _reloadPgn();
      return;
    }
    final (newPath, isNewNode) = result;

    if (newPath != null && isNewNode == false) {
      _root.updateAt(newPath, (node) {
        if (node is Branch) {
          node.comments = [...node.comments ?? [], PgnComment(clock: clock)];
        }
      });
    }

    if (newPath != null) {
      _root.promoteAt(newPath, toMainline: true);
      _setPath(
        (state.requireValue.broadcastPath == state.requireValue.currentPath)
            ? newPath
            : state.requireValue.currentPath,
        shouldRecomputeRootView: isNewNode,
        shouldForceShowVariation: true,
        broadcastPath: newPath,
      );
    }
  }

  void _handleSetTagsEvent(SocketEvent event) {
    final broadcastGameId = pick(event.data, 'chapterId').asBroadcastGameIdOrThrow();

    // We check if the event is for this game
    if (broadcastGameId != params.gameId) return;

    final pgnHeadersEntries = pick(
      event.data,
      'tags',
    ).asListOrThrow((header) => MapEntry(header(0).asStringOrThrow(), header(1).asStringOrThrow()));

    final pgnHeaders = state.requireValue.pgnHeaders.addEntries(pgnHeadersEntries);
    state = AsyncData(state.requireValue.copyWith(pgnHeaders: pgnHeaders));
  }

  void onUserMove(Move move) {
    if (!state.hasValue) return;

    if (!state.requireValue.currentPosition.isLegal(move)) return;

    final (newPath, isNewNode) = _root.addMoveAt(
      state.requireValue.currentPath,
      move,
      isUserAdded: true,
    );
    if (newPath != null) {
      _setPath(newPath, shouldRecomputeRootView: isNewNode, shouldForceShowVariation: true);
    }
  }

  void userPrevious() {
    _setPath(state.requireValue.currentPath.penultimate, isNavigating: true);
  }

  void userNext() {
    if (!state.hasValue) return;

    if (!state.requireValue.currentNode.hasChild) return;
    _setPath(
      state.requireValue.currentPath +
          _root.nodeAt(state.requireValue.currentPath).children.first.id,
      isNavigating: true,
    );
  }

  void jumpToNthNodeOnMainline(int n) {
    UciPath path = _root.mainlinePath;
    while (!path.penultimate.isEmpty) {
      path = path.penultimate;
    }
    Node? node = _root.nodeAt(path);
    int count = 0;

    while (node != null && count < n) {
      if (node.children.isNotEmpty) {
        path = path + node.children.first.id;
        node = _root.nodeAt(path);
        count++;
      } else {
        break;
      }
    }

    if (node != null) {
      userJump(path);
    }
  }

  void toggleBoard() {
    if (!state.hasValue) return;

    state = AsyncData(state.requireValue.copyWith(pov: state.requireValue.pov.opposite));
  }

  /// Sets the side the board is viewed from.
  ///
  /// Used to open the game from the point of view of a specific player, for instance when the
  /// screen is opened from a notification about a followed player.
  void setPov(Side pov) {
    if (!state.hasValue) return;

    state = AsyncData(state.requireValue.copyWith(pov: pov));
  }

  @override
  void userJump(UciPath path) {
    _setPath(path);
  }

  @override
  void expandVariations(UciPath path) {
    if (!state.hasValue) return;

    final node = _root.nodeAt(path);
    for (final child in node.children) {
      child.isCollapsed = false;
      for (final grandChild in child.children) {
        grandChild.isCollapsed = false;
      }
    }
    state = AsyncData(state.requireValue.copyWith(root: _root.view));
  }

  @override
  void collapseVariations(UciPath path) {
    if (!state.hasValue) return;

    final node = _root.nodeAt(path);

    for (final child in node.children) {
      child.isCollapsed = true;
    }

    state = AsyncData(state.requireValue.copyWith(root: _root.view));
  }

  @override
  void promoteVariation(UciPath path, bool toMainline) {
    if (!state.hasValue) return;

    _root.promoteAt(path, toMainline: toMainline);
    state = AsyncData(
      state.requireValue.copyWith(
        isOnMainline: _root.isOnMainline(state.requireValue.currentPath),
        root: _root.view,
      ),
    );
  }

  @override
  void deleteFromHere(UciPath path) {
    _root.deleteAt(path);
    _setPath(path.penultimate, shouldRecomputeRootView: true);
  }

  @override
  String makeLinePgn(UciPath path, {required bool includeVariations}) => _root.makeLinePgn(
    path,
    variant: state.requireValue.variant,
    includeVariations: includeVariations,
  );

  void _setPath(
    UciPath path, {
    bool shouldForceShowVariation = false,
    bool shouldRecomputeRootView = false,

    /// Whether the user is navigating through the moves (as opposed to playing a move).
    bool isNavigating = false,
    UciPath? broadcastPath,
  }) {
    if (!state.hasValue) return;

    final pathChange = state.requireValue.currentPath != path;
    final (currentNode, branchOpening) = nodeOpeningAt(_root, path);

    // always show variation if the user plays a move
    if (shouldForceShowVariation && currentNode is Branch && currentNode.isCollapsed) {
      _root.updateAt(path, (node) {
        if (node is Branch) node.isCollapsed = false;
      });
    }

    // root view is only used to display move list, so we need to
    // recompute the root view only when the nodelist length changes
    // or a variation is hidden/shown
    final rootView = shouldForceShowVariation || shouldRecomputeRootView
        ? _root.view
        : state.requireValue.root;

    final isForward = path.size > state.requireValue.currentPath.size;
    if (currentNode is Branch) {
      if (pathChange) {
        final moveFeedbackService = ref.read(moveFeedbackServiceProvider);
        if (!isNavigating && isForward) {
          moveFeedbackService.playedMove(currentNode.sanMove, variant: state.requireValue.variant);
        } else {
          moveFeedbackService.replayedMove(
            currentNode.sanMove,
            variant: state.requireValue.variant,
          );
        }
      }

      maybeFetchOpeningAt(currentNode, path);

      state = AsyncData(
        state.requireValue.copyWith(
          currentPath: path,
          broadcastPath: broadcastPath ?? state.requireValue.broadcastPath,
          isOnMainline: _root.isOnMainline(path),
          currentNode: AnalysisCurrentNode.fromNode(currentNode),
          currentBranchOpening: branchOpening,
          lastMove: currentNode.sanMove.move,
          root: rootView,
          clocks: _getClocks(path),
        ),
      );
    } else {
      state = AsyncData(
        state.requireValue.copyWith(
          currentPath: path,
          broadcastPath: broadcastPath ?? state.requireValue.broadcastPath,
          isOnMainline: _root.isOnMainline(path),
          currentNode: AnalysisCurrentNode.fromNode(currentNode),
          currentBranchOpening: branchOpening,
          lastMove: null,
          root: rootView,
          clocks: _getClocks(path),
        ),
      );
    }

    if (pathChange) {
      state = AsyncData(state.requireValue.copyWith(engineInThreatMode: false));
      requestEval();
    }
  }

  @override
  void refreshCurrentBranchOpening() {
    final curState = state.requireValue;
    state = AsyncData(
      curState.copyWith(
        currentNode: AnalysisCurrentNode.fromNode(_root.nodeAt(curState.currentPath)),
        currentBranchOpening: currentBranchOpeningAt(curState.currentPath),
      ),
    );
  }

  ({Duration? parentClock, Duration? clock}) _getClocks(UciPath path) {
    final node = _root.nodeAt(path);
    final parent = _root.parentAt(path);

    return (
      parentClock: (parent is Branch) ? parent.clock : null,
      clock: (node is Branch) ? node.clock : null,
    );
  }

  IList<ExternalEval>? _makeAcplChartData() {
    if (!_root.mainline.any((node) => node.lichessAnalysisComments != null)) {
      return null;
    }
    final list = _root.mainline
        .map(
          (node) => (
            node.position.outcome,
            node.lichessAnalysisComments?.firstWhereOrNull((c) => c.eval != null)?.eval,
          ),
        )
        .map((el) {
          final (outcome, eval) = el;
          return eval != null
              ? ExternalEval(
                  cp: eval.pawns != null ? cpFromPawns(eval.pawns!) : null,
                  mate: eval.mate,
                  depth: eval.depth,
                )
              // A final position has no eval: display the result of the game instead.
              : ExternalEval(
                  cp: outcome == Outcome.draw ? 0 : null,
                  // hack to display checkmate as the max eval
                  mate: switch (outcome?.winner) {
                    Side.white => 1,
                    Side.black => -1,
                    null => null,
                  },
                );
        })
        .toList(growable: false);
    return list.isEmpty ? null : IList(list);
  }
}

@freezed
sealed class const BroadcastAnalysisState._()
    with
        _$BroadcastAnalysisState,
        AnalysisExplosionMixin,
        EvaluationMixinState<BroadcastAnalysisState>,
        OpeningExplorerMixinState
    implements CommonAnalysisState {
  @override
  ViewRoot get analysisRoot => root;

  @override
  BroadcastAnalysisState withThreatMode(bool engineInThreatMode) =>
      copyWith(engineInThreatMode: engineInThreatMode);

  const factory({
    /// Broadcast game ID
    required StringId id,

    /// Immutable view of the whole tree
    required ViewRoot root,

    /// The current node in the analysis view.
    ///
    /// This is an immutable copy of the actual [Node] at the `currentPath`.
    /// We don't want to use [Node.view] here because it'd copy the whole tree
    /// under the current node and it's expensive.
    required AnalysisCurrentNode currentNode,

    /// The path to the current node in the analysis view.
    required UciPath currentPath,

    /// The path to the last broadcast move.
    required UciPath broadcastPath,

    /// Whether the current path is on the mainline.
    required bool isOnMainline,

    /// The side to display the board from.
    required Side pov,

    /// Whether the user has enabled server analysis.
    required bool isServerAnalysisEnabled,

    /// Clocks if available.
    ({Duration? parentClock, Duration? clock})? clocks,

    /// The last move played.
    Move? lastMove,

    /// The PGN headers of the game.
    required IMap<String, String> pgnHeaders,

    /// The PGN comments of the game.
    ///
    /// This field is only used with user submitted PGNS.
    IList<PgnComment>? pgnRootComments,

    /// Optional ACPL chart data of the game, coming from lichess server analysis.
    IList<ExternalEval>? acplChartData,

    /// The analysis summary sent by the server.
    /// Contains the Accuracy, ACPL, Mistakes, Blunders, Inaccuracies of White and Black.
    AnalysisSummary? analysisSummary,

    Opening? currentBranchOpening,

    @Default(false) bool engineInThreatMode,
  }) = _BroadcastGameState;

  /// Whether the game is new or ongoing
  bool get isNewOrOngoing => pgnHeaders['Result'] == '*';

  /// The path to the current broadcast live move.
  ///
  /// If the game is new the path will be empty.
  UciPath? get broadcastLivePath => isNewOrOngoing ? broadcastPath : null;

  /// In a broadcast analysis, the cloud evals are most likely available.
  @override
  bool get alwaysRequestCloudEval => true;

  /// We currently assume that all broadcast games are either standard or chess960
  ///
  /// If the starting FEN is different from the standard one we assume it's a chess960 game, otherwise it's a standard game.
  // TODO: get the variant from the server when it's supported
  @override
  Variant get variant => pgnHeaders['FEN'] != null && pgnHeaders['FEN'] != kInitialFEN
      ? Variant.chess960
      : Variant.standard;

  @override
  EvaluationContext get evaluationContext =>
      EvaluationContext(id: id, variant: variant, initialPosition: root.position);

  /// Whether the server analysis is available.
  bool get hasServerAnalysis => root.mainline.any((node) => node.serverEval != null);

  /// Whether an evaluation can be available
  bool hasAvailableEval(EngineEvaluationPrefState prefs) =>
      isEngineAvailable(prefs) || (isServerAnalysisEnabled && hasServerAnalysis);

  @override
  bool isEngineAvailable(EngineEvaluationPrefState prefs) => prefs.isEnabled;

  @override
  Position get currentPosition => currentNode.position;

  bool get canGoNext => currentNode.hasChild;
  bool get canGoBack => currentPath.size > UciPath.empty.size;

  PlayersAnalysis? get playersAnalysis => analysisSummary != null
      ? (white: analysisSummary!.white, black: analysisSummary!.black)
      : null;

  EngineGaugeParams engineGaugeParams(EngineEvaluationPrefState prefs) => (
    isLocalEngineAvailable: isEngineAvailable(prefs),
    orientation: pov,
    position: currentPosition,
    savedEval: currentNode.eval,
    serverEval: currentNode.serverEval,
    filters: (context: evaluationContext, path: currentPath),
  );
}
