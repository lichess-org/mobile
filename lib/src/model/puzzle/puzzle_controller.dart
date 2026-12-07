import 'dart:async';

import 'package:collection/collection.dart' show IterableExtension;
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_difficulty.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_preferences.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_providers.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_queue_filler.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_repository.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_session.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/move_feedback.dart';
import 'package:lichess_mobile/src/service/puzzle_service.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';
import 'package:logging/logging.dart';

part 'puzzle_controller.freezed.dart';

final _logger = Logger('PuzzleController');

final puzzleControllerProvider = NotifierProvider.autoDispose
    .family<PuzzleController, PuzzleState, PuzzleContext>(
      PuzzleController.new,
      name: 'PuzzleControllerProvider',
    );

class PuzzleController(final PuzzleContext initialContext) extends Notifier<PuzzleState> {
  static final Uri socketUri = Uri(path: '/analysis/socket/v5');

  late Branch _gameTree;
  Timer? _firstMoveTimer;
  Timer? _viewSolutionTimer;
  IList<PuzzleId>? _replayRemaining;

  Future<PuzzleService> get _service => ref.read(puzzleServiceFactoryProvider)(
    queueLength: offlineQueueLengthForAngle(
      initialContext.angle,
      ref.read(puzzlePreferencesProvider).nbOfflinePuzzles,
    ),
  );

  @override
  PuzzleState build() {
    ref.onDispose(() {
      _firstMoveTimer?.cancel();
      _viewSolutionTimer?.cancel();
    });

    // we might not have the user rating yet so let's update it now
    // then it will be updated on each puzzle completion
    if (initialContext.userId != null) {
      _updateUserRating();
    }

    _replayRemaining = initialContext.replayRemaining;

    return _loadNewContext(initialContext);
  }

  PuzzleRepository get _repository => ref.read(puzzleRepositoryProvider);

  Future<void> _updateUserRating() async {
    try {
      final data = await _repository.selectBatch(nb: 0);
      final glicko = data.glicko;
      if (glicko != null) {
        state = state.copyWith(glicko: glicko);
      }
    } catch (e, st) {
      _logger.warning('Failed to update user rating:', e, st);
    }
  }

  PuzzleState _loadNewContext(PuzzleContext context) {
    final root = Root.fromPgnMoves(context.puzzle.game.pgn);
    _gameTree = root.nodeAt(root.mainlinePath.penultimate) as Branch;

    // update puzzles that are remaining in replay
    _replayRemaining = context.replayRemaining;

    // play first move after 1 second
    _firstMoveTimer = Timer(const Duration(seconds: 1), () {
      _setPath(state.initialPath, firstMove: true);
    });

    final initialPath = UciPath.fromId(_gameTree.children.first.id);

    // [MODE AVEUGLE]
    final prefs = ref.read(puzzlePreferencesProvider); // lit les préférences du joueur
    String? blindFen; // FEN reculé (null si le mode aveugle est désactivé)
    IList<String>? hiddenMoves; // coups retirés (null si le mode aveugle est désactivé)
    if (prefs.blindMode) {
      // Si le mode aveugle est activé, on calcule la position reculée
      // du nombre de coups choisi dans les paramètres.
      final blind = context.puzzle.createBlindPosition(prefs.nbBlindMoves);
      blindFen = blind.blindFen;
      hiddenMoves = blind.hiddenMoves;
    }
    // Plus bas, blindFen et hiddenMoves sont passés au PuzzleState,
    // qui les garde en mémoire pour l'affichage.

    return PuzzleState(
      puzzle: context.puzzle,
      glicko: context.glicko,
      mode: PuzzleMode.load,
      root: _gameTree.view,
      initialPosition: _gameTree.position,
      blindFen: blindFen,
      hiddenMoves: hiddenMoves,
      initialPath: initialPath,
      currentPath: UciPath.empty,
      node: _gameTree.view,
      pov: _gameTree.nodeAt(initialPath).position.ply.isEven ? Side.white : Side.black,
      hintShown: false,
      resultSent: false,
      isChangingDifficulty: false,
      shouldBlinkNextArrow: false,
    );
  }

