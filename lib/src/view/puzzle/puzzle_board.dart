import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_controller.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/service/puzzle_service.dart';
import 'package:lichess_mobile/src/widgets/board.dart';
import 'package:material_ui/material_ui.dart';

/// The board of a puzzle screen, driven by the [PuzzleController] of [initialPuzzleContext].
///
/// Owns the [ChessboardController] and keeps it in sync with the puzzle state and the board
/// preferences without rebuilding the board, and plays a premove once the opponent has replied.
/// Give it a [GlobalKey] when the layout can move it around, so that the board state survives.
class const PuzzleBoard({
  required final PuzzleContext initialPuzzleContext,
  required final double size,
  required final Side orientation,
  required final ChessboardSettings settings,

  /// External shapes to draw on the board (e.g. the hint circle).
  final Set<Shape> shapes = const {},
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<PuzzleBoard> createState() => _PuzzleBoardState();
}

class _PuzzleBoardState() extends ConsumerState<PuzzleBoard> {
  late final ChessboardController _controller;

  // Square selected by the player.
  ({int file, int rank})? _blindSelected;

  NormalMove? _blindPromotion;

  @override
  void initState() {
    super.initState();
    _controller = ChessboardController(game: _buildGameData());
  }

  @override
  void didUpdateWidget(PuzzleBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The streak feeds new puzzles by swapping the puzzle context (and thus the controller
    // provider), so push the new puzzle onto the board.
    if (oldWidget.initialPuzzleContext != widget.initialPuzzleContext) {
      _applyBoardUpdate(resetPremove: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  PlayerSide _playerSide(PuzzleState state) {
    // Removes chessground and allows to move the pieces by tuching the square where they
    // are (sometimes the square is empty since the screen is frozen.
    if (state.isBlindFrozen) return PlayerSide.none;
    return state.mode == PuzzleMode.load ||
            state.currentPosition.isGameOver ||
            (state.mode == PuzzleMode.play && state.canGoNext)
        ? PlayerSide.none
        : state.mode == PuzzleMode.view
        ? PlayerSide.both
        : state.pov == Side.white
        ? PlayerSide.white
        : PlayerSide.black;
  }

  GameData _buildGameData() {
    final state = ref.read(puzzleControllerProvider(widget.initialPuzzleContext));
    final boardPreferences = ref.read(boardPreferencesProvider);
    return buildGameData(
      fen: state.fen,
      variant: Variant.standard,
      position: state.currentPosition,
      playerSide: _playerSide(state),
      lastMove: state.isBlindFrozen ? null : state.lastMove,
      castlingMethod: boardPreferences.castlingMethod,
      boardHighlights: boardPreferences.boardHighlights,
    );
  }

  /// Pushes the latest puzzle position to the board controller without rebuilding it.
  void _applyBoardUpdate({bool resetPremove = false}) {
    _controller.updatePosition(_buildGameData(), resetPremove: resetPremove);
  }

  /// Plays the queued premove, if any, once the opponent has replied and it is the user's turn.
  void _tryExecutePremove() {
    final ctrlProvider = puzzleControllerProvider(widget.initialPuzzleContext);
    final state = ref.read(ctrlProvider);
    if (state.mode != PuzzleMode.play || state.currentPosition.turn != state.pov) return;
    tryExecutePremove(
      _controller,
      state.currentPosition,
      (move) => ref.read(ctrlProvider.notifier).onUserMove(move),
    );
  }

  bool _canPlayBlind(PuzzleState s) =>
      s.isBlindFrozen &&
      s.mode == PuzzleMode.play &&
      !s.canGoNext &&
      !s.currentPosition.isGameOver &&
      s.currentPosition.turn == s.pov;

  // Converts the position of the click into a square coordinate.
  ({int file, int rank}) _coordAt(Offset pos) {
    final cell = widget.size / 8;
    final col = (pos.dx / cell).floor().clamp(0, 7);
    final row = (pos.dy / cell).floor().clamp(0, 7);
    final isWhite = widget.orientation == Side.white;
    return (file: isWhite ? col : 7 - col, rank: isWhite ? 7 - row : row);
  }

  // Deal with the square clicked to move the pieces
  void _onBlindTap(Offset localPosition) {
    final ctrlProvider = puzzleControllerProvider(widget.initialPuzzleContext);
    final state = ref.read(ctrlProvider);
    if (!_canPlayBlind(state)) return;

    final tapped = _coordAt(localPosition);
    final selected = _blindSelected;

    if (selected == null) {
      setState(() => _blindSelected = tapped);
      return;
    }

    if (selected == tapped) {
      setState(() => _blindSelected = null);
      return;
    }

    final position = state.currentPosition;
    final from = Square.values[selected.rank * 8 + selected.file];
    final to = Square.values[tapped.rank * 8 + tapped.file];
    final move = NormalMove(from: from, to: to);

    final normalizedMove = position.normalizeMove(move);
    if (position.isLegal(normalizedMove)) {
      setState(() => _blindSelected = null);
      if (isPromotionPawnMove(position, move)) {
        // Piece selector for promotion.
        setState(() => _blindPromotion = move);
      } else {
        ref.read(ctrlProvider.notifier).onUserMove(normalizedMove);
      }
      return;
    }

    final isOwnPiece = position.board.pieceAt(to)?.color == position.turn;
    setState(() => _blindSelected = isOwnPiece ? tapped : null);
  }

  void _onBlindPromotionChosen(Role role) {
    final promotion = _blindPromotion;
    if (promotion == null) return;
    setState(() => _blindPromotion = null);
    ref
        .read(puzzleControllerProvider(widget.initialPuzzleContext).notifier)
        .onUserMove(NormalMove(from: promotion.from, to: promotion.to, promotion: role));
  }

  @override
  Widget build(BuildContext context) {
    final ctrlProvider = puzzleControllerProvider(widget.initialPuzzleContext);

    final isBlind = ref.watch(ctrlProvider.select((s) => s.isBlindFrozen));

    // Drive the board on position/interactivity changes without rebuilding it.
    ref.listen(
      ctrlProvider.select(
        (s) => (
          puzzleId: s.puzzle.puzzle.id,
          fen: s.currentPosition.fen,
          lastMoveUci: s.lastMove?.uci,
          side: _playerSide(s),
          ply: s.currentPosition.ply,
          // Updates the board when the puzzle finishes by a checkmate (otherwise checkmate 
          // positions were not updated).
          blindFrozen: s.isBlindFrozen,
        ),
      ),
      (previous, next) {
        // A forward ply in the same puzzle is a new move (ours or the reply): keep the premove and
        // try it. Anything else (takeback, solution, history, next puzzle) clears it.
        final isForwardMove =
            previous != null && previous.puzzleId == next.puzzleId && next.ply > previous.ply;
        _applyBoardUpdate(resetPremove: !isForwardMove);
        if (isForwardMove) _tryExecutePremove();
      },
    );
    ref.listen(
      boardPreferencesProvider.select((p) => (p.castlingMethod, p.boardHighlights)),
      (_, _) => _applyBoardUpdate(),
    );

    // Clear drawn shapes when puzzle or position changes.
    ref.listen(ctrlProvider.select((state) => state.puzzle.puzzle.id), (previous, next) {
      if (previous != null && previous != next) {
        _controller.clearDrawnShapes();
        if (_blindSelected != null || _blindPromotion != null) {
          setState(() {
            _blindSelected = null;
            _blindPromotion = null;
          });
        }
      }
    });
    ref.listen(ctrlProvider.select((state) => state.currentPath), (previous, next) {
      if (previous != null && previous != next) {
        _controller.clearDrawnShapes();
        if (_blindSelected != null || _blindPromotion != null) {
          setState(() {
            _blindSelected = null;
            _blindPromotion = null;
          });
        }
      }
    });

    final board = BoardWidget(
      size: widget.size,
      controller: _controller,
      onMove: (move, {viaDragAndDrop}) {
        ref.read(ctrlProvider.notifier).onUserMove(move);
      },
      orientation: widget.orientation,
      shapes: widget.shapes,
      settings: widget.settings,
    );

    // Allows to stack the highlight of the selected square and the touchscreen layer.
    final cell = widget.size / 8;
    final selected = _blindSelected;
    final isWhiteView = widget.orientation == Side.white;

    final promotion = _blindPromotion;
    final promotionCol = promotion == null
        ? 0
        : (isWhiteView ? promotion.to.file : 7 - promotion.to.file);
    final promotionRow = promotion == null
        ? 0
        : (isWhiteView ? 7 - promotion.to.rank : promotion.to.rank);
    final promotionRoles = promotionRow == 0
        ? const [Role.queen, Role.knight, Role.rook, Role.bishop]
        : const [Role.bishop, Role.rook, Role.knight, Role.queen];
    final promotionSide = ref.read(ctrlProvider).currentPosition.turn;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        clipBehavior: Clip.none, 
        children: [
          board,
          // Highlight of the square selected.
          if (isBlind && selected != null)
            Positioned(
              left: (isWhiteView ? selected.file : 7 - selected.file) * cell,
              top: (isWhiteView ? 7 - selected.rank : selected.rank) * cell,
              width: cell,
              height: cell,
              child: IgnorePointer(
                child: ColoredBox(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.4),
                ),
              ),
            ),
          // Touchscreen layer, to get the selected squares.
          if (isBlind)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) => _onBlindTap(details.localPosition),
              ),
            ),
          // Promotion piece selector layer.
          if (isBlind && promotion != null)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _blindPromotion = null),
                child: ColoredBox(
                  color: Colors.black54, 
                  child: Stack(
                    children: [
                      Positioned(
                        left: promotionCol * cell,
                        top: promotionRow == 0 ? 0.0 : 4 * cell,
                        width: cell,
                        child: Column(
                          children: [
                            for (final role in promotionRoles)
                              GestureDetector(
                                onTap: () => _onBlindPromotionChosen(role),
                                child: Container(
                                  width: cell,
                                  height: cell,
                                  decoration: const BoxDecoration(
                                    color: Colors.white70, 
                                    shape: BoxShape.circle,
                                  ),
                                  child: Image(
                                    image: widget.settings.pieceAssets[Piece(
                                      color: promotionSide,
                                      role: role,
                                    ).kind]!,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
