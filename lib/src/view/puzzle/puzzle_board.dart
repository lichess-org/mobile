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

  // [MODE AVEUGLE] AJOUT : case sélectionnée par le joueur (première touche), sous forme de
  // coordonnées (colonne 0-7 = a-h, rangée 0-7 = 1-8). Null si aucune case n'est sélectionnée.
  ({int file, int rank})? _blindSelected;

  // [MODE AVEUGLE] AJOUT (promotion) : coup de promotion en attente du choix de la pièce.
  // Non null = le sélecteur de pièce est affiché par-dessus le plateau.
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
    // [MODE AVEUGLE] AJOUT : tant que le plateau est figé, on désactive la saisie de Chessground
    // (PlayerSide.none). Les coups sont saisis par notre couche tactile (voir _onBlindTap),
    // qui travaille sur les VRAIES cases et non sur les pièces affichées.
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
      // [MODE AVEUGLE] MODIFICATION : state.fen au lieu de state.currentPosition.fen.
      // state.fen renvoie le FEN reculé tant que le plateau est figé (isBlindFrozen),
      // et la vraie position sinon.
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

  // [MODE AVEUGLE] AJOUT : le joueur peut-il jouer un coup maintenant en mode aveugle ?
  // Oui si : le plateau est figé, le puzzle est en cours, ce n'est pas la réponse de
  // l'adversaire qui est en train d'être jouée (canGoNext), la partie n'est pas finie,
  // et c'est bien au tour du joueur.
  bool _canPlayBlind(PuzzleState s) =>
      s.isBlindFrozen &&
      s.mode == PuzzleMode.play &&
      !s.canGoNext &&
      !s.currentPosition.isGameOver &&
      s.currentPosition.turn == s.pov;

  // [MODE AVEUGLE] AJOUT : convertit une position tactile (en pixels, dans le plateau) en
  // coordonnées de case. L'orientation compte : plateau retourné = colonnes/rangées inversées.
  ({int file, int rank}) _coordAt(Offset pos) {
    final cell = widget.size / 8;
    final col = (pos.dx / cell).floor().clamp(0, 7);
    final row = (pos.dy / cell).floor().clamp(0, 7);
    final isWhite = widget.orientation == Side.white;
    return (file: isWhite ? col : 7 - col, rank: isWhite ? 7 - row : row);
  }

  // [MODE AVEUGLE] AJOUT : gère une touche sur le plateau figé.
  //   1re touche : sélectionne la case de départ (même si elle est vide à l'écran).
  //   2e touche  : joue le coup départ -> arrivée si il est légal dans la vraie position.
  void _onBlindTap(Offset localPosition) {
    final ctrlProvider = puzzleControllerProvider(widget.initialPuzzleContext);
    final state = ref.read(ctrlProvider);
    if (!_canPlayBlind(state)) return;

    final tapped = _coordAt(localPosition);
    final selected = _blindSelected;

    // Première touche : on mémorise la case de départ.
    if (selected == null) {
      setState(() => _blindSelected = tapped);
      return;
    }

    // Touche sur la même case : on désélectionne.
    if (selected == tapped) {
      setState(() => _blindSelected = null);
      return;
    }

    final position = state.currentPosition;
    final from = Square.values[selected.rank * 8 + selected.file];
    final to = Square.values[tapped.rank * 8 + tapped.file];
    final move = NormalMove(from: from, to: to);

    // Le coup est-il légal dans la VRAIE position ? (normalizeMove gère le roque
    // "roi de deux cases").
    final normalizedMove = position.normalizeMove(move);
    if (position.isLegal(normalizedMove)) {
      setState(() => _blindSelected = null);
      if (isPromotionPawnMove(position, move)) {
        // [MODE AVEUGLE] MODIFICATION (promotion) : le sélecteur de Chessground ne s'affiche
        // pas quand la saisie est désactivée (PlayerSide.none). On affiche donc notre propre
        // sélecteur (voir build) ; le coup sera envoyé dans _onBlindPromotionChosen.
        setState(() => _blindPromotion = move);
      } else {
        ref.read(ctrlProvider.notifier).onUserMove(normalizedMove);
      }
      return;
    }

    // Coup illégal : si la 2e case contient une pièce du joueur, on change la sélection
    // vers elle ; sinon on désélectionne.
    final isOwnPiece = position.board.pieceAt(to)?.color == position.turn;
    setState(() => _blindSelected = isOwnPiece ? tapped : null);
  }

  // [MODE AVEUGLE] AJOUT (promotion) : le joueur a choisi la pièce de promotion.
  // On envoie le coup complet (départ, arrivée, pièce choisie) au contrôleur.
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

    // [MODE AVEUGLE] AJOUT : true tant que le plateau est figé sur la position reculée.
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
          // [MODE AVEUGLE] AJOUT : le plateau doit aussi se mettre à jour quand il est
          // débloqué à la fin du puzzle. Sans cette ligne, un puzzle terminé par un mat
          // ne change aucune des valeurs ci-dessus (la partie est finie avant et après),
          // et le plateau restait sur la position reculée.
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
        // [MODE AVEUGLE] AJOUT : nouveau puzzle, on efface la case sélectionnée
        // et un éventuel sélecteur de promotion ouvert.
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
        // [MODE AVEUGLE] AJOUT : un coup a été joué, on efface la case sélectionnée
        // et un éventuel sélecteur de promotion ouvert.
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
        // Inchangé : sert aux coups normaux et au choix de la pièce de promotion.
        ref.read(ctrlProvider.notifier).onUserMove(move);
      },
      orientation: widget.orientation,
      shapes: widget.shapes,
      settings: widget.settings,
    );

    // [MODE AVEUGLE] MODIFICATION : le plateau est maintenant dans un Stack carré, pour pouvoir
    // superposer (1) le surlignage de la case sélectionnée et (2) la couche tactile.
    // Le plateau reste le premier enfant : son état est conservé quand les autres apparaissent.
    final cell = widget.size / 8;
    final selected = _blindSelected;
    final isWhiteView = widget.orientation == Side.white;

    // [MODE AVEUGLE] MODIFICATION (promotion) : valeurs utilisées par le sélecteur de promotion
    // affiché plus bas. Elles sont calculées ici car un "if" dans une liste d'enfants ne peut pas
    // contenir de variables locales. On copie _blindPromotion dans une variable locale pour que
    // Dart sache qu'elle n'est pas null à l'intérieur du "if" (plus besoin de "!").
    final promotion = _blindPromotion;
    // Colonne et rangée de la case d'arrivée À L'ÉCRAN (l'orientation compte).
    final promotionCol = promotion == null
        ? 0
        : (isWhiteView ? promotion.to.file : 7 - promotion.to.file);
    final promotionRow = promotion == null
        ? 0
        : (isWhiteView ? 7 - promotion.to.rank : promotion.to.rank);
    // Ordre des pièces : la dame est toujours la plus proche du bord de l'écran.
    // Case en haut : la colonne descend depuis elle ; case en bas : elle remonte.
    final promotionRoles = promotionRow == 0
        ? const [Role.queen, Role.knight, Role.rook, Role.bishop]
        : const [Role.bishop, Role.rook, Role.knight, Role.queen];
    // Le camp qui promeut (celui dont c'est le tour), pour choisir la couleur des pièces.
    final promotionSide = ref.read(ctrlProvider).currentPosition.turn;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        clipBehavior: Clip.none, // ne pas couper les ombres du plateau (tablettes)
        children: [
          board,
          // Surlignage de la case de départ sélectionnée.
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
          // Couche tactile transparente par-dessus le plateau, active seulement en mode aveugle.
          // HitTestBehavior.opaque : elle capte les touches même sur les cases vides.
          if (isBlind)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) => _onBlindTap(details.localPosition),
              ),
            ),
          // [MODE AVEUGLE] MODIFICATION (promotion) : sélecteur de pièce, par-dessus tout le reste.
          // Il est écrit directement ici (et non dans un widget privé séparé) car il n'est utilisé
          // qu'à cet endroit. Le fond assombri capte les touches : toucher à côté des pièces
          // annule la promotion.
          if (isBlind && promotion != null)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _blindPromotion = null),
                child: ColoredBox(
                  color: Colors.black54, // fond assombri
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
                                // Le joueur a choisi : on envoie le coup complet au contrôleur.
                                onTap: () => _onBlindPromotionChosen(role),
                                child: Container(
                                  width: cell,
                                  height: cell,
                                  decoration: const BoxDecoration(
                                    color: Colors.white70, // cercle clair derrière chaque pièce
                                    shape: BoxShape.circle,
                                  ),
                                  // Mêmes images de pièces que le plateau (jeu de pièces choisi
                                  // dans les réglages du plateau).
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