  Future<void> onUserMove(Move move) async {
    _addMove(move);

    if (state.mode == PuzzleMode.play) {
      state = state.copyWith(hintSquare: null);
      final nodeList = _gameTree.branchesOn(state.currentPath).toList();
      final movesToTest = nodeList.sublist(state.initialPath.size).map((e) => e.sanMove);

      final isGoodMove = state.puzzle.testSolution(movesToTest);

      if (isGoodMove) {
        state = state.copyWith(feedback: PuzzleFeedback.good);

        final nextUci = state.puzzle.puzzle.solution.getOrNull(movesToTest.length);
        // checkmate is always a win
        if (movesToTest.last.isCheckmate) {
          _completePuzzle();
        }
        // another puzzle move: let's continue
        else if (nextUci != null) {
          final correctPath = state.currentPath;
          await Future<void>.delayed(const Duration(milliseconds: 500));
          final (nextPath, _) = _gameTree.addMoveAt(correctPath, Move.parse(nextUci)!);
          if (nextPath != null) {
            _setPath(nextPath, isNavigating: true);
          }
        }
        // no more puzzle move: it's a win
        else {
          _completePuzzle();
        }
      } else {
        state = state.copyWith(feedback: PuzzleFeedback.bad);
        _onFailOrWin(PuzzleResult.lose);
        if (initialContext.isPuzzleStreak != true) {
          final wrongPath = state.currentPath;
          await Future<void>.delayed(const Duration(milliseconds: 500));
          _gameTree.deleteAt(wrongPath);
          _setPath(wrongPath.penultimate);
        }
      }
    }
  }

  void userNext() {
    _viewSolutionTimer?.cancel();
    _goToNextNode(isNavigating: true);
  }

  void userPrevious() {
    _viewSolutionTimer?.cancel();
    _goToPreviousNode(isNavigating: true);
  }

  void viewSolution() {
    if (state.mode == PuzzleMode.view) return;

    _mergeSolution();

    state = state.copyWith(root: _gameTree.view, node: _gameTree.branchAt(state.currentPath).view);

    _onFailOrWin(PuzzleResult.lose);

    state = state.copyWith(mode: PuzzleMode.view);

    _viewSolutionTimer = Timer(const Duration(milliseconds: 800), () {
      _goToNextNode();

      if (state.canGoNext) {
        state = state.copyWith(shouldBlinkNextArrow: true);
      }
    });
  }

  void toggleHint() {
    if (state.hintSquare == null && state._nextSolutionMove != null) {
      state = state.copyWith(hintShown: true, hintSquare: state._nextSolutionMove!.from);
    } else {
      state = state.copyWith(hintSquare: null);
    }
  }

  void skipMove() {
    if (initialContext.isPuzzleStreak == true && state._nextSolutionMove != null) {
      onUserMove(state._nextSolutionMove!);
    }
  }

  Future<PuzzleContext?> changeDifficulty(PuzzleDifficulty difficulty) async {
    state = state.copyWith(isChangingDifficulty: true);

    await ref.read(puzzlePreferencesProvider.notifier).setDifficulty(difficulty);

    final nextPuzzleFuture = (await _service).resetBatch(
      userId: initialContext.userId,
      angle: initialContext.angle,
    );

    state = state.copyWith(isChangingDifficulty: false);

    // Wait for the reset to land before topping the queue back up: [resetBatch]
    // saves a batch built from a snapshot taken before its own request, without
    // merging, so a fill running concurrently would see its writes overwritten,
    // and its "the queue did not grow" check would then stop it early, below
    // the configured count.
    final nextPuzzle = await nextPuzzleFuture;

    // Difficulty invalidates the queue, so resetBatch only refetched one batch
    // (capped at 50 by the server). Top the queue back up to the configured
    // count in the background, matching the settings-change behaviour.
    if (ref.mounted) {
      unawaited(
        ref
            .read(puzzleQueueFillerProvider.notifier)
            .fill(userId: initialContext.userId, angle: initialContext.angle),
      );
    }

    return nextPuzzle;
  }

