import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_preferences.dart'
    show analysisPreferencesProvider;
import 'package:lichess_mobile/src/model/analysis/common_analysis_prefs.dart';
import 'package:lichess_mobile/src/model/analysis/common_analysis_state.dart';
import 'package:lichess_mobile/src/model/analysis/practice_controller.dart';
import 'package:lichess_mobile/src/model/analysis/summary_review_controller.dart';
import 'package:lichess_mobile/src/model/analysis/tactical_overlays.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/opening_trainer/opening_trainer_controller.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/view/analysis/game_analysis_board.dart';
import 'package:lichess_mobile/src/view/analysis/retro_screen.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_game_screen.dart';
import 'package:lichess_mobile/src/view/study/study_screen.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:lichess_mobile/src/widgets/board_glyph.dart';
import 'package:lichess_mobile/src/widgets/pgn.dart';
import 'package:lichess_mobile/src/widgets/tactical_overlay_badge.dart';
import 'package:material_ui/material_ui.dart';

/// An abstract widget that provides the common interface for three types of analysis boards:
/// - [GameAnalysisBoard]
/// - [BroadcastAnalysisBoard]
/// - [StudyAnalysisBoard]
/// - [RetroAnalysisBoard]
abstract class const AnalysisBoard({
  super.key,
  required final double boardSize,
  final BorderRadiusGeometry? boardRadius,
}) extends ConsumerStatefulWidget;

/// Abstract state class for analysis board widgets.
abstract class AnalysisBoardState<
  T extends AnalysisBoard,
  AnalysisState extends CommonAnalysisState,
  AnalysisPrefs extends CommonAnalysisPrefs