  void onLoadPuzzle(PuzzleContext nextContext) {
    state = _loadNewContext(nextContext);
  }

  Future<PuzzleContext?> _nextReplayPuzzle() async {
    final remaining = _replayRemaining;
    if (remaining == null || remaining.isEmpty) return null;
    try {
      final nextPuzzle = await _repository.fetch(remaining.first);
      return PuzzleContext(
        puzzle: nextPuzzle,
        angle: initialContext.angle,
        userId: initialContext.userId,
        replayRemaining: remaining.removeAt(0),
      );
    } catch (_) {
      return null;
    }
  }

  void _goToNextNode({bool isNavigating = false}) {
    if (state.node.children.isEmpty) return;
    _setPath(state.currentPath + state.node.children.first.id, isNavigating: isNavigating);
  }

  void _goToPreviousNode({bool isNavigating = false}) {
    _setPath(state.currentPath.penultimate, isNavigating: isNavigating);
  }

  Future<void> _completePuzzle() async {
    state = state.copyWith(mode: PuzzleMode.view);
    await _onFailOrWin(state.result ?? PuzzleResult.win);
  }

  Future<void> _onFailOrWin(PuzzleResult result) async {
    if (state.resultSent) return;

    state = state.copyWith(result: result, resultSent: true);

    final soundService = ref.read(soundServiceProvider);

    if (initialContext.isPuzzleStreak == true) {
      // one fail and streak is over
      if (result == PuzzleResult.lose) {
        soundService.play(Sound.error);
        await Future<void>.delayed(const Duration(milliseconds: 500));
        _setPath(state.currentPath.penultimate);
        _mergeSolution();
        state = state.copyWith(
          mode: PuzzleMode.view,
          root: _gameTree.view,
          node: _gameTree.branchAt(state.currentPath).view,
        );
      }
    } else {
      ref
          .read(
            puzzleSessionProvider((userId: initialContext.userId, angle: initialContext.angle))
                .notifier,
          )
          .addAttempt(state.puzzle.puzzle.id, win: result == PuzzleResult.win);

      final currentPuzzle = state.puzzle.puzzle;
      final PuzzleContext? next;
      if (initialContext.replayRemaining != null) {
        final service = await _service;
        await service.solve(
          userId: initialContext.userId,
          angle: initialContext.angle,
          puzzle: state.puzzle,
          solution: PuzzleSolution(
            id: state.puzzle.puzzle.id,
            win: state.result == PuzzleResult.win,
            rated:
                initialContext.userId != null &&
                !state.hintShown &&
                ref.read(puzzlePreferencesProvider).rated,
          ),
        );
        next = await _nextReplayPuzzle();
      } else {
        final service = await _service;
        next = currentPuzzle.id == initialContext.puzzle.puzzle.id && initialContext.casual == true
            ? await service.nextPuzzle(userId: initialContext.userId, angle: initialContext.angle)
            : await service.solve(
                userId: initialContext.userId,
                angle: initialContext.angle,
                puzzle: state.puzzle,
                solution: PuzzleSolution(
                  id: state.puzzle.puzzle.id,
                  win: state.result == PuzzleResult.win,
                  rated:
                      initialContext.userId != null &&
                      !state.hintShown &&
                      ref.read(puzzlePreferencesProvider).rated,
                ),
              );
      }

      ref.invalidate(puzzleRecentActivityProvider);

      if (!ref.mounted) return;

      state = state.copyWith(nextContext: next);

      final rounds = next?.rounds;
      if (rounds != null) {
        ref
            .read(
              puzzleSessionProvider((userId: initialContext.userId, angle: initialContext.angle))
                  .notifier,
            )
            .setRatingDiffs(rounds);
      }

      if (next != null &&
          result == PuzzleResult.win &&
          ref.read(puzzlePreferencesProvider).autoNext) {
        onLoadPuzzle(next);
      }
    }
  }

  void _setPath(UciPath path, {bool isNavigating = false, bool firstMove = false}) {
    final newNode = _gameTree.branchAt(path).view;
    final sanMove = newNode.sanMove;
    if (!isNavigating) {
      final isForward = path.size > state.currentPath.size;
      if (isForward) {
        final isCheck = sanMove.isCheck;
        if (sanMove.isCapture) {
          ref.read(moveFeedbackServiceProvider).captureFeedback(Variant.standard, check: isCheck);
        } else {
          ref.read(moveFeedbackServiceProvider).moveFeedback(check: isCheck);
        }
      }
    } else {
      // when isNavigating moves fast we don't want haptic feedback
      final soundService = ref.read(soundServiceProvider);
      if (sanMove.isCapture) {
        soundService.play(Sound.capture);
      } else {
        soundService.play(Sound.move);
      }
    }
    state = state.copyWith(
      mode: firstMove ? PuzzleMode.play : state.mode,
      currentPath: path,
      root: _gameTree.view,
      node: newNode,
      lastMove: sanMove.move,
      shouldBlinkNextArrow: false,
      // [MODE AVEUGLE] AJOUT : coups joués depuis le début du puzzle, recalculés à chaque
      // changement de position (coup du joueur, réponse, retour en arrière, coup refusé).
      playedMoves: _gameTree
          .branchesOn(path)
          .skip(state.initialPath.size)
          .map((e) => e.sanMove.san)
          .toIList(),
    );
  }

  String makePgn() {
    final initPosition = _gameTree.nodeAt(state.initialPath).position;
    var currentPosition = initPosition;
    final pgnMoves = state.puzzle.puzzle.solution.fold<List<String>>([], (List<String> acc, move) {
      final moveObj = Move.parse(move);
      if (moveObj != null) {
        final String san;
        (currentPosition, san) = currentPosition.makeSan(moveObj);
        return acc..add(san);
      }
      return acc;
    });
    final pgn =
        '[FEN "${initPosition.fen}"][Site "${lichessUri('/training/${state.puzzle.puzzle.id}')}"]${pgnMoves.join(' ')}';
    return pgn;
  }

  void _addMove(Move move) {
    final (newPath, _) = _gameTree.addMoveAt(
      state.currentPath,
      move,
      prepend: state.mode == PuzzleMode.play,
    );
    if (newPath != null) {
      _setPath(newPath);
    }
  }

  void _mergeSolution() {
    final initialNode = _gameTree.nodeAt(state.initialPath);
    final (_, newNodes) = state.puzzle.puzzle.solution.foldIndexed(
      (initialNode.position, IList<Branch>(const [])),
      (index, previous, uci) {
        final moveObj = Move.parse(uci)!;
        final (pos, nodes) = previous;
        final normalizedMove = _gameTree.normalizeMove(pos, moveObj);
        final (newPos, newSan) = pos.makeSan(normalizedMove);
        return (
          newPos,
          nodes.add(Branch(position: newPos, sanMove: SanMove(newSan, normalizedMove))),
        );
      },
    );
    _gameTree.addNodesAt(state.initialPath, newNodes, prepend: true);
  }
}

enum PuzzleMode() {
  load,
  play,
  view,
}

enum PuzzleResult() {
  win,
  lose,
}

enum PuzzleFeedback() {
  good,
  bad,
}