>() extends ConsumerState<T> {
  AnalysisState get analysisState;

  AnalysisPrefs get analysisPrefs;

  /// Whether the annotations should be shown on the board.
  bool get showAnnotations;

  bool get showEndgameGlyphs => false;

  /// Override this to hide the best move arrow in certain states, even if enabled in [analysisPrefs].
  bool get hideBestMoveArrow => false;

  /// Override to `true` for boards that support inline "Practice with computer" mode.
  bool get supportsPractice => false;

  void onUserMove(Move move);

  /// Reads the current analysis state without subscribing.
  ///
  /// Called once in [initState] to eagerly create the board controller.
  /// Implement as: `ref.read(yourControllerProvider(...)).value`
  AnalysisState? readCurrentState();

  /// Sets up a subscription to analysis state changes.
  ///
  /// Called in [initState] to drive controller position updates.
  /// Implement as: `ref.listenManual(yourControllerProvider(...).select((v) => v.value), listener)`
  /// The subscription is managed by Riverpod and cancelled automatically on dispose.
  void listenToStateChanges(void Function(AnalysisState? prev, AnalysisState? next) listener);

  /// Computes the board FEN string from [state].
  ///
  /// Each board defines its own FEN semantics and is responsible for handling
  /// (or asserting the absence of) a null [CommonAnalysisState.currentPosition].
  String computeFen(AnalysisState state);

  String get fen => computeFen(analysisState);

  /// Whether the board should be interactive for [state].
  ///
  /// Override to conditionally disable user interaction.
  bool computeInteractive(AnalysisState state) => true;

  /// Whether the board should be interactive for the current [analysisState].
  bool get interactive => computeInteractive(analysisState);

  /// E.g. for the study board to add pgn shapes and variations arrows.
  ISet<Shape> get extraShapes => ISet();

  /// Filters to identify the correct engine evaluation provider instance.
  EngineEvaluationFilters get engineEvaluationFilters;

  ChessboardController? _controller;

  String? _cachedTacticalFen;
  TacticalOverlayFlags? _cachedTacticalFlags;
  IMap<Square, TacticalOverlayKind> _cachedTacticalBadges = const IMapConst({});

  /// Clears all user-drawn shapes from the board.
  void clearDrawnShapes() => _controller?.clearDrawnShapes();

  @override
  void initState() {
    super.initState();
    final initialState = readCurrentState();
    if (initialState != null) {
      _controller = _createController(initialState, ref.read(boardPreferencesProvider));
    }
    listenToStateChanges(_onAnalysisStateChanged);
    ref.listenManual<BoardPrefs>(boardPreferencesProvider, _onBoardPrefsChanged);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  GameData? _buildGameData(AnalysisState state, BoardPrefs boardPrefs) {
    final position = state.currentPosition;
    if (position == null) return null;
    final practiceAllowed = _isPracticeMoveAllowed();
    final playerSide = !computeInteractive(state) || !practiceAllowed || position.isGameOver
        ? PlayerSide.none
        : position.turn == Side.white
        ? PlayerSide.white
        : PlayerSide.black;
    return buildGameData(
      fen: computeFen(state),
      variant: state.variant,
      position: position,
      playerSide: playerSide,
      lastMove: state.lastMove,
      castlingMethod: boardPrefs.castlingMethod,
      boardHighlights: boardPrefs.boardHighlights,
    );
  }

  bool _isPracticeMoveAllowed() {
    if (!supportsPractice) return true;
    final ctx = engineEvaluationFilters.context;
    if (ref.read(practiceControllerProvider(ctx).exists)) {
      final practice = ref.read(practiceControllerProvider(ctx));
      if (practice.isActive && !practice.canUserMove) return false;
    }
    if (ref.read(openingTrainerControllerProvider(ctx).exists)) {
      final trainer = ref.read(openingTrainerControllerProvider(ctx));
      if (trainer.isActive && !trainer.canUserMove) return false;
    }
    return true;
  }

  void _syncControllerInteractive() {
    final controller = _controller;
    if (controller == null) return;
    final state = readCurrentState();
    if (state == null) return;
    final gameData = _buildGameData(state, ref.read(boardPreferencesProvider));
    if (gameData != null) controller.updatePosition(gameData);
  }

  void _handleBoardMove(Move move) {
    final ctx = engineEvaluationFilters.context;
    if (ref.read(summaryReviewControllerProvider(ctx).exists)) {
      ref.read(summaryReviewControllerProvider(ctx).notifier).clear();
    }
    if (supportsPractice) {
      if (ref.read(practiceControllerProvider(ctx).exists)) {
        final practice = ref.read(practiceControllerProvider(ctx));
        if (practice.isActive) {
          ref.read(practiceControllerProvider(ctx).notifier).onUserMove(move);
          return;
        }
      }
      if (ref.read(openingTrainerControllerProvider(ctx).exists)) {
        final trainer = ref.read(openingTrainerControllerProvider(ctx));
        if (trainer.isActive) {
          ref.read(openingTrainerControllerProvider(ctx).notifier).onUserMove(move);
          return;
        }
      }
    }
    onUserMove(move);
  }

  ChessboardController? _createController(AnalysisState state, BoardPrefs boardPrefs) {
    final gameData = _buildGameData(state, boardPrefs);
    if (gameData == null) return null;
    return ChessboardController(game: gameData);
  }

  void _onAnalysisStateChanged(AnalysisState? prev, AnalysisState? next) {
    if (!mounted || next == null) return;
    final boardPrefs = ref.read(boardPreferencesProvider);
    final gameData = _buildGameData(next, boardPrefs);
    final controller = _controller;
    if (gameData == null) {
      if (controller != null) {
        controller.dispose();
        setState(() => _controller = null);
      }
      return;
    }
    if (controller == null) {
      final ctrl = _createController(next, boardPrefs);
      if (ctrl != null) setState(() => _controller = ctrl);
      return;
    }
    final newFen = computeFen(next);
    final prevFen = prev != null ? computeFen(prev) : null;
    if (prevFen != newFen) {
      controller.pendingPromotion = null;
      controller.updatePosition(gameData, resetPremove: true);
      final explosionSquares = next.explosionSquares;
      if (explosionSquares != null) {
        controller.triggerExplosion(explosionSquares.toSet());
      }
    } else {
      controller.updatePosition(gameData);
    }
  }

  void _onBoardPrefsChanged(BoardPrefs? prev, BoardPrefs next) {
    final controller = _controller;
    if (controller == null) return;
    final state = readCurrentState();
    if (state == null) return;
    final gameData = _buildGameData(state, next);
    if (gameData != null) controller.updatePosition(gameData);
  }

  Set<Shape> _bestMoveShapes(PieceAssets pieceAssets) {
    final enginePrefs = ref.watch(engineEvaluationPreferencesProvider);
    final currentPosition = analysisState.currentPosition;

    final showBestMoveArrow =
        !hideBestMoveArrow &&
        analysisState.isEngineAvailable(enginePrefs) &&
        analysisPrefs.showBestMoveArrow;

    if (!showBestMoveArrow || currentPosition == null) {
      return {};
    }

    final localEval = ref.watch(
      engineEvaluationProvider(engineEvaluationFilters).select((value) => value.eval),
    );

    final eval = localEval?.threatMode == true
        ? analysisState.currentNode.eval
        : pickBestClientEval(localEval: localEval, savedEval: analysisState.currentNode.eval);

    if (eval == null) {
      return {};
    }

    if (eval.position.fen != currentPosition.fen) {
      // Eval is out of sync, this usually happens after making a move on the board.
      // While waiting for the updated eval we don't want to show the best moves from the previous position.
      return {};
    }

    const bestMoveColor = Color(0x66003088);
    const nextBestMovesColor = Color(0x664A4A4A);
    final maxArrows = enginePrefs.showMultipleArrows ? math.max(1, enginePrefs.numEvalLines) : 1;
    final bestMoveShapes = computeBestMoveShapes(
      // cloud eval might have more lines than local eval so make sure to only show as many as allowed
      eval.bestMoves.take(maxArrows).toIList(),
      currentPosition.turn,
      pieceAssets,
      // Same colors as in the Web UI with a slightly different opacity
      // The best move has a different color than the other moves
      bestMoveColor: bestMoveColor,
      nextBestMovesColor: nextBestMovesColor,
    );

    final bestPvShapes = <Shape>{};
    if (enginePrefs.showBestMovePv) {
      final nonEmptyPvs = eval.pvs.where((pv) => pv.moves.isNotEmpty);
      if (nonEmptyPvs.isNotEmpty) {
        final bestPv = nonEmptyPvs.reduce(
          (a, b) => b.winningChances(currentPosition.turn) > a.winningChances(currentPosition.turn)
              ? b
              : a,
        );
        bestPvShapes.addAll(
          computeBestMovePvShapes(
            bestPv,
            currentPosition,
            pieceAssets,
            bestMoveColor: bestMoveColor,
            opponentReplyColor: nextBestMovesColor,
          ),
        );
      }
    }

    if (localEval?.threatMode == true) {
      final threatMoveShapes = computeBestMoveShapes(
        localEval!.bestMoves,
        currentPosition.turn.opposite,
        pieceAssets,
        bestMoveColor: LichessColors.red.withValues(alpha: 0.6),
        nextBestMovesColor: LichessColors.red.withValues(alpha: 0.4),
      );
      return {
        ...threatMoveShapes,
        ...bestPvShapes,
        if (bestMoveShapes.isNotEmpty) bestMoveShapes.first,
      };
    }

    return {...bestPvShapes, ...bestMoveShapes};
  }

  IMap<Square, TacticalOverlayKind> _tacticalBadges(Position? position) {
    final flags = ref.watch(
      analysisPreferencesProvider.select(
        (p) => (
          undefended: p.showUndefendedPieces,
          pinned: p.showPinnedPieces,
          checkableKing: p.showCheckableKing,
          trapped: p.showTrappedPieces,
        ),
      ),
    );
    if (position == null ||
        (!flags.undefended && !flags.pinned && !flags.checkableKing && !flags.trapped)) {
      _cachedTacticalFen = null;
      _cachedTacticalFlags = flags;
      _cachedTacticalBadges = const IMapConst({});
      return const IMapConst({});
    }

    final currentFen = position.fen;
    if (_cachedTacticalFen != currentFen || _cachedTacticalFlags != flags) {
      _cachedTacticalFen = currentFen;
      _cachedTacticalFlags = flags;
      _cachedTacticalBadges = computeTacticalOverlayBadges(position, flags);
    }
    return _cachedTacticalBadges;
  }

  @override
  Widget build(BuildContext context) {
    final boardPrefs = ref.watch(boardPreferencesProvider);
    final practice = supportsPractice
        ? ref.watch(practiceControllerProvider(engineEvaluationFilters.context))
        : null;
    final trainer = supportsPractice
        ? ref.watch(openingTrainerControllerProvider(engineEvaluationFilters.context))
        : null;
    if (supportsPractice) {
      ref.listen<bool>(
        practiceControllerProvider(engineEvaluationFilters.context)
            .select((p) => !p.isActive || p.canUserMove),
        (_, _) => _syncControllerInteractive(),
      );
      ref.listen<bool>(
        openingTrainerControllerProvider(engineEvaluationFilters.context)
            .select((t) => !t.isActive || t.canUserMove),
        (_, _) => _syncControllerInteractive(),
      );
    }
    final isPracticeActive = practice?.isActive == true;
    final isTrainerActive = trainer?.isActive == true;
    final hideSpoilers =
        isPracticeActive || (isTrainerActive && trainer?.showEngineSpoilers != true);

    final currentNode = analysisState.currentNode;
    final annotation = !hideSpoilers && showAnnotations ? makeAnnotation(currentNode.nags) : null;
    final sanMove = currentNode.sanMove;

    final position = analysisState.currentPosition;
    final castleDestination = sanMove != null && sanMove.isCastles && position != null
        ? position.board.kingOf(position.turn.opposite)
        : null;
    final boardAnnotations = sanMove != null && annotation != null
        ? {castleDestination ?? sanMove.move.to: annotation}
        : const <Square, Annotation>{};

    final endgameGlyphShapes = <Shape>[
      if (showEndgameGlyphs && position != null)
        if (position.isCheckmate)
          BoardGlyph.mate.shape(context, position.board.kingOf(position.turn)!)
        else if (position.isStalemate && position.outcome?.winner == null)
          for (final side in Side.values)
            if (position.board.kingOf(side) case final king?)
              BoardGlyph.stalemate.shape(context, king),
    ];
    final occupiedCornerSquares = {
      ...boardAnnotations.keys,
      for (final shape in endgameGlyphShapes)
        if (shape is CustomShape) shape.orig,
    };
    final tacticalBadges = hideSpoilers
        ? const IMapConst<Square, TacticalOverlayKind>({})
        : _tacticalBadges(position);

    final practiceShapes = <Shape>{
      if (isPracticeActive) ...[
        if (practice!.bestMoveArrow case final bestMove?)
          ...moveShapes(
            move: bestMove,
            color: ShapeColor.green.color,
            sideToMove: practice.userSide ?? Side.white,
            pieceAssets: boardPrefs.pieceSet.assets,
          )
        else if (practice.hintSquare case final hintSq?)
          Circle(color: ShapeColor.green.color, orig: hintSq),
      ],
      if (isTrainerActive) ...[
        if (trainer!.bestMoveArrow case final bestMove?)
          ...moveShapes(
            move: bestMove,
            color: ShapeColor.green.color,
            sideToMove: trainer.userSide,
            pieceAssets: boardPrefs.pieceSet.assets,
          )
        else if (trainer.hintSquare case final hintSq?)
          Circle(color: ShapeColor.green.color, orig: hintSq),
      ],
    };

    final ctx = engineEvaluationFilters.context;
    final review = ref.watch(summaryReviewControllerProvider(ctx));
    final currentPath = engineEvaluationFilters.path;
    if (currentPath != null && review.pinnedPath != null && review.pinnedPath != currentPath) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ref.read(summaryReviewControllerProvider(ctx).exists)) {
          ref.read(summaryReviewControllerProvider(ctx).notifier).syncWithCurrentPath(currentPath);
        }
      });
    }

    final reviewMove = review.activeMove;
    final reviewShapes = <Shape>{
      if (!hideSpoilers &&
          reviewMove != null &&
          review.pinnedPath == currentPath &&
          position != null) ...[
        if (reviewMove.category == .goodMoves)
          ...moveShapes(
            move: reviewMove.playedMove,
            color: ShapeColor.green.color,
            sideToMove: position.turn,
            pieceAssets: boardPrefs.pieceSet.assets,
          )
        else ...[
          ...moveShapes(
            move: reviewMove.playedMove,
            color: ShapeColor.red.color,
            sideToMove: position.turn,
            pieceAssets: boardPrefs.pieceSet.assets,
          ),
          for (final best in reviewMove.bestMoves)
            ...moveShapes(
              move: best,
              color: ShapeColor.green.color,
              sideToMove: position.turn,
              pieceAssets: boardPrefs.pieceSet.assets,
            ),
        ],
      ],
    };

    // During practice mode or opening trainer mode (with spoilers hidden), hide engine suggestion
    // arrows, PGN/variation arrows, annotations, and tactical badges; only show hint circles or
    // revealed best-move arrows.
    final externalShapes = hideSpoilers
        ? {...practiceShapes, ...endgameGlyphShapes}
        : {
            ..._bestMoveShapes(boardPrefs.pieceSet.assets),
            ...practiceShapes,
            ...extraShapes.unlock,
            ...reviewShapes,
            // Tactical badges yield to move annotations and endgame glyphs sharing the top-right
            // corner.
            for (final entry in tacticalBadges.entries)
              if (!occupiedCornerSquares.contains(entry.key))
                tacticalOverlayShape(entry.key, entry.value),
            ...endgameGlyphShapes,
          };

    // The controller is normally created in initState. If it is somehow absent,
    // fall back to a non-interactive board rather than crashing.
    final ctrl = _controller;
    if (ctrl == null) {
      return StaticChessboard(
        size: widget.boardSize,
        orientation: analysisState.pov,
        fen: fen,
        lastMove: analysisState.lastMove,
        shapes: externalShapes,
        settings: StaticChessboardSettings.fromBoardSettings(
          boardPrefs
              .toBoardSettings(analysisState.variant, appBrightness: Theme.of(context).brightness)
              .copyWith(
                borderRadius: widget.boardRadius,
                boxShadow: widget.boardRadius != null ? boardShadows : const <BoxShadow>[],
              ),
        ),
      );
    }

    return BoardWidget(
      size: widget.boardSize,
      orientation: analysisState.pov,
      controller: ctrl,
      onMove: (move, {viaDragAndDrop}) => _handleBoardMove(move),
      shapes: externalShapes,
      settings: boardPrefs
          .toBoardSettings(analysisState.variant, appBrightness: Theme.of(context).brightness)
          .copyWith(
            borderRadius: widget.boardRadius,
            boxShadow: widget.boardRadius != null ? boardShadows : const <BoxShadow>[],
            drawShape: DrawShapeOptions(
              enable: boardPrefs.enableShapeDrawings,
              newShapeColor: boardPrefs.shapeColor.color,
            ),
          ),
      annotations: boardAnnotations,
    );
  }
}