@freezed
sealed class const PuzzleState._() with _$PuzzleState {
  const factory({
    required Puzzle puzzle,
    required PuzzleGlicko? glicko,
    required PuzzleMode mode,
    required Position initialPosition,
    required UciPath initialPath,
    required UciPath currentPath,
    required Side pov,
    required ViewBranch node,
    required ViewNode root,
    String? blindFen,
    IList<String>? hiddenMoves,
    IList<String>? playedMoves, // [MODE AVEUGLE] coups joués depuis le début du puzzle (SAN)
    Move? lastMove,
    PuzzleResult? result,
    PuzzleFeedback? feedback,
    required bool hintShown,
    Square? hintSquare,
    required bool resultSent,
    required bool isChangingDifficulty,
    required bool shouldBlinkNextArrow,
    PuzzleContext? nextContext,
  }) = _PuzzleState;

  /// [MODE AVEUGLE]
  /// Texte des coups cachés, par exemple "Qxh7, Kxh7".
  /// Renvoie null si le mode aveugle est désactivé (ou s'il n'y a rien à cacher).
  String? get hiddenMovesText {
    final hidden = hiddenMoves; // on copie dans une variable locale
    // (Dart ne peut garantir qu'un champ
    // reste non-null qu'avec une variable locale)
    if (hidden == null || hidden.isEmpty) return null; // rien à afficher
    return hidden.join(', '); // ["Qxh7","Kxh7"] devient "Qxh7, Kxh7"
  }

  /// [MODE AVEUGLE] Texte des coups cachés suivis des coups joués depuis le début du puzzle,
  /// par exemple "Qxh7, Kxh7, Rh3, Kg8". Null si le mode aveugle est désactivé.
  String? get allMovesText {
    final hidden = hiddenMovesText;
    if (hidden == null) return null; // mode aveugle désactivé : rien à afficher
    final played = playedMoves;
    if (played == null || played.isEmpty) return hidden;
    return '$hidden, ${played.join(', ')}';
  }

  Position get currentPosition => node.position;

  /// Le plateau affiche la position reculée tant que le puzzle n'est pas terminé.
  bool get isBlindFrozen => blindFen != null && mode != PuzzleMode.view;

  /// Message affiché en mode aveugle après un coup correct quand il reste des coups.
  /// Null dans tous les autres cas.
  String? get blindFeedbackText {
    // Seulement en mode aveugle et pendant que le puzzle est en cours.
    if (blindFen == null || mode != PuzzleMode.play) return null;

    // Nombre de coups joués depuis le début du puzzle :
    // 1 = le joueur vient de jouer, 2 = l'adversaire vient de répondre, 3 = le joueur rejoue...
    final nbPlayed = currentPath.size - initialPath.size;

    // On n'affiche le message que lorsque l'adversaire vient de répondre
    // (nombre pair et supérieur à 0) et que le dernier coup du joueur était bon.
    if (nbPlayed <= 0 || nbPlayed.isOdd) return null;
    if (feedback != PuzzleFeedback.good) return null;

    // node = dernier coup joué dans l'arbre = la réponse de l'adversaire ; .san = sa notation.
    return 'Correct move, there are still more moves. They replied with ${node.sanMove.san}';
  }

  String get fen => isBlindFrozen ? blindFen! : node.position.fen;

  bool get canGoNext => node.children.isNotEmpty;

  bool get canGoBack => currentPath.size > initialPath.penultimate.size;

  NormalMove? get _nextSolutionMove {
    final uci = puzzle.puzzle.solution.getOrNull(currentPath.size - initialPath.size);
    return uci == null ? null : NormalMove.fromUci(uci);
  }

  AnalysisOptions makeAnalysisOptions(String Function() makePgn) {
    return AnalysisOptions.pgn(
      id: puzzle.puzzle.id,
      orientation: pov,
      pgn: makePgn(),
      isComputerAnalysisAllowed: true,
      variant: Variant.standard,
      initialMoveCursor: 0,
    );
  }
}
