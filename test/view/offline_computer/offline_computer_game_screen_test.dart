import 'dart:convert';
import 'dart:io';

import 'package:chessground/chessground.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/eval.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/common/time_increment.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/model/engine/practice_analyser.dart';
import 'package:lichess_mobile/src/model/engine/practice_comment.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/offline_computer_game.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/offline_computer/computer_analysis.dart';
import 'package:lichess_mobile/src/model/offline_computer/offline_computer_clock.dart';
import 'package:lichess_mobile/src/model/offline_computer/offline_computer_game_controller.dart';
import 'package:lichess_mobile/src/model/offline_computer/offline_computer_game_preferences.dart';
import 'package:lichess_mobile/src/model/offline_computer/offline_computer_game_storage.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/service/weights_service.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_player_widget.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/offline_computer/offline_computer_game_screen.dart';
import 'package:lichess_mobile/src/view/offline_computer/opponent_settings.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/clock.dart';
import 'package:lichess_mobile/src/widgets/material_diff.dart';
import 'package:lichess_mobile/src/widgets/move_list.dart';
import 'package:lichess_mobile/src/widgets/pockets.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../binding.dart';
import '../../model/engine/fake_engine.dart';
import '../../service/fake_weights_service.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

class MockOfflineComputerGameStorage() extends Mock implements OfflineComputerGameStorage;

void main() {
  TestLichessBinding.ensureInitialized();

  setUpAll(() {
    final game = OfflineComputerGame(
      id: const StringId('test-game-id'),
      steps: [const GameStep(position: Chess.initial)].lock,
      meta: GameMeta(
        createdAt: DateTime.now(),
        rated: false,
        variant: Variant.standard,
        speed: Speed.classical,
        perf: Perf.classical,
      ),
      initialFen: null,
      status: GameStatus.started,
      playerSide: Side.white,
      opponentSpec: const StockfishOpponentSpec(StockfishLevel.level1),
      humanPlayer: const Player(onGame: true),
      enginePlayer: enginePlayerFor(const StockfishOpponentSpec(StockfishLevel.level1)),
    );
    registerFallbackValue(game);
    registerFallbackValue(SavedOfflineComputerGame(game: game));
  });

  group('Offline computer game', () {
    setUp(() {
      // Use LegalMoveEngine which returns valid moves for each position
      fakeEngine = LegalMoveEngine();
    });

    testWidgets('New game dialog is shown on startup with all options', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OfflineComputerGameScreen(),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify new game bottom sheet is displayed

      // Verify the opponent settings are shown, on the default opponent
      expect(find.byType(OpponentSettings), findsOneWidget);
      expect(find.text('Level: 4'), findsOneWidget);

      // Verify side selection (label is "Side" with value showing default "Random side")
      expect(find.text('Side'), findsOneWidget);
      expect(find.text('Random side'), findsOneWidget);

      // Verify play button
      expect(find.text('Play'), findsOneWidget);
    });

    testWidgets('Can start a new game with default settings', (tester) async {
      await initOfflineComputerGame(tester);

      expect(find.byType(Chessboard), findsOneWidget);
      expect(find.text('Play against computer'), findsOneWidget);

      expect(find.byType(BottomBar), findsOneWidget);
      expect(find.byIcon(Icons.menu), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.arrow_uturn_left), findsNothing);
      expect(find.byIcon(CupertinoIcons.flag), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.lightbulb), findsOneWidget);

      // Verify Stockfish player info with default level (level 4)
      expect(find.textContaining('Stockfish'), findsOneWidget);
      expect(find.textContaining('4'), findsWidgets);
    });

    testWidgets('Selecting a move shows that position and highlights the move', (tester) async {
      await initOfflineComputerGame(tester);
      expect(find.byType(InlineMoveItem), findsNothing);

      await playMove(tester, 'e2', 'e4');
      await tester.pumpAndSettle();
      expect(find.byType(InlineMoveItem), findsNWidgets(2));

      await tester.tap(find.text('e4'));
      await tester.pump();
      final e4 = find.ancestor(of: find.text('e4'), matching: find.byType(InlineMoveItem));
      expect(tester.widget<InlineMoveItem>(e4).current, isTrue);
      expect(boardHasPiece(tester, Square.e4, Piece.whitePawn), isTrue);
      expect(boardHasPiece(tester, Square.b8, Piece.blackKnight), isTrue);
      expect(getBoardLastMove(tester), Move.parse('e2e4'));

      await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
      await tester.pump();
      expect(tester.widget<InlineMoveItem>(e4).current, isFalse);
      expect(getBoardLastMove(tester), isNull);
      final board = tester.getRect(find.byType(Chessboard));
      await tester.tapAt(squareOffset(Square.g1, board));
      await tester.pump();
      expect(getBoardValidMoves(tester), isEmpty);
      await tester.tapAt(squareOffset(Square.f3, board));
      await tester.pump();
      expect(boardHasPiece(tester, Square.g1, Piece.whiteKnight), isTrue);
      expect(find.byType(InlineMoveItem), findsNWidgets(2));

      final next = find.byIcon(CupertinoIcons.chevron_forward);
      await tester.tap(next);
      await tester.pump();
      await tester.tap(next);
      await tester.pumpAndSettle();
      await playMove(tester, 'g1', 'f3');
      await tester.pumpAndSettle();
      expect(boardHasPiece(tester, Square.f3, Piece.whiteKnight), isTrue);
    }, variant: kPlatformVariant);

    testWidgets('Hints run on the analysis engine, beside the resident opponent', (tester) async {
      // The payoff of two resident engines. The opponent needs Fairy-Stockfish for its negative
      // skill levels, but the hints no longer have to be computed by it: they go to the engine the
      // user chose for analysis, and neither engine is quit to make room for the other.
      final engine = MultiPvEngine();
      fakeEngine = engine;

      await initOfflineComputerGame(tester);

      await playMove(tester, 'e2', 'e4');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      // The opponent has answered, and the hints for the player's turn have been computed.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(engine.sessions.map((session) => session.spec.label).toSet(), {
        'variant',
        'light',
      }, reason: 'the opponent plays on Fairy while the hints are computed on the light Stockfish');
      expect(
        engine.quitCount,
        0,
        reason: 'neither engine is quit between the opponent move and the hints',
      );
    });

    testWidgets('The analysis keeps running after the hints unlock', (tester) async {
      // The point of the continuous analysis: a usable eval unlocks the hints promptly, and the
      // search then runs on to the target depth while the player thinks, instead of the engine
      // sitting idle exactly when the device is free.
      final engine = AnalysisTestEngine();
      fakeEngine = engine;

      await initOfflineComputerGame(tester, variant: Variant.crazyhouse);

      engine.emitDepthRange(toDepth: kPracticeUsableDepth);
      await tester.pump(kEngineEvalEmissionThrottleDelay * 2);

      final hintButton = find.ancestor(
        of: find.byIcon(CupertinoIcons.lightbulb),
        matching: find.byType(BottomBarButton),
      );
      expect(
        tester.widget<BottomBarButton>(hintButton).onTap,
        isNotNull,
        reason: 'the hints unlock at the usable depth',
      );
      expect(engine.stopCount, 0, reason: 'and the search is still running');

      engine.emitDepthRange(toDepth: kPracticeTargetDepth);
      await tester.pump(kEngineEvalEmissionThrottleDelay * 2);

      expect(engine.stopCount, 1, reason: 'the target depth is where the engine is let go idle');
    });

    testWidgets('The analysis does not survive the app going to the background', (tester) async {
      // A search that runs for as long as the player thinks must not go on running with the app
      // out of sight — which is a problem the old one-burst-per-move model never had.
      final engine = AnalysisTestEngine();
      fakeEngine = engine;

      await initOfflineComputerGame(tester, variant: Variant.crazyhouse);

      engine.emitDepthRange(toDepth: kPracticeUsableDepth - 2);
      await tester.pump(kEngineEvalEmissionThrottleDelay * 2);
      expect(engine.stopCount, 0);

      // The full sequence: the app installs [AppLifecycleListener]s, which assert on a transition
      // the platform cannot make.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();

      expect(engine.stopCount, 1, reason: 'the analysis is given up when the screen goes away');

      engine.resetTracking();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(
        engine.requestedPositions,
        hasLength(1),
        reason: 'and the position the game is at is analysed again when it comes back',
      );
    });

    testWidgets('A variant game sizes its one engine once, and keeps it', (tester) async {
      // On a variant the opponent and the hints are the same Fairy-Stockfish, so they have to ask
      // it for the same options: `setoption name Hash` reallocates and clears the transposition
      // table, and two roles disagreeing about it would throw the search away several times a move.
      final engine = MultiPvEngine();
      fakeEngine = engine;

      await initOfflineComputerGame(tester, variant: Variant.crazyhouse);

      await playMove(tester, 'e2', 'e4');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      // The opponent has answered, and the hints for the player's turn have been computed.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(engine.sessions.map((session) => session.spec.label).toSet(), {'variant'});
      expect(
        engine.commands.where((command) => command.startsWith('setoption name Hash')),
        hasLength(1),
      );
      expect(
        engine.commands.where((command) => command.startsWith('setoption name Threads')),
        hasLength(1),
      );
    });

    testWidgets('Crazyhouse pockets follow the selected move and reject drops in replay', (
      tester,
    ) async {
      await initOfflineComputerGame(
        tester,
        variant: Variant.crazyhouse,
        fen: 'rnb1kbnr/ppp1pppp/8/3q4/8/8/PPPP1PPP/RNBQKBNR[Pp] w KQkq - 0 3',
      );

      expect(find.byType(PocketsMenu), findsNWidgets(2));
      final whitePawnCount = find.descendant(
        of: find.byKey(const ValueKey('pocket-whitepawn')),
        matching: find.text('1'),
      );
      expect(whitePawnCount, findsOneWidget);

      await playDropMove(tester, Side.white, Role.pawn, 'c4');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(boardHasPiece(tester, Square.c4, Piece.whitePawn), isTrue);
      expect(whitePawnCount, findsNothing);

      final controller = offlineGameContainer(tester)
          .read(offlineComputerGameControllerProvider.notifier);
      controller.cursorAt(0);
      await tester.pump();
      expect(whitePawnCount, findsOneWidget);
      final board = tester.getRect(find.byType(Chessboard));
      final pocket = tester.getCenter(find.byKey(const ValueKey('pocket-whitepawn')));
      await tester.dragFrom(pocket, squareOffset(Square.c4, board) - pocket);
      await tester.pump();
      expect(getBoardPieces(tester)[Square.c4], isNull);
      expect(whitePawnCount, findsOneWidget);
    });

    testWidgets(
      'During replay, the engine searches the live position and the controller appends its reply once',
      (tester) async {
        final engine = _ReplayTestEngine(
          holdSearch: (session) => session.spec.label == 'variant' && session.position?.ply == 1,
        );
        fakeEngine = engine;
        await initOfflineComputerGame(tester, boardPrefs: BoardPrefs.defaults);
        final container = offlineGameContainer(tester);
        final controller = container.read(offlineComputerGameControllerProvider.notifier);
        final animation = container.read(boardPreferencesProvider).pieceAnimationDuration;
        expect(animation, greaterThan(Duration.zero));

        await playMove(tester, 'e2', 'e4');
        expect(container.read(offlineComputerGameControllerProvider).isEngineThinking, isFalse);
        controller.goBack();
        await tester.pump(animation + const Duration(milliseconds: 50));

        final opponent = engine.sessions.singleWhere((session) => session.spec.label == 'variant');
        expect(opponent.position, Chess.initial.play(Move.parse('e2e4')!));
        expect(container.read(offlineComputerGameControllerProvider).isEngineThinking, isTrue);
        final next = find.byIcon(CupertinoIcons.chevron_forward);
        expect(toolbarButton(tester, next).blink, isFalse);
        opponent.emit('bestmove e7e5');
        await tester.pump();
        await tester.pump(animation + const Duration(milliseconds: 50));
        expect(toolbarButton(tester, next).blink, isTrue);

        final state = container.read(offlineComputerGameControllerProvider);
        expect(state.moves, ['e4', 'e5']);
        expect(state.stepCursor, 0);
        expect(state.isEngineThinking, isFalse);
        expect(boardHasPiece(tester, Square.e2, Piece.whitePawn), isTrue);
        expect(getBoardLastMove(tester), isNull);

        await tester.tap(next);
        await tester.pump();
        await tester.tap(next);
        await tester.pumpAndSettle();
        expect(boardHasPiece(tester, Square.e5, Piece.blackPawn), isTrue);
        expect(toolbarButton(tester, next).blink, isFalse);
        await playMove(tester, 'g1', 'f3');
        await tester.pump(animation + const Duration(milliseconds: 50));
        await tester.pumpAndSettle();
        expect(boardHasPiece(tester, Square.f3, Piece.whiteKnight), isTrue);
      },
    );

    testWidgets('Practice evaluation records its verdict on the live move during replay', (
      tester,
    ) async {
      final engine = _ReplayTestEngine(
        holdSearch: (session) =>
            session.spec.label == 'light' &&
            (session.position?.ply == 0 || session.position?.ply == 2),
      );
      fakeEngine = engine;
      await initPracticeModeGame(tester);
      final container = offlineGameContainer(tester);
      final controller = container.read(offlineComputerGameControllerProvider.notifier);

      await playMove(tester, 'e2', 'e4');
      expect(container.read(offlineComputerGameControllerProvider).isEvaluatingMove, isTrue);
      controller.goBack();
      await tester.pump();
      expect(find.textContaining('Evaluating your move'), findsNothing);

      final evaluator = engine.sessions.singleWhere((session) => session.spec.label == 'light');
      evaluator.emit('info depth 18 multipv 1 score cp 30 nodes 50000 time 1000 pv d2d4');
      evaluator.emit('info depth 18 multipv 2 score cp 25 nodes 50000 time 1000 pv e2e4');
      evaluator.emit('bestmove d2d4');
      await tester.pump(kEngineEvalEmissionThrottleDelay * 2);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();

      final state = container.read(offlineComputerGameControllerProvider);
      expect(state.isEvaluatingMove, isFalse);
      expect(state.stepCursor, 0);
      expect(state.game.steps.first.computerAnalysis?.practiceComment, isNull);
      final comment = state.game.steps[1].computerAnalysis?.practiceComment;
      expect(comment?.verdict, MoveVerdict.goodMove);
      expect(comment?.moveSuggestion?.san, 'd4');
      expect(find.text('Good move'), findsNothing);

      controller.cursorAt(state.liveStepIndex);
      await tester.pumpAndSettle();
      expect(find.text('Good move'), findsOneWidget);

      await playMove(tester, 'g1', 'f3');
      expect(container.read(offlineComputerGameControllerProvider).isEvaluatingMove, isTrue);
      controller.goBack();
      await tester.pump();
      expect(find.text('Good move'), findsNothing);

      controller.goForward();
      await tester.pumpAndSettle();
      final verdict = find.text('Good move');
      expect(verdict, findsOneWidget);
      final opacity = tester.widget<AnimatedOpacity>(
        find.ancestor(of: verdict, matching: find.byType(AnimatedOpacity)).first,
      );
      expect(opacity.opacity, 0.5);

      evaluator.emit('info depth 18 multipv 1 score cp 30 nodes 50000 time 1000 pv g1f3');
      evaluator.emit('bestmove g1f3');
      await tester.pump(kEngineEvalEmissionThrottleDelay * 2);
      await tester.pumpAndSettle();
    });

    testWidgets('Menu Takeback removes moves at the latest position', (tester) async {
      await initOfflineComputerGame(tester);

      await playMove(tester, 'e2', 'e4');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      // Verify e4 is in move list
      expect(find.text('e4'), findsOneWidget);

      // Count moves before takeback
      final movesBefore = tester.widgetList(find.byType(InlineMoveItem)).length;
      expect(movesBefore, greaterThanOrEqualTo(1));

      final container = offlineGameContainer(tester);
      final controller = container.read(offlineComputerGameControllerProvider.notifier);
      final live = container.read(offlineComputerGameControllerProvider);
      controller.cursorAt(0);
      await tester.pump();
      controller.takeback();
      controller.makeMove(Move.parse('d2d4')!);
      controller.hint();
      controller.toggleSuggestedMove(const NormalMove(from: Square.d2, to: Square.d4));
      final replay = container.read(offlineComputerGameControllerProvider);
      expect(replay.game, live.game);
      expect(replay.hintMove, isNull);
      expect(replay.showingSuggestedMove, isNull);

      controller.cursorAt(live.liveStepIndex);
      await tester.pumpAndSettle();
      expect(find.byIcon(CupertinoIcons.arrow_uturn_left), findsNothing);
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Takeback'));
      await tester.pumpAndSettle();

      // Move count should decrease
      final movesAfter = tester.widgetList(find.byType(InlineMoveItem)).length;
      expect(movesAfter, lessThan(movesBefore));
    }, variant: kPlatformVariant);

    testWidgets('Replay navigation works by touch and semantics with the move list hidden', (
      tester,
    ) async {
      await initOfflineComputerGame(
        tester,
        boardPrefs: BoardPrefs.defaults.copyWith(moveListDisplay: false, pieceAnimation: false),
      );
      await playMove(tester, 'e2', 'e4');
      await tester.pumpAndSettle();
      expect(find.byType(MoveList), findsNothing);
      final liveMove = getBoardLastMove(tester);
      expect(liveMove, isNotNull);

      final previous = find.byIcon(CupertinoIcons.chevron_back);
      final next = find.byIcon(CupertinoIcons.chevron_forward);
      void performSemanticTap(String label) {
        final node = tester.getSemantics(find.bySemanticsLabel(label));
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
        node.owner!.performAction(node.id, SemanticsAction.tap);
      }

      expect(toolbarButton(tester, next).enabled, isFalse);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Next'))
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isFalse,
      );
      performSemanticTap('Previous move');
      await tester.pump();
      expect(getBoardLastMove(tester), Move.parse('e2e4'));
      await tester.tap(previous);
      await tester.pump();
      expect(getBoardLastMove(tester), isNull);
      expect(toolbarButton(tester, previous).enabled, isFalse);
      performSemanticTap('Next');
      await tester.pump();
      expect(getBoardLastMove(tester), Move.parse('e2e4'));
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(getBoardLastMove(tester), liveMove);
      expect(toolbarButton(tester, next).enabled, isFalse);
      await playMove(tester, 'g1', 'f3');
      await tester.pumpAndSettle();
      expect(boardHasPiece(tester, Square.f3, Piece.whiteKnight), isTrue);
    }, variant: kPlatformVariant);

    testWidgets('Holding the replay arrows stops on release and at either endpoint', (
      tester,
    ) async {
      await initOfflineComputerGame(tester);
      await playMove(tester, 'e2', 'e4');
      await tester.pumpAndSettle();
      await playMove(tester, 'g1', 'f3');
      await tester.pumpAndSettle();

      final container = offlineGameContainer(tester);
      OfflineComputerGameState gameState() => container.read(offlineComputerGameControllerProvider);
      final liveIndex = gameState().liveStepIndex;
      final previous = find.byIcon(CupertinoIcons.chevron_back);
      final next = find.byIcon(CupertinoIcons.chevron_forward);

      final shortHold = await tester.startGesture(tester.getCenter(previous));
      await tester.pump(kLongPressTimeout);
      await tester.pump(const Duration(milliseconds: 200));
      expect(gameState().stepCursor, liveIndex - 2);
      await shortHold.up();
      await tester.pump(const Duration(seconds: 1));
      expect(gameState().stepCursor, liveIndex - 2);

      for (final (button, endpoint) in [(previous, 0), (next, liveIndex)]) {
        final hold = await tester.startGesture(tester.getCenter(button));
        await tester.pump(kLongPressTimeout);
        for (var step = 0; step < liveIndex; step++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(gameState().stepCursor, endpoint);
        expect(toolbarButton(tester, button).enabled, isFalse);
        await hold.up();
        await tester.pump(const Duration(seconds: 1));
        expect(gameState().stepCursor, endpoint);
      }

      final portraitToolbar = tester.element(find.byType(BottomBar));
      final hold = await tester.startGesture(tester.getCenter(previous));
      await tester.pump(kLongPressTimeout);
      expect(gameState().stepCursor, liveIndex - 1);
      await resizeOfflineGame(tester, const Size(950, 700), settle: false);
      expect(portraitToolbar.mounted, isFalse);
      expect(previous, findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(gameState().stepCursor, liveIndex - 1);
      await hold.up();
    }, variant: kPlatformVariant);

    testWidgets('The replay arrows stay when the toolbar drops other shortcuts', (tester) async {
      await initOfflineComputerGame(tester);
      await playMove(tester, 'e2', 'e4');
      await tester.pumpAndSettle();

      final (navigation, resign, hint) = toolbarCutoffs(tester);
      const navigationIcons = [CupertinoIcons.chevron_back, CupertinoIcons.chevron_forward];
      const resignIcon = [CupertinoIcons.flag];
      const allIcons = [CupertinoIcons.lightbulb, ...navigationIcons, ...resignIcon];

      void expectShortcuts(List<IconData> visible) {
        for (final icon in allIcons) {
          final finder = find.byIcon(icon);
          if (visible.contains(icon)) {
            expect(finder.hitTestable(), findsOneWidget);
          } else {
            expect(finder, findsNothing);
          }
        }
      }

      final widths = {
        hint: allIcons,
        hint - 1: [...navigationIcons, ...resignIcon],
        resign: [...navigationIcons, ...resignIcon],
        resign - 1: navigationIcons,
        navigation: navigationIcons,
      };
      for (final entry in widths.entries) {
        await resizeOfflineGame(tester, Size(entry.key, kTestSurfaceSize.height));
        expectShortcuts(entry.value);
      }

      const landscape = Size(820, 700);
      await resizeOfflineGame(tester, landscape);
      expect(find.byType(StackedMoveItem), findsNWidgets(2));
      final barWidth = tester.getSize(find.byType(BottomBar)).width;
      expect(landscape.width, greaterThan(hint));
      expect(barWidth, inInclusiveRange(resign, landscape.width - 1));
      expectShortcuts(barWidth >= hint ? allIcons : [...navigationIcons, ...resignIcon]);
    }, variant: kPlatformVariant);

    testWidgets('The compact Menu keeps game actions separate from replay', (tester) async {
      await initOfflineComputerGame(tester);
      await playMove(tester, 'e2', 'e4');
      await tester.pumpAndSettle();
      final liveMove = getBoardLastMove(tester);
      final (navigation, resign, hint) = toolbarCutoffs(tester);
      final menu = find.byIcon(Icons.menu);

      await resizeOfflineGame(tester, Size(hint - 1, kTestSurfaceSize.height));
      await tester.tap(menu);
      await tester.pumpAndSettle();
      expect(find.text('Takeback'), findsOneWidget);
      expect(find.text('Get a hint'), findsOneWidget);
      expect(find.text('Resign'), findsOneWidget);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(CupertinoIcons.flag));
      await tester.pumpAndSettle();
      expect(find.text('Are you sure?'), findsOneWidget);
      await tester.tap(find.text('No'));
      await tester.pumpAndSettle();

      await resizeOfflineGame(tester, Size(resign - 1, kTestSurfaceSize.height));
      await tester.tap(menu);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Resign'));
      await tester.pumpAndSettle();
      expect(find.text('Are you sure?'), findsOneWidget);
      await tester.tap(find.text('No'));
      await tester.pumpAndSettle();

      await resizeOfflineGame(tester, Size(navigation, kTestSurfaceSize.height));
      await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
      await tester.pump();
      expect(getBoardLastMove(tester), Move.parse('e2e4'));
      await tester.tap(menu);
      await pumpReplayTransition(tester);
      expect(find.text('Flip board'), findsOneWidget);
      expect(find.text('Takeback'), findsNothing);
      expect(find.text('Get a hint'), findsNothing);
      expect(find.text('Previous move'), findsNothing);
      expect(find.text('Next'), findsNothing);
      expect(find.text('Return to latest'), findsNothing);
      await tester.tapAt(Offset.zero);
      await pumpReplayTransition(tester);
      await tester.tap(find.byIcon(CupertinoIcons.chevron_forward));
      await tester.pumpAndSettle();
      expect(getBoardLastMove(tester), liveMove);
    }, variant: kPlatformVariant);

    for (final (label, variant, fen) in [
      ('analysis times out', Variant.standard, null),
      (
        'the evaluation only suggests a drop',
        Variant.crazyhouse,
        'r7/8/8/8/8/8/2k5/K7[N] w - - 0 12',
      ),
    ]) {
      testWidgets('Hint is unavailable when $label', (tester) async {
        final engine = _ReplayTestEngine(holdSearch: (_) => true);
        fakeEngine = engine;
        await initOfflineComputerGame(tester, variant: variant, fen: fen);
        if (fen != null) {
          final session = engine.sessions.single;
          session.emit('info depth 18 multipv 1 score cp 30 nodes 50000 time 1000 pv N@a2');
          session.emit('bestmove N@a2');
        }
        await tester.pump(
          kPracticeMaxSearchTime + kPracticeEngineStartWait + const Duration(seconds: 2),
        );
        await tester.pumpAndSettle();

        final state = offlineGameContainer(tester).read(offlineComputerGameControllerProvider);
        expect(state.isLoadingHint, isFalse);
        if (fen != null) {
          expect(
            state.currentPosition.legalMoves.values.every((squares) => squares.isEmpty),
            isTrue,
          );
          expect(state.currentAnalysis?.bestMoves?.single.move, isA<DropMove>());
        } else {
          expect(state.currentAnalysis, isNull);
        }
        expect(toolbarButton(tester, find.byIcon(CupertinoIcons.lightbulb)).enabled, isFalse);

        final (_, _, hint) = toolbarCutoffs(tester);
        await resizeOfflineGame(tester, Size(hint - 1, kTestSurfaceSize.height));
        await tester.tap(find.byIcon(Icons.menu));
        await tester.pumpAndSettle();
        expect(find.text('Get a hint'), findsNothing);
      });
    }

    testWidgets('Returning to live after an Atomic capture does not repeat the explosion', (
      tester,
    ) async {
      const fen = '7k/8/8/3p4/4P3/8/P7/K7 w - - 0 2';
      final engine = _ReplayTestEngine(holdSearch: (session) => session.position?.ply == 3);
      fakeEngine = engine;
      await initOfflineComputerGame(tester, variant: Variant.atomic, fen: fen);
      final container = offlineGameContainer(tester);
      final controller = container.read(offlineComputerGameControllerProvider.notifier);

      final board = tester.widget<Chessboard>(find.byType(Chessboard)).controller;
      await playMove(tester, 'e4', 'd5');
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(getBoardLastMove(tester), Move.parse('e4d5'));
      expect(getBoardPieces(tester)[Square.d5], isNull);
      final materialScore = find.descendant(
        of: find.byType(MaterialDifferenceDisplay),
        matching: find.text('+1'),
      );
      expect(materialScore, findsOneWidget);

      controller.goBack();
      await tester.pumpAndSettle();
      expect(materialScore, findsNothing);
      expect(boardHasPiece(tester, Square.d5, Piece.blackPawn), isTrue);
      expect(getBoardLastMove(tester), isNull);

      var updates = 0;
      void recordUpdate() => updates++;
      board.addListener(recordUpdate);
      controller.goForward();
      await tester.pump();
      board.removeListener(recordUpdate);
      expect(getBoardLastMove(tester), Move.parse('e4d5'));
      expect(materialScore, findsOneWidget);
      expect(updates, 1, reason: 'an explosion would notify the board again');

      engine.sessions.single.emit('bestmove h8g8');
      await tester.pumpAndSettle();
    });

    testWidgets('Resign button shows confirmation dialog', (tester) async {
      await initOfflineComputerGame(tester);

      // Play moves to make the game resignable (need fullmoves > 1)
      await playMove(tester, 'e2', 'e4');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      await playMove(tester, 'd2', 'd4');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // Tap resign button
      await tester.tap(find.byIcon(CupertinoIcons.flag));
      await tester.pumpAndSettle();

      // Verify confirmation dialog is shown
      expect(find.text('Resign'), findsWidgets);
      expect(find.text('Are you sure?'), findsOneWidget);
      expect(find.text('Yes'), findsOneWidget);
      expect(find.text('No'), findsOneWidget);
    });

    testWidgets(
      'Resigning during replay keeps the selection; result Analysis opens at the final move',
      (tester) async {
        await initOfflineComputerGame(tester);

        // Play moves to make the game resignable
        await playMove(tester, 'e2', 'e4');
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        await playMove(tester, 'd2', 'd4');
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        final container = offlineGameContainer(tester);
        final live = container.read(offlineComputerGameControllerProvider);
        await tester.tap(find.text('e4'));
        await tester.pump();

        await tester.tap(find.byIcon(CupertinoIcons.flag));
        await pumpReplayTransition(tester);

        // Confirm resignation
        await tester.tap(find.text('Yes'));
        await tester.pumpAndSettle();

        // Wait for result dialog timer (500ms)
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pumpAndSettle();

        // Verify result dialog is shown
        expect(find.text('Game Over'), findsOneWidget);
        expect(find.text('White resigned'), findsOneWidget);
        expect(find.text('Close'), findsOneWidget);
        expect(find.text('New game'), findsWidgets);
        expect(container.read(offlineComputerGameControllerProvider).replayCursor, 1);
        expect(toolbarButton(tester, find.byIcon(CupertinoIcons.chevron_forward)).blink, isFalse);

        await tester.tap(find.text('Analysis board'));
        await tester.pumpAndSettle();
        expect(getBoardLastMove(tester), live.game.steps.last.sanMove?.move);
      },
    );

    testWidgets('New game option in menu opens bottom sheet', (tester) async {
      await initOfflineComputerGame(tester);

      // Tap menu button
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      // Tap new game in menu
      await tester.tap(find.text('New game'));
      await tester.pumpAndSettle();

      // Verify new game bottom sheet is shown with all options
      await tester.ensureVisible(find.text('Side'));
      expect(find.text('Side'), findsOneWidget);
      expect(find.byType(OpponentSettings), findsOneWidget);
    });

    testWidgets('Menu button opens action sheet', (tester) async {
      await initOfflineComputerGame(tester);

      // Tap menu button
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      // Verify action sheet with options
      expect(find.text('New game'), findsWidgets);
    });

    testWidgets(
      'Settings icon in app bar is visible and opens unified settings sheet in standard mode',
      (tester) async {
        await initOfflineComputerGame(tester);

        // Verify settings icon is present in app bar
        final settingsIcon = find.byIcon(Icons.settings);
        expect(settingsIcon, findsOneWidget);

        await tester.tap(settingsIcon);
        await tester.pumpAndSettle();

        // In standard mode, only general settings (blindfold mode) are shown
        expect(find.text('Blindfold'), findsOneWidget);
        expect(find.text('Practice settings'), findsNothing);
        expect(find.text('Hide best move'), findsNothing);
      },
    );

    testWidgets(
      'Settings icon opens unified settings sheet with practice settings in practice mode',
      (tester) async {
        await initPracticeModeGame(tester);
        await tester.pumpAndSettle();

        // Verify settings icon is visible
        final settingsIcon = find.byIcon(Icons.settings);
        expect(settingsIcon, findsOneWidget);

        await tester.tap(settingsIcon);
        await tester.pumpAndSettle();

        // In practice mode, practice settings appear before general settings (blindfold mode)
        expect(find.text('Practice settings'), findsOneWidget);
        expect(find.text('Blindfold'), findsOneWidget);
      },
    );

    testWidgets('Playing as black shows board from black perspective', (tester) async {
      await initOfflineComputerGame(tester, side: Side.black);

      // Wait for engine to make first move
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      // Verify board is displayed
      expect(find.byType(Chessboard), findsOneWidget);

      // The Chessboard widget should have orientation set to black
      final chessboard = tester.widget<Chessboard>(find.byType(Chessboard));
      expect(chessboard.orientation, Side.black);

      // Engine should have made the first move - move list should show a move
      expect(find.byType(InlineMoveItem), findsWidgets);
    });

    testWidgets('Stockfish player info displays correctly', (tester) async {
      await initOfflineComputerGame(tester);

      // Verify Stockfish icon is displayed
      expect(find.byType(Image), findsWidgets);

      // Verify Stockfish name with level
      expect(find.text('Stockfish level 4'), findsOneWidget);
      expect(find.text('BOT'), findsOneWidget);
    });

    testWidgets('Menu does not offer Takeback at game start', (tester) async {
      await initOfflineComputerGame(tester);
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(find.text('Takeback'), findsNothing);
    });

    testWidgets('Resign button is disabled at game start', (tester) async {
      await initOfflineComputerGame(tester);

      // Find the resign button
      final resignButton = find.ancestor(
        of: find.byIcon(CupertinoIcons.flag),
        matching: find.byType(BottomBarButton),
      );
      expect(resignButton, findsOneWidget);

      // At game start, resign should be disabled (need fullmoves > 1)
      final button = tester.widget<BottomBarButton>(resignButton);
      expect(button.onTap, isNull);
    });

    testWidgets('A new game at the same level tells the engine it is a new game', (tester) async {
      // Two games at the same level are the same opponent on the same engine, and the player has
      // the first move of this one — so nothing about the opponent's first search of it says that
      // the game it belongs to is not the one the engine has just been playing.
      final engine = LegalMoveEngine();
      fakeEngine = engine;

      await initOfflineComputerGame(tester);
      await playMove(tester, 'e2', 'e4');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      final opponentEngine = engine.sessions.firstWhere(
        (session) => session.spec.label == 'variant',
      );
      opponentEngine.commands.clear();

      final container = offlineGameContainer(tester);
      container.read(offlineComputerGameControllerProvider.notifier).goBack();
      await tester.pump();
      expect(container.read(offlineComputerGameControllerProvider).isReplaying, isTrue);

      await tester.tap(find.byIcon(Icons.menu));
      await pumpReplayTransition(tester);
      await tester.tap(find.text('New game'));
      await pumpReplayTransition(tester);
      // The side picker already holds the side of the game just played.
      await tester.ensureVisible(find.text('Play'));
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      final newGame = container.read(offlineComputerGameControllerProvider);
      expect(newGame.isReplaying, isFalse);
      expect(newGame.stepCursor, 0);
      expect(getBoardLastMove(tester), isNull);
      await playMove(tester, 'd2', 'd4');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(
        engine.sessions,
        contains(opponentEngine),
        reason: 'the opponent plays both games on the one engine',
      );
      expect(opponentEngine.commands, contains('ucinewgame'));
    });

    testWidgets('Can dismiss new game bottom sheet', (tester) async {
      await initOfflineComputerGame(tester);

      // Open menu and tap new game
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New game'));
      await tester.pumpAndSettle();

      // Verify bottom sheet is shown (has Play button and the opponent settings)
      expect(find.text('Play'), findsOneWidget);
      expect(find.byType(OpponentSettings), findsOneWidget);

      // Dismiss the bottom sheet by tapping the barrier (scrim)
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      // Bottom sheet should be closed, game should still be visible
      expect(find.byType(OpponentSettings), findsNothing);
      expect(find.byType(Chessboard), findsOneWidget);
    });

    testWidgets('Can dismiss new game bottom sheet by dragging it down', (tester) async {
      await initOfflineComputerGame(tester);

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New game'));
      await tester.pumpAndSettle();
      expect(find.byType(OpponentSettings), findsOneWidget);

      await tester.fling(find.byType(OpponentSettings), const Offset(0, 600), 2000);
      await tester.pumpAndSettle();

      expect(find.byType(OpponentSettings), findsNothing);
      expect(find.byType(Chessboard), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('Can start game with a different Stockfish level', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OfflineComputerGameScreen(),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // The level is in the new game sheet
      final slider = find.byType(Slider);
      expect(slider, findsOneWidget);

      // Drag slider to change level (drag to the right for higher level)
      await tester.drag(slider, const Offset(100, 0));
      await tester.pumpAndSettle();

      expect(find.text('Level: 4'), findsNothing);

      // Select white and start game
      await selectSide(tester, Side.white);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      // Verify game started
      expect(find.byType(Chessboard), findsOneWidget);
    });

    testWidgets('A preferred Maia whose network was deleted falls back to the bundled one', (
      tester,
    ) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);
      final weights = FakeMaiaWeightsService();

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OfflineComputerGameScreen(),
        defaultPreferences: {
          PrefCategory.offlineComputerGame.storageKey: jsonEncode(
            OfflineComputerGamePrefs.defaults
                .copyWith(opponentSpec: const MaiaOpponentSpec(MaiaRating.maia2200))
                .toJson(),
          ),
        },
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
          maiaWeightsServiceProvider: maiaWeightsServiceProvider.overrideWithValue(weights),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('Strength: 2200'), findsNothing);
      expect(find.text('Strength: ${MaiaRating.defaultRating.rating}'), findsOneWidget);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(OfflineComputerGameScreen)),
      );
      expect(
        container.read(offlineComputerGamePreferencesProvider).opponentSpec,
        const MaiaOpponentSpec(MaiaRating.defaultRating),
      );
      expect(weights.downloads, isEmpty);
    });

    testWidgets('Casual switch is shown in new game dialog', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OfflineComputerGameScreen(),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify casual switch is shown (there are now 2 switches: practice mode and casual)
      expect(find.text('Casual'), findsOneWidget);
      expect(find.text('Allow takebacks and hints'), findsOneWidget);
      expect(find.text('Practice mode'), findsOneWidget);
      expect(find.text('Get feedback on your moves'), findsOneWidget);
      expect(find.byType(Switch), findsNWidgets(2));
    });

    testWidgets('Takeback and Hint are unavailable in non-casual mode', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OfflineComputerGameScreen(),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Turn off casual mode (find the switch that's part of the Casual setting tile)
      final casualSwitch = find.descendant(
        of: find.ancestor(of: find.text('Casual'), matching: find.byType(SwitchSettingTile)),
        matching: find.byType(Switch),
      );
      await tester.tap(casualSwitch);
      await tester.pump();

      // Start game
      await selectSide(tester, Side.white);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      // Play a move so takeback would normally be available
      await playMove(tester, 'e2', 'e4');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(toolbarButton(tester, find.byIcon(CupertinoIcons.lightbulb)).enabled, isFalse);
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(find.text('Takeback'), findsNothing);
    });

    testWidgets(
      'Menu Analysis opens at the viewed move and includes a reply received while Menu was open',
      (tester) async {
        final engine = _ReplayTestEngine(
          holdSearch: (session) => session.spec.label == 'variant' && session.position?.ply == 3,
        );
        fakeEngine = engine;
        final gameStorage = MockOfflineComputerGameStorage();

        final saved = _savedGameAfterE4E5();
        when(() => gameStorage.fetchGame()).thenAnswer((_) async => saved);
        when(() => gameStorage.save(any())).thenAnswer((_) async {});

        final app = await makeTestProviderScopeApp(
          tester,
          home: Builder(
            builder: (context) => Scaffold(
              appBar: AppBar(title: const Text('Test Screen')),
              body: FilledButton(
                child: const Text('Go to game'),
                onPressed: () =>
                    Navigator.of(context)
                        .push(buildScreenRoute<void>(screen: const OfflineComputerGameScreen())),
              ),
            ),
          ),
          overrides: {
            offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
              (_) => gameStorage,
            ),
          },
        );
        await tester.pumpWidget(app);

        await tester.tap(find.text('Go to game'));

        // Wait for saved game to be loaded
        await tester.pumpAndSettle();

        verify(() => gameStorage.fetchGame()).called(1);

        // Should not show new game dialog if we loaded a saved game
        expect(find.text('Game setup'), findsNothing);

        // Should load the game's current position, i.e. e4 and e5 were played
        expect(boardHasPiece(tester, Square.e2, Piece.whitePawn), isFalse);
        expect(boardHasPiece(tester, Square.e4, Piece.whitePawn), isTrue);

        expect(boardHasPiece(tester, Square.e7, Piece.blackPawn), isFalse);
        expect(boardHasPiece(tester, Square.e5, Piece.blackPawn), isTrue);

        // Move list should show the played moves
        expect(find.text('e4'), findsOneWidget);
        expect(find.text('e5'), findsOneWidget);

        await playMove(tester, 'g1', 'f3');
        await tester.pumpAndSettle();
        await tester.tap(find.text('e4'));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.menu));
        await tester.pumpAndSettle();
        final opponent = engine.sessions.singleWhere((session) => session.spec.label == 'variant');
        opponent.emit('bestmove b8c6');
        await tester.pump();
        await tester.tap(find.text('Analysis board'));
        await pumpReplayTransition(tester);

        final analysis = tester.widget<AnalysisScreen>(find.byType(AnalysisScreen));
        expect(analysis.options.initialMoveCursor, 1);
        expect(find.text('Nc6'), findsWidgets);
        expect(getBoardLastMove(tester), Move.parse('e2e4'));
        final engineHeader = find.byWidgetPredicate(
          (widget) => widget is PgnPlayerWidget && widget.player.side == .black,
        );
        expect(
          find.descendant(of: engineHeader, matching: find.text('Stockfish level 1')),
          findsOneWidget,
        );
        expect(find.descendant(of: engineHeader, matching: find.text('BOT')), findsOneWidget);
      },
    );

    testWidgets('Last move is highlighted when loading a saved game', (tester) async {
      // Regression test: interactive boards read the last move from
      // InteractiveBoardParams.lastMove, not GameLayout.lastMove (readonly only).
      // The last move of a restored game must be highlighted on the board.
      final gameStorage = MockOfflineComputerGameStorage();

      // Saved game after 1.e4 e5 — it's white's turn (the player's), so the
      // engine does not move and the last move stays e7e5.
      final saved = _savedGameAfterE4E5();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => saved);
      when(() => gameStorage.save(any())).thenAnswer((_) async {});

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OfflineComputerGameScreen(),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(getBoardLastMove(tester), Move.parse('e7e5'));

      final container = offlineGameContainer(tester);
      final controller = container.read(offlineComputerGameControllerProvider.notifier);
      controller.goBack();
      await tester.pump();
      expect(getBoardLastMove(tester), Move.parse('e2e4'));

      controller.loadGame(saved);
      await tester.pumpAndSettle();
      final loaded = container.read(offlineComputerGameControllerProvider);
      expect(loaded.stepCursor, 2);
      expect(loaded.isReplaying, isFalse);
      expect(getBoardLastMove(tester), Move.parse('e7e5'));
    });

    testWidgets('Game is saved when exiting', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();

      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);
      when(() => gameStorage.save(any())).thenAnswer((_) async {});

      final app = await makeTestProviderScopeApp(
        tester,
        home: Builder(
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('Test Screen')),
            body: FilledButton(
              child: const Text('Go to game'),
              onPressed: () =>
                  Navigator.of(context)
                      .push(buildScreenRoute<void>(screen: const OfflineComputerGameScreen())),
            ),
          ),
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);

      await tester.tap(find.text('Go to game'));
      await tester.pumpAndSettle();

      // Start a new game
      await selectSide(tester, Side.white);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      // Play a move so the game is not abortable
      await playMove(tester, 'e2', 'e4');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // Play another move to ensure game is resignable (fullmoves > 1)
      await playMove(tester, 'd2', 'd4');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // Leaving an unfinished game asks nothing: it is saved on the way out, so it can be
      // resumed or analysed later.
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(OfflineComputerGameScreen), findsNothing);
      verify(() => gameStorage.save(any())).called(1);
    });
  });

  group('Game end', () {
    setUp(() {
      fakeEngine = LegalMoveEngine();
    });

    testWidgets('Threefold repetition is offered as a draw', (tester) async {
      // The initial position, twice; the player's Ng8 brings it back a third time.
      await _loadSavedGame(
        tester,
        _savedGameFromSans(['Nf3', 'Nf6', 'Ng1', 'Ng8', 'Nf3', 'Nf6', 'Ng1'], Side.black),
      );
      await playMove(tester, 'f6', 'g8', orientation: Side.black);
      // The dialog opens after a delay.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('Threefold repetition'), findsOneWidget);
    });

    testWidgets('The same board with other castling rights is not a repetition', (tester) async {
      // The initial board, twice with castling rights; the player's Ng8 brings it back a third
      // time, after both rooks have moved.
      await _loadSavedGame(
        tester,
        _savedGameFromSans([
          'Nf3', 'Nf6', 'Ng1', 'Ng8', //
          'Nf3', 'Nf6', 'Rg1', 'Rg8', 'Rh1', 'Rh8', 'Ng1',
        ], Side.black),
      );

      await playMove(tester, 'f6', 'g8', orientation: Side.black);
      // The dialog opens after a delay.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('Threefold repetition'), findsNothing);
    });

    testWidgets('Antichess stalemate is a win for the stalemated side', (tester) async {
      // White's a6 blocks black's last pawn: black has no legal moves and wins.
      await initOfflineComputerGame(
        tester,
        variant: Variant.antichess,
        fen: '8/p7/8/P7/8/8/8/8 w - - 0 1',
      );

      await playMove(tester, 'a5', 'a6');
      await tester.pumpAndSettle(const Duration(milliseconds: 600));

      final container = ProviderScope.containerOf(tester.element(find.byType(Chessboard)));
      final game = container.read(offlineComputerGameControllerProvider).game;
      expect(game.status, GameStatus.variantEnd);
      expect(game.winner, Side.black);
    });
  });

  group('Hint feature', () {
    setUp(() {
      // Use MultiPvEngine which returns multiPv evaluation data
      fakeEngine = MultiPvEngine();
    });

    testWidgets('Hint button shows lightbulb icon', (tester) async {
      await initOfflineComputerGame(tester);

      // Verify hint button with lightbulb icon is shown
      expect(find.byIcon(CupertinoIcons.lightbulb), findsOneWidget);

      // Verify the button has "Get a hint" label
      final hintButton = find.ancestor(
        of: find.byIcon(CupertinoIcons.lightbulb),
        matching: find.byType(BottomBarButton),
      );
      expect(hintButton, findsOneWidget);
    });

    testWidgets('Hint button is disabled while hints are loading', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      late WidgetRef ref;
      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OfflineComputerGameScreen();
          },
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Start game as white
      await selectSide(tester, Side.white);
      await tester.tap(find.text('Play'));

      // Pump once to trigger hint computation but not complete it
      await tester.pump();

      // Check if hints are loading
      final gameState = ref.read(offlineComputerGameControllerProvider);

      // If loading hint, the button should be disabled
      if (gameState.isLoadingHint) {
        final hintButton = find.ancestor(
          of: find.byIcon(CupertinoIcons.lightbulb),
          matching: find.byType(BottomBarButton),
        );
        final button = tester.widget<BottomBarButton>(hintButton);
        expect(button.onTap, isNull);
      }

      // Let hints finish computing
      await tester.pumpAndSettle();
    });

    testWidgets('Hint button shows circle on board when pressed', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      late WidgetRef ref;
      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OfflineComputerGameScreen();
          },
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Start game as white
      await selectSide(tester, Side.white);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      // Wait for hints to be computed (timeout after 3 seconds)
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      final gameState = ref.read(offlineComputerGameControllerProvider);

      // If hints are available, pressing hint button should show a circle
      if (gameState.hintMoves != null && gameState.hintMoves!.isNotEmpty) {
        // No hint shown initially
        expect(gameState.hintSquare, isNull);

        // Press hint button
        await tester.tap(find.byIcon(CupertinoIcons.lightbulb));
        await tester.pump();

        // Hint square should now be set
        final updatedState = ref.read(offlineComputerGameControllerProvider);
        expect(updatedState.hintMove, equals(gameState.hintMoves!.first));
        expect(updatedState.hintSquare, isNotNull);
      }
    });

    testWidgets('Hint button cycles through hints on subsequent presses', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      late WidgetRef ref;
      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OfflineComputerGameScreen();
          },
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Start game as white
      await selectSide(tester, Side.white);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      // Wait for hints to be computed
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      final gameState = ref.read(offlineComputerGameControllerProvider);

      if (gameState.hintMoves != null && gameState.hintMoves!.length > 1) {
        // Press hint button first time
        await tester.tap(find.byIcon(CupertinoIcons.lightbulb));
        await tester.pump();

        final firstHintState = ref.read(offlineComputerGameControllerProvider);
        expect(firstHintState.hintMove, equals(gameState.hintMoves![0]));
        final firstHintSquare = firstHintState.hintSquare;

        // Press hint button second time
        await tester.tap(find.byIcon(CupertinoIcons.lightbulb));
        await tester.pump();

        final secondHintState = ref.read(offlineComputerGameControllerProvider);
        expect(secondHintState.hintMove, equals(gameState.hintMoves![1]));
        final secondHintSquare = secondHintState.hintSquare;

        // Hint square should be different (different origin)
        expect(secondHintSquare, isNot(equals(firstHintSquare)));
      }
    });

    testWidgets('A deeper eval that drops a hint leaves the shown hint where it is', (
      tester,
    ) async {
      // The analysis keeps running while a hint is on screen, and every evaluation re-sorts and
      // re-filters the hint moves. What is shown is the move the player cycled to, so it neither
      // jumps to another square under them nor — as an index into the list would — points past the
      // end of a list the new eval has shortened.
      final engine = NarrowingHintEngine();
      fakeEngine = engine;

      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);
      when(() => gameStorage.save(any())).thenAnswer((_) async {});

      late WidgetRef ref;
      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OfflineComputerGameScreen();
          },
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      await selectSide(tester, Side.white);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      final gameState = ref.read(offlineComputerGameControllerProvider);
      expect(gameState.hintMoves, hasLength(2));

      // Cycle to the second hint.
      await tester.tap(find.byIcon(CupertinoIcons.lightbulb));
      await tester.pump();
      await tester.tap(find.byIcon(CupertinoIcons.lightbulb));
      await tester.pump();

      final shownState = ref.read(offlineComputerGameControllerProvider);
      expect(shownState.hintMove, equals(gameState.hintMoves![1]));
      final shownSquare = shownState.hintSquare;
      expect(shownSquare, isNotNull);

      // A deeper eval leaves the second line far enough behind that it is no longer a hint.
      engine.emitNarrowedDepth();
      await tester.pump();

      expect(tester.takeException(), isNull);
      final narrowedState = ref.read(offlineComputerGameControllerProvider);
      expect(narrowedState.hintMoves, hasLength(1));
      expect(narrowedState.hintMove, equals(shownState.hintMove));
      expect(narrowedState.hintSquare, equals(shownSquare));
    });

    testWidgets('Hints are cleared when a move is made', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      late WidgetRef ref;
      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OfflineComputerGameScreen();
          },
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Start game as white
      await selectSide(tester, Side.white);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      // Wait for hints to be computed
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      final gameState = ref.read(offlineComputerGameControllerProvider);

      if (gameState.hintMoves != null && gameState.hintMoves!.isNotEmpty) {
        // Press hint button to show a hint
        await tester.tap(find.byIcon(CupertinoIcons.lightbulb));
        await tester.pump();

        final hintState = ref.read(offlineComputerGameControllerProvider);
        expect(hintState.hintSquare, isNotNull);

        // Play a move
        await playMove(tester, 'e2', 'e4');
        await tester.pump(const Duration(milliseconds: 200));

        // Hints should be cleared
        final afterMoveState = ref.read(offlineComputerGameControllerProvider);
        expect(afterMoveState.hintMove, isNull);
      }
    });

    testWidgets('Hint button is highlighted when hint is showing', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      late WidgetRef ref;
      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OfflineComputerGameScreen();
          },
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Start game as white
      await selectSide(tester, Side.white);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      // Wait for hints to be computed
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      final gameState = ref.read(offlineComputerGameControllerProvider);

      if (gameState.hintMoves != null && gameState.hintMoves!.isNotEmpty) {
        // Before pressing hint, button should not be highlighted
        var hintButton = find.ancestor(
          of: find.byIcon(CupertinoIcons.lightbulb),
          matching: find.byType(BottomBarButton),
        );
        var button = tester.widget<BottomBarButton>(hintButton);
        expect(button.highlighted, isFalse);

        // Press hint button
        await tester.tap(find.byIcon(CupertinoIcons.lightbulb));
        await tester.pump();

        // Button should now be highlighted
        hintButton = find.ancestor(
          of: find.byIcon(CupertinoIcons.lightbulb),
          matching: find.byType(BottomBarButton),
        );
        button = tester.widget<BottomBarButton>(hintButton);
        expect(button.highlighted, isTrue);
      }
    });

    testWidgets('Hint button is disabled when not player turn', (tester) async {
      // An opponent that takes its time, so that it is still thinking when the button is checked.
      // The analysis of the player's own position now unlocks the hints as soon as the search is
      // deep enough, which with an engine that answers instantly is immediately.
      fakeEngine = SlowEngine(const Duration(seconds: 2));
      await initOfflineComputerGame(tester, side: Side.black);

      // When playing as black, it's white's turn initially (engine's turn)
      await tester.pump(const Duration(milliseconds: 100));

      // Find the hint button
      final hintButton = find.ancestor(
        of: find.byIcon(CupertinoIcons.lightbulb),
        matching: find.byType(BottomBarButton),
      );

      // During engine's turn, hint button should be disabled
      final button = tester.widget<BottomBarButton>(hintButton);
      expect(button.onTap, isNull);

      // Let the opponent answer and the analysis of the player's turn give up, so that nothing is
      // left running behind the test.
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(kPracticeMaxSearchTime + const Duration(seconds: 2));
      await tester.pumpAndSettle();
    });
  });

  group('Time control', () {
    setUp(() {
      fakeEngine = LegalMoveEngine();
    });

    testWidgets('a game is untimed unless a clock is asked for', (tester) async {
      await initOfflineComputerGame(tester);

      expect(find.byType(Clock), findsNothing);
    });

    testWidgets('both clocks are shown, and start on the first move', (tester) async {
      const time = Duration(minutes: 5);
      await initTimedOfflineComputerGame(tester, TimeIncrement(time.inSeconds, 3));

      expect(find.byType(Clock), findsNWidgets(2));
      expect(activeClock(tester), null);
      expect(findPlayerClock(tester).timeLeft, time);
      expect(findEngineClock(tester).timeLeft, time);

      await playMove(tester, 'e2', 'e4');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      // The exchange hands the clock back to the player, each side having been given the increment
      // and charged for its own move.
      expect(activeClock(tester), Side.white);
      expect(findEngineClock(tester).timeLeft, greaterThan(time));
      expect(findPlayerClock(tester).timeLeft, lessThan(time));

      final playerTime = findPlayerClock(tester).timeLeft;
      final engineTime = findEngineClock(tester).timeLeft;
      final container = offlineGameContainer(tester);
      final controller = container.read(offlineComputerGameControllerProvider.notifier);
      controller.goBack();
      await tester.pump(const Duration(milliseconds: 100));
      final replay = container.read(offlineComputerGameControllerProvider);
      expect(replay.viewedStep.position.turn, Side.black);
      expect(toolbarButton(tester, find.byIcon(CupertinoIcons.chevron_forward)).blink, isTrue);
      expect(activeClock(tester), Side.white);
      expect(findPlayerClock(tester).timeLeft, lessThanOrEqualTo(playerTime));
      expect(findEngineClock(tester).timeLeft, engineTime);

      controller.suspendClock();
      await tester.pump();
      expect(activeClock(tester), isNull);
      controller.resumeClock();
      await tester.pump();
      expect(activeClock(tester), Side.white);
      expect(findEngineClock(tester).timeLeft, engineTime);
    });

    testWidgets('Menu Analysis cannot open a new standard game after the previous game flags', (
      tester,
    ) async {
      const time = Duration(seconds: 1);
      await initTimedOfflineComputerGame(tester, TimeIncrement(time.inSeconds, 0));

      await playMove(tester, 'e2', 'e4');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      final container = offlineGameContainer(tester);
      final originalGame = container.read(offlineComputerGameControllerProvider).game;
      expect(originalGame.casual, isTrue);
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(find.text('Analysis board'), findsOneWidget);

      // The clock measures system time internally, so we need to actually sleep in order
      // for the clock to reach 0, instead of using tester.pump()
      sleep(time + const Duration(milliseconds: 100));

      await tester.pumpAndSettle(const Duration(milliseconds: 600));

      expect(find.text('White ran out of time'), findsOneWidget);
      expect(activeClock(tester), null);
      final result = find.byType(OfflineComputerGameResultDialog);
      await tester.tap(find.descendant(of: result, matching: find.text('New game')));
      await tester.pumpAndSettle();
      final casual = find.descendant(
        of: find.ancestor(of: find.text('Casual'), matching: find.byType(SwitchSettingTile)),
        matching: find.byType(Switch),
      );
      await tester.ensureVisible(casual);
      await tester.tap(casual);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();
      final replacement = container.read(offlineComputerGameControllerProvider).game;
      expect(replacement.id, isNot(originalGame.id));
      expect(replacement.casual, isFalse);
      expect(replacement.playable, isTrue);

      await tester.tap(find.text('Analysis board'));
      await tester.pumpAndSettle();
      expect(find.byType(AnalysisScreen), findsNothing);
    });

    testWidgets('practice mode is played without a clock', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);
      when(() => gameStorage.save(any())).thenAnswer((_) async {});

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OfflineComputerGameScreen(),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      await selectTimeControl(tester, 'Clock');
      expect(timeControlTile(tester).settingsValue, 'Clock');

      final practiceSwitch = find.descendant(
        of: find.ancestor(of: find.text('Practice mode'), matching: find.byType(SwitchSettingTile)),
        matching: find.byType(Switch),
      );
      await tester.ensureVisible(find.text('Practice mode'));
      await tester.tap(practiceSwitch);
      await tester.pumpAndSettle();

      // Turning practice mode on takes the clock away, and there is no way to ask for one back.
      expect(timeControlTile(tester).settingsValue, 'Unlimited');
      expect(timeControlTile(tester).enabled, false);

      await tester.ensureVisible(find.text('Play'));
      await tester.tap(find.text('Play'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(Clock), findsNothing);
    });
  });

  group('Custom starting position', () {
    setUp(() {
      fakeEngine = LegalMoveEngine();
    });

    testWidgets('New game dialog shows mini board when initialFen is provided', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      // A position after 1.e4 e5
      const customFen = 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2';

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OfflineComputerGameScreen(initialFen: customFen),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify new game bottom sheet is shown

      // Verify that a StaticChessboard is shown (the mini board preview)
      expect(find.byType(StaticChessboard), findsOneWidget);
    });

    testWidgets('New game dialog does not show mini board without initialFen', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OfflineComputerGameScreen(),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify new game bottom sheet is shown (has Play button)
      expect(find.text('Play'), findsOneWidget);

      // No StaticChessboard should be shown
      expect(find.byType(StaticChessboard), findsNothing);
    });

    testWidgets('Can start game from custom position as white', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      // A position after 1.e4 e5 - it's white's turn
      const customFen = 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2';

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OfflineComputerGameScreen(initialFen: customFen),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Select white and start game
      await selectSide(tester, Side.white);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      // Verify game started with custom position
      expect(find.byType(Chessboard), findsOneWidget);

      // The position should show e4 and e5 pawns
      expect(boardHasPiece(tester, Square.e4, Piece.whitePawn), isTrue);
      expect(boardHasPiece(tester, Square.e5, Piece.blackPawn), isTrue);

      // e2 and e7 should be empty
      expect(boardHasPiece(tester, Square.e2, Piece.whitePawn), isFalse);
      expect(boardHasPiece(tester, Square.e7, Piece.blackPawn), isFalse);
    });

    testWidgets('Engine plays first when custom position turn differs from player side', (
      tester,
    ) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      late WidgetRef ref;
      // A position where it's white's turn, but player chooses black
      const customFen = 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2';

      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OfflineComputerGameScreen(initialFen: customFen);
          },
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Select black (but position has white to move)
      await selectSide(tester, Side.black);
      await tester.tap(find.text('Play'));

      // Pump once to start the game
      await tester.pump();

      // The engine should be thinking (since it's white's turn and player is black)
      var gameState = ref.read(offlineComputerGameControllerProvider);
      expect(gameState.game.playerSide, Side.black);

      // Wait for engine to make its move
      await tester.pumpAndSettle();

      // After engine move, there should be at least one move in the list
      gameState = ref.read(offlineComputerGameControllerProvider);
      expect(gameState.game.steps.length, greaterThan(1));
    });

    testWidgets('Player plays first when custom position turn matches player side', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      late WidgetRef ref;
      // A position where it's black's turn, and player chooses black
      const customFen = 'rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq - 1 2';

      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OfflineComputerGameScreen(initialFen: customFen);
          },
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Select black (position has black to move)
      await selectSide(tester, Side.black);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      // Player should be able to move (no engine move yet)
      final gameState = ref.read(offlineComputerGameControllerProvider);
      expect(gameState.game.playerSide, Side.black);
      expect(gameState.turn, Side.black);
      expect(gameState.isEngineThinking, isFalse);
      // Only the initial position step
      expect(gameState.game.steps.length, 1);
    });

    testWidgets('Game uses Variant.fromPosition when started with custom FEN', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      late WidgetRef ref;
      const customFen = 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2';

      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OfflineComputerGameScreen(initialFen: customFen);
          },
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      await selectSide(tester, Side.white);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      final gameState = ref.read(offlineComputerGameControllerProvider);
      expect(gameState.game.meta.variant, Variant.fromPosition);
      expect(gameState.game.initialFen, customFen);
    });

    testWidgets('Game uses Variant.standard when started without custom FEN', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      late WidgetRef ref;

      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OfflineComputerGameScreen();
          },
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      await selectSide(tester, Side.white);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      final gameState = ref.read(offlineComputerGameControllerProvider);
      expect(gameState.game.meta.variant, Variant.standard);
      expect(gameState.game.initialFen, null);
    });

    testWidgets('A given initial variant is selected by default', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      late WidgetRef ref;

      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OfflineComputerGameScreen(initialVariant: Variant.atomic);
          },
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      await selectSide(tester, Side.white);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      final gameState = ref.read(offlineComputerGameControllerProvider);
      expect(gameState.game.meta.variant, Variant.atomic);
      expect(gameState.game.initialFen, null);
    });

    testWidgets('Side defaults to "Next to play" when initialFen is provided', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      const customFen = 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2';

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OfflineComputerGameScreen(initialFen: customFen),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify the side selection defaults to "Next to play"
      expect(find.text('Next to play'), findsOneWidget);
    });

    testWidgets('"Next to play" resolves to white when FEN has white to move', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      late WidgetRef ref;
      // White to move
      const customFen = 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2';

      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OfflineComputerGameScreen(initialFen: customFen);
          },
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Default is "Next to play", just tap Play (below the position preview and the opponent)
      await tester.ensureVisible(find.text('Play'));
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      final gameState = ref.read(offlineComputerGameControllerProvider);
      expect(gameState.game.playerSide, Side.white);
      expect(gameState.turn, Side.white);
    });

    testWidgets('"Next to play" resolves to black when FEN has black to move', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      late WidgetRef ref;
      // Black to move
      const customFen = 'rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq - 1 2';

      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OfflineComputerGameScreen(initialFen: customFen);
          },
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Default is "Next to play", just tap Play (below the position preview and the opponent)
      await tester.ensureVisible(find.text('Play'));
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      final gameState = ref.read(offlineComputerGameControllerProvider);
      expect(gameState.game.playerSide, Side.black);
    });

    testWidgets('"Next to play" is not shown in side picker without initialFen', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OfflineComputerGameScreen(),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Default should be "Random side", not "Next to play"
      expect(find.text('Random side'), findsOneWidget);
      expect(find.text('Next to play'), findsNothing);

      // Open side picker
      await tester.tap(find.byType(SettingsListTile).first);
      await tester.pumpAndSettle();

      // "Next to play" should not be in the picker
      expect(find.text('Next to play'), findsNothing);
    });
  });

  group('Practice comment card', () {
    setUp(() {
      fakeEngine = LegalMoveEngine();
    });

    Future<void> pumpWithComment(WidgetTester tester, PracticeComment comment) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OfflineComputerGameScreen(),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
          offlineComputerGameControllerProvider: offlineComputerGameControllerProvider.overrideWith(
            () => _FakePracticeController(_stateWithPracticeComment(comment)),
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
    }

    PracticeComment makeComment(MoveVerdict verdict, {bool isBookMove = false}) =>
        PracticeComment(verdict: verdict, isBookMove: isBookMove);

    // --- icons ---

    testWidgets('goodMove shows check_circle icon', (tester) async {
      await pumpWithComment(tester, makeComment(.goodMove));
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('notBest shows info icon', (tester) async {
      await pumpWithComment(tester, makeComment(.notBest));
      expect(find.byIcon(Icons.info), findsOneWidget);
    });

    testWidgets('inaccuracy shows help icon', (tester) async {
      await pumpWithComment(tester, makeComment(.inaccuracy));
      expect(find.byIcon(Icons.help), findsOneWidget);
    });

    testWidgets('mistake shows error icon', (tester) async {
      await pumpWithComment(tester, makeComment(.mistake));
      expect(find.byIcon(Icons.error), findsOneWidget);
    });

    testWidgets('blunder shows cancel icon', (tester) async {
      await pumpWithComment(tester, makeComment(.blunder));
      expect(find.byIcon(Icons.cancel), findsOneWidget);
    });

    testWidgets('book move shows menu_book icon regardless of verdict', (tester) async {
      await pumpWithComment(tester, makeComment(.goodMove, isBookMove: true));
      expect(find.byIcon(Icons.menu_book), findsOneWidget);
    });

    // --- verdict labels ---

    testWidgets('goodMove shows "Good move" label', (tester) async {
      await pumpWithComment(tester, makeComment(.goodMove));
      expect(find.text('Good move'), findsOneWidget);
    });

    testWidgets('notBest shows "Good move, but there\'s better" label', (tester) async {
      await pumpWithComment(tester, makeComment(.notBest));
      expect(find.text("Good move, but there's better"), findsOneWidget);
    });

    testWidgets('inaccuracy shows "Inaccuracy" label', (tester) async {
      await pumpWithComment(tester, makeComment(.inaccuracy));
      expect(find.text('Inaccuracy'), findsOneWidget);
    });

    testWidgets('mistake shows "Mistake" label', (tester) async {
      await pumpWithComment(tester, makeComment(.mistake));
      expect(find.text('Mistake'), findsOneWidget);
    });

    testWidgets('blunder shows "Blunder" label', (tester) async {
      await pumpWithComment(tester, makeComment(.blunder));
      expect(find.text('Blunder'), findsOneWidget);
    });

    testWidgets('book move shows "Good move" label', (tester) async {
      await pumpWithComment(tester, makeComment(.goodMove, isBookMove: true));
      expect(find.text('Good move'), findsOneWidget);
    });

    // --- icon colors ---

    testWidgets('goodMove icon is lightGreen', (tester) async {
      await pumpWithComment(tester, makeComment(.goodMove));
      final icon = tester.widget<Icon>(find.byIcon(Icons.check_circle));
      expect(icon.color, Colors.lightGreen);
    });

    // --- card background colors ---

    testWidgets('goodMove card background is lightGreen with low alpha', (tester) async {
      await pumpWithComment(tester, makeComment(.goodMove));
      final card = _findCommentCardContainer(tester, Icons.check_circle);
      expect((card.decoration! as BoxDecoration).color, Colors.lightGreen.withValues(alpha: 0.1));
    });

    testWidgets('inaccuracy card background is inaccuracyColor with low alpha', (tester) async {
      await pumpWithComment(tester, makeComment(.inaccuracy));
      final card = _findCommentCardContainer(tester, Icons.help);
      expect(
        (card.decoration! as BoxDecoration).color,
        LichessColors.inaccuracy.withValues(alpha: 0.1),
      );
    });

    testWidgets('mistake card background is mistakeColor with low alpha', (tester) async {
      await pumpWithComment(tester, makeComment(.mistake));
      final card = _findCommentCardContainer(tester, Icons.error);
      expect(
        (card.decoration! as BoxDecoration).color,
        LichessColors.mistake.withValues(alpha: 0.1),
      );
    });

    testWidgets('blunder card background is blunderColor with low alpha', (tester) async {
      await pumpWithComment(tester, makeComment(.blunder));
      final card = _findCommentCardContainer(tester, Icons.cancel);
      expect(
        (card.decoration! as BoxDecoration).color,
        LichessColors.blunder.withValues(alpha: 0.1),
      );
    });

    // --- suggested moves ---

    testWidgets('bestMove is shown for non-best moves', (tester) async {
      await pumpWithComment(
        tester,
        PracticeComment(
          verdict: MoveVerdict.mistake,
          moveSuggestion: SanMove('e5', Move.parse('e7e5')!),
        ),
      );
      expect(find.textContaining('Best was'), findsOneWidget);
      expect(find.textContaining('e5'), findsOneWidget);
    });

    testWidgets('alternativeGoodMove is shown for good moves with an alternative', (tester) async {
      await pumpWithComment(
        tester,
        PracticeComment(
          verdict: MoveVerdict.goodMove,
          moveSuggestion: SanMove('d4', Move.parse('d2d4')!),
        ),
      );
      expect(find.textContaining('Another was'), findsOneWidget);
      expect(find.textContaining('d4'), findsOneWidget);
    });

    testWidgets('no suggested move shown for goodMove without alternative', (tester) async {
      await pumpWithComment(tester, makeComment(.goodMove));
      expect(find.textContaining('Best was'), findsNothing);
      expect(find.textContaining('Another was'), findsNothing);
    });

    testWidgets('hideBestMove preference hides the suggested move', (tester) async {
      await _pumpWithState(
        tester,
        _stateWithPracticeComment(
          PracticeComment(
            verdict: MoveVerdict.mistake,
            moveSuggestion: SanMove('e5', Move.parse('e7e5')!),
          ),
        ),
        prefs: OfflineComputerGamePrefs.defaults.copyWith(hideBestMove: true),
      );
      expect(find.textContaining('Best was'), findsNothing);
    });

    // --- evalAfter ---

    testWidgets('evalAfter is displayed in the card', (tester) async {
      await pumpWithComment(
        tester,
        const PracticeComment(verdict: MoveVerdict.mistake, evalAfter: '+0.3'),
      );
      expect(find.text('+0.3'), findsOneWidget);
    });

    testWidgets('hideEvaluation preference hides evalAfter', (tester) async {
      await _pumpWithState(
        tester,
        _stateWithPracticeComment(
          const PracticeComment(verdict: MoveVerdict.mistake, evalAfter: '+0.3'),
        ),
        prefs: OfflineComputerGamePrefs.defaults.copyWith(hideEvaluation: true),
      );
      expect(find.text('+0.3'), findsNothing);
    });

    // --- game state display ---

    testWidgets('finished game shows "Game Over" instead of a verdict icon', (tester) async {
      await _pumpWithState(tester, _stateGameFinished());
      expect(find.text('Game Over'), findsOneWidget);
      // No verdict icons when game is over
      expect(find.byIcon(Icons.check_circle), findsNothing);
      expect(find.byIcon(Icons.info), findsNothing);
      expect(find.byIcon(Icons.help), findsNothing);
      expect(find.byIcon(Icons.error), findsNothing);
      expect(find.byIcon(Icons.cancel), findsNothing);
    });

    testWidgets("player's turn shows no verdict icon", (tester) async {
      await _pumpWithState(tester, _statePlayerTurn());
      expect(find.byIcon(Icons.check_circle), findsNothing);
      expect(find.byIcon(Icons.info), findsNothing);
      expect(find.byIcon(Icons.help), findsNothing);
      expect(find.byIcon(Icons.error), findsNothing);
      expect(find.byIcon(Icons.cancel), findsNothing);
    });

    testWidgets("player's turn with cached eval shows the eval string", (tester) async {
      await _pumpWithState(
        tester,
        _statePlayerTurn(
          analysis: ComputerAnalysis(
            eval: CloudEval(
              position: Chess.initial,
              depth: 20,
              nodes: 1000000,
              pvs: [
                PvData(moves: ['e2e4'].lock, cp: 50),
              ].lock,
            ),
          ),
        ),
      );
      // +50cp = +0.5 pawns
      expect(find.text('+0.5'), findsOneWidget);
    });

    testWidgets('isEvaluatingMove with no comment renders the card at half opacity', (
      tester,
    ) async {
      await _pumpWithState(tester, _stateEvaluatingMove());
      final animatedOpacity = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
      expect(animatedOpacity.opacity, 0.5);
    });
  });

  group('Practice mode', () {
    testWidgets('switch is shown in new game dialog', (tester) async {
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      final app = await makeTestProviderScopeApp(
        tester,
        home: const OfflineComputerGameScreen(),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify practice mode switch is shown
      expect(find.text('Practice mode'), findsOneWidget);
      expect(find.text('Get feedback on your moves'), findsOneWidget);
    });

    testWidgets('title is shown when practice mode is enabled', (tester) async {
      fakeEngine = PracticeModeEngine();
      await initPracticeModeGame(tester);

      // Verify the title shows "Practice with computer"
      expect(find.text('Practice with computer'), findsOneWidget);
    });

    testWidgets('game is started with practiceMode flag set', (tester) async {
      fakeEngine = PracticeModeEngine();

      late WidgetRef ref;
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OfflineComputerGameScreen();
          },
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Enable practice mode
      final practiceSwitch = find.descendant(
        of: find.ancestor(of: find.text('Practice mode'), matching: find.byType(SwitchSettingTile)),
        matching: find.byType(Switch),
      );
      await tester.ensureVisible(practiceSwitch);
      await tester.tap(practiceSwitch);
      await tester.pump();

      // Start game
      await selectSide(tester, Side.white);
      await tester.tap(find.text('Play'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Verify the game state has practice mode enabled
      final gameState = ref.read(offlineComputerGameControllerProvider);
      expect(gameState.game.practiceMode, isTrue);
    });
    testWidgets('a move outside the analysed lines is judged on its own analysis', (tester) async {
      // The slow path. The analysis running while the player thinks holds two lines, and e4 is not
      // one of the two the fake engine offers — so the position the move led to has no eval yet and
      // has to be analysed on its own before there is anything to judge the move by.
      fakeEngine = PracticeModeEngine(initialEvalCp: 50, evalShiftCp: -60);

      late WidgetRef ref;
      final gameStorage = MockOfflineComputerGameStorage();
      when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);
      when(() => gameStorage.save(any())).thenAnswer((_) async {});

      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, r, _) {
            ref = r;
            return const OfflineComputerGameScreen();
          },
        ),
        overrides: {
          offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
            (_) => gameStorage,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final practiceSwitch = find.descendant(
        of: find.ancestor(of: find.text('Practice mode'), matching: find.byType(SwitchSettingTile)),
        matching: find.byType(Switch),
      );
      await tester.ensureVisible(practiceSwitch);
      await tester.tap(practiceSwitch);
      await tester.pump();

      await selectSide(tester, Side.white);
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();

      await playMove(tester, 'e2', 'e4');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final state = ref.read(offlineComputerGameControllerProvider);
      expect(state.isEvaluatingMove, isFalse, reason: 'the verdict is in, one way or another');

      final comment = state.game.steps
          .map((step) => step.computerAnalysis?.practiceComment)
          .nonNulls
          .singleOrNull;
      expect(comment, isNotNull, reason: 'the move was judged');

      // The engine only drops its eval by [evalShiftCp] on a search *after* the move, so a verdict
      // that sees the drop is proof the position the move led to was analysed on its own rather
      // than read off the lines the pre-move analysis already held.
      expect(comment!.verdict, isNot(MoveVerdict.goodMove));
    });
  });
}

/// A fake controller that returns a preset state, used to inject specific practice comments.
class _FakePracticeController(final OfflineComputerGameState _initialState)
    extends OfflineComputerGameController {
  @override
  OfflineComputerGameState build() => _initialState;
}

/// A fake preferences notifier that returns a preset [OfflineComputerGamePrefs].
class _FakeGamePreferences(final OfflineComputerGamePrefs _prefs)
    extends OfflineComputerGamePreferences {
  @override
  OfflineComputerGamePrefs build() => _prefs;
}

/// Pumps [OfflineComputerGameScreen] with a specific [state] and optional [prefs] override.
Future<void> _pumpWithState(
  WidgetTester tester,
  OfflineComputerGameState state, {
  OfflineComputerGamePrefs? prefs,
}) async {
  final gameStorage = MockOfflineComputerGameStorage();
  when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

  final app = await makeTestProviderScopeApp(
    tester,
    home: const OfflineComputerGameScreen(),
    overrides: {
      offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
        (_) => gameStorage,
      ),
      offlineComputerGameControllerProvider: offlineComputerGameControllerProvider.overrideWith(
        () => _FakePracticeController(state),
      ),
      if (prefs != null)
        offlineComputerGamePreferencesProvider: offlineComputerGamePreferencesProvider.overrideWith(
          () => _FakeGamePreferences(prefs),
        ),
    },
  );
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
}

/// Finds the decorated [Container] that forms the comment card body,
/// anchored by [icon] to disambiguate from other containers in the tree.
Container _findCommentCardContainer(WidgetTester tester, IconData icon) {
  final ancestors = tester
      .widgetList<Container>(find.ancestor(of: find.byIcon(icon), matching: find.byType(Container)))
      .toList();
  return ancestors.firstWhere(
    (c) => c.decoration is BoxDecoration && (c.decoration! as BoxDecoration).borderRadius != null,
  );
}

/// Builds a game state with the given [comment] on the last step.
///
/// Player side is black so the engine (white) has just moved, meaning the
/// practice comment card is visible (it's not the player's turn).
OfflineComputerGameState _stateWithPracticeComment(PracticeComment comment) {
  final afterE4 = Position.setupPosition(
    Rule.chess,
    Setup.parseFen('rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1'),
  );
  final game = OfflineComputerGame(
    id: const StringId('test-game-with-comment'),
    steps: [
      const GameStep(position: Chess.initial),
      GameStep(
        position: afterE4,
        sanMove: SanMove('e4', Move.parse('e2e4')!),
        computerAnalysis: ComputerAnalysis(practiceComment: comment),
      ),
    ].lock,
    meta: GameMeta(
      createdAt: DateTime.now(),
      rated: false,
      variant: Variant.standard,
      speed: Speed.classical,
      perf: Perf.classical,
    ),
    initialFen: kInitialFEN,
    status: GameStatus.started,
    playerSide: Side.black,
    opponentSpec: const StockfishOpponentSpec(StockfishLevel.level1),
    humanPlayer: const Player(onGame: true),
    enginePlayer: enginePlayerFor(const StockfishOpponentSpec(StockfishLevel.level1)),
    practiceMode: true,
    casual: true,
  );
  return OfflineComputerGameState(game: game);
}

/// Builds a finished game state (checkmate) with practice mode on.
///
/// Used to test that the comment card shows "Game Over" when the game is finished.
OfflineComputerGameState _stateGameFinished() {
  final afterE4 = Position.setupPosition(
    Rule.chess,
    Setup.parseFen('rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1'),
  );
  final game = OfflineComputerGame(
    id: const StringId('test-game-finished'),
    steps: [
      const GameStep(position: Chess.initial),
      GameStep(position: afterE4, sanMove: SanMove('e4', Move.parse('e2e4')!)),
    ].lock,
    meta: GameMeta(
      createdAt: DateTime.now(),
      rated: false,
      variant: Variant.standard,
      speed: Speed.classical,
      perf: Perf.classical,
    ),
    initialFen: kInitialFEN,
    status: GameStatus.mate,
    winner: Side.white,
    playerSide: Side.black,
    opponentSpec: const StockfishOpponentSpec(StockfishLevel.level1),
    humanPlayer: const Player(onGame: true),
    enginePlayer: enginePlayerFor(const StockfishOpponentSpec(StockfishLevel.level1)),
    practiceMode: true,
    casual: true,
  );
  return OfflineComputerGameState(game: game);
}

/// Builds a game state where it is the player's (white's) turn.
///
/// Practice mode is on. Optionally populates the current step with [analysis]
/// (e.g., a cached evaluation) to test the eval display in the comment card.
OfflineComputerGameState _statePlayerTurn({ComputerAnalysis? analysis}) {
  final game = OfflineComputerGame(
    id: const StringId('test-player-turn'),
    steps: [GameStep(position: Chess.initial, computerAnalysis: analysis)].lock,
    meta: GameMeta(
      createdAt: DateTime.now(),
      rated: false,
      variant: Variant.standard,
      speed: Speed.classical,
      perf: Perf.classical,
    ),
    initialFen: kInitialFEN,
    status: GameStatus.started,
    playerSide: Side.white,
    opponentSpec: const StockfishOpponentSpec(StockfishLevel.level1),
    humanPlayer: const Player(onGame: true),
    enginePlayer: enginePlayerFor(const StockfishOpponentSpec(StockfishLevel.level1)),
    practiceMode: true,
    casual: true,
  );
  return OfflineComputerGameState(game: game);
}

/// Builds a state where the player has just moved and evaluation is in progress.
///
/// [isEvaluatingMove] is true and no practice comment is set yet, causing
/// the comment card to render at half opacity.
OfflineComputerGameState _stateEvaluatingMove() {
  final afterE4 = Position.setupPosition(
    Rule.chess,
    Setup.parseFen('rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1'),
  );
  final afterE4E5 = Position.setupPosition(
    Rule.chess,
    Setup.parseFen('rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2'),
  );
  final game = OfflineComputerGame(
    id: const StringId('test-evaluating-move'),
    steps: [
      const GameStep(position: Chess.initial),
      GameStep(position: afterE4, sanMove: SanMove('e4', Move.parse('e2e4')!)),
      // Player (black) moved e5 but no comment yet — evaluation is in flight.
      GameStep(position: afterE4E5, sanMove: SanMove('e5', Move.parse('e7e5')!)),
    ].lock,
    meta: GameMeta(
      createdAt: DateTime.now(),
      rated: false,
      variant: Variant.standard,
      speed: Speed.classical,
      perf: Perf.classical,
    ),
    initialFen: kInitialFEN,
    status: GameStatus.started,
    playerSide: Side.black,
    opponentSpec: const StockfishOpponentSpec(StockfishLevel.level1),
    humanPlayer: const Player(onGame: true),
    enginePlayer: enginePlayerFor(const StockfishOpponentSpec(StockfishLevel.level1)),
    practiceMode: true,
    casual: true,
  );
  return OfflineComputerGameState(game: game, isEvaluatingMove: true);
}

SavedOfflineComputerGame _savedGameAfterE4E5() {
  const e4 = NormalMove(from: Square.e2, to: Square.e4);
  const e5 = NormalMove(from: Square.e7, to: Square.e5);
  final afterE4 = Chess.initial.play(e4);
  const opponent = StockfishOpponentSpec(StockfishLevel.level1);
  return SavedOfflineComputerGame(
    game: OfflineComputerGame(
      id: const StringId('test-game-id'),
      steps: [
        const GameStep(position: Chess.initial),
        GameStep(position: afterE4, sanMove: const SanMove('e4', e4)),
        GameStep(position: afterE4.play(e5), sanMove: const SanMove('e5', e5)),
      ].lock,
      meta: GameMeta(
        createdAt: DateTime.now(),
        rated: false,
        variant: Variant.standard,
        speed: Speed.classical,
        perf: Perf.classical,
      ),
      initialFen: kInitialFEN,
      status: GameStatus.started,
      playerSide: Side.white,
      opponentSpec: opponent,
      humanPlayer: const Player(onGame: true),
      enginePlayer: enginePlayerFor(opponent),
    ),
  );
}

Future<void> resizeOfflineGame(WidgetTester tester, Size size, {bool settle = true}) async {
  await tester.binding.setSurfaceSize(size);
  tester.view.physicalSize = size * tester.view.devicePixelRatio;
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

Future<void> pumpReplayTransition(WidgetTester tester) async {
  // On Android, the Next button can keep animating throughout replay.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

(double, double, double) toolbarCutoffs(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(BottomBar))).platform == TargetPlatform.iOS
    ? (200.0, 256.0, 312.0)
    : (160.0, 208.0, 256.0);

BottomBarButton toolbarButton(WidgetTester tester, Finder icon) =>
    tester.widget<BottomBarButton>(find.ancestor(of: icon, matching: find.byType(BottomBarButton)));

ProviderContainer offlineGameContainer(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(OfflineComputerGameScreen)));

class _ReplayTestEngine({required final bool Function(FakeEngineSession) holdSearch})
    extends LegalMoveEngine {
  @override
  void onGo(FakeEngineSession session, List<String> parts) {
    if (!holdSearch(session)) super.onGo(session, parts);
  }
}

/// Helper to initialize a practice mode game.
Future<Rect> initPracticeModeGame(WidgetTester tester, {Side side = Side.white}) async {
  final gameStorage = MockOfflineComputerGameStorage();
  when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);

  final app = await makeTestProviderScopeApp(
    tester,
    home: const OfflineComputerGameScreen(),
    overrides: {
      offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
        (_) => gameStorage,
      ),
    },
  );
  await tester.pumpWidget(app);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));

  // Enable practice mode
  final practiceSwitch = find.descendant(
    of: find.ancestor(of: find.text('Practice mode'), matching: find.byType(SwitchSettingTile)),
    matching: find.byType(Switch),
  );
  await tester.ensureVisible(practiceSwitch);
  await tester.tap(practiceSwitch);
  await tester.pump();

  // Select the side
  await selectSide(tester, side);

  // Tap Play to start game
  await tester.tap(find.text('Play'));
  // Use explicit pumps instead of pumpAndSettle to avoid timeout
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));

  return tester.getRect(find.byType(Chessboard));
}

/// The "Time control" tile of the new game bottom sheet.
SettingsListTile timeControlTile(WidgetTester tester) => tester.widget<SettingsListTile>(
  find.ancestor(of: find.text('Time control'), matching: find.byType(SettingsListTile)),
);

/// Picks [choice] ('Clock' or 'Unlimited') in the new game bottom sheet's time control picker.
Future<void> selectTimeControl(WidgetTester tester, String choice) async {
  await tester.ensureVisible(find.text('Time control'));
  await tester.tap(find.text('Time control'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(choice).last);
  await tester.pumpAndSettle();
}

/// Initializes an offline computer game played with [timeIncrement], with the player as white.
Future<Rect> initTimedOfflineComputerGame(WidgetTester tester, TimeIncrement timeIncrement) async {
  final gameStorage = MockOfflineComputerGameStorage();
  when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);
  when(() => gameStorage.save(any())).thenAnswer((_) async {});

  final app = await makeTestProviderScopeApp(
    tester,
    home: const OfflineComputerGameScreen(),
    overrides: {
      offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
        (_) => gameStorage,
      ),
    },
  );
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();

  await selectTimeControl(tester, 'Clock');
  await selectSide(tester, Side.white);

  await tester.ensureVisible(find.text('Play'));
  await tester.tap(find.text('Play'));
  await tester.pumpAndSettle();

  // The sliders only offer preset times, so the exact one under test is set on the clock itself.
  final container = ProviderScope.containerOf(tester.element(find.byType(Chessboard)));
  container.read(offlineComputerClockProvider.notifier).setupClock(timeIncrement);
  await tester.pumpAndSettle();

  return tester.getRect(find.byType(Chessboard));
}

/// Which side's clock is currently running, if any.
Side? activeClock(WidgetTester tester) {
  final playerClock = findPlayerClock(tester);
  final engineClock = findEngineClock(tester);

  if (playerClock.active) {
    expect(engineClock.active, false);
    return Side.white;
  }

  if (engineClock.active) {
    expect(playerClock.active, false);
    return Side.black;
  }

  return null;
}

Clock findPlayerClock(WidgetTester tester) =>
    tester.widget<Clock>(find.byKey(const ValueKey('playerClock')));

Clock findEngineClock(WidgetTester tester) =>
    tester.widget<Clock>(find.byKey(const ValueKey('engineClock')));

/// Helper to select a side in the new game bottom sheet using the picker.
Future<void> selectSide(WidgetTester tester, Side side) async {
  // Open the side picker by tapping on the side settings tile
  await tester.ensureVisible(find.text('Side'));
  await tester.tap(find.text('Side'));
  await tester.pumpAndSettle();

  // Select the desired side from the picker
  switch (side) {
    case Side.white:
      await tester.tap(find.text('White'));
    case Side.black:
      await tester.tap(find.text('Black'));
  }
  await tester.pumpAndSettle();
}

/// Initialize an offline computer game and return the board rect.
Future<Rect> initOfflineComputerGame(
  WidgetTester tester, {
  Variant? variant,
  String? fen,
  Side side = Side.white,
  BoardPrefs? boardPrefs,
}) async {
  final gameStorage = MockOfflineComputerGameStorage();
  when(() => gameStorage.fetchGame()).thenAnswer((_) async => null);
  // Sending the app to the background saves the game as well as stopping the analysis.
  when(() => gameStorage.save(any())).thenAnswer((_) async {});

  final app = await makeTestProviderScopeApp(
    tester,
    home: OfflineComputerGameScreen(initialVariant: variant, initialFen: fen),
    defaultPreferences: {
      if (boardPrefs != null) PrefCategory.board.storageKey: jsonEncode(boardPrefs.toJson()),
    },
    overrides: {
      offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
        (_) => gameStorage,
      ),
    },
  );
  await tester.pumpWidget(app);

  // Wait for new game dialog to show up
  await tester.pumpAndSettle();

  // Select the side using the picker
  await selectSide(tester, side);

  // Tap Play to start game
  await tester.tap(find.text('Play'));
  await tester.pumpAndSettle();

  return tester.getRect(find.byType(Chessboard));
}

/// A saved standard game from the initial position, after [sans], played as [playerSide].
SavedOfflineComputerGame _savedGameFromSans(List<String> sans, Side playerSide) {
  final steps = <GameStep>[const GameStep(position: Chess.initial)];
  for (final san in sans) {
    final move = steps.last.position.parseSan(san)!;
    steps.add(GameStep(position: steps.last.position.play(move), sanMove: SanMove(san, move)));
  }
  return SavedOfflineComputerGame(
    game: OfflineComputerGame(
      id: const StringId('test-game-id'),
      steps: steps.lock,
      meta: GameMeta(
        createdAt: DateTime.now(),
        rated: false,
        variant: Variant.standard,
        speed: Speed.classical,
        perf: Perf.classical,
      ),
      initialFen: kInitialFEN,
      status: GameStatus.started,
      playerSide: playerSide,
      opponentSpec: const StockfishOpponentSpec(StockfishLevel.level1),
      humanPlayer: const Player(onGame: true),
      enginePlayer: enginePlayerFor(const StockfishOpponentSpec(StockfishLevel.level1)),
      // As in a game played in the app: the screen only offers the draw when this goes from
      // false to true.
      isThreefoldRepetition: false,
    ),
  );
}

/// Opens the offline computer game screen on [savedGame].
Future<void> _loadSavedGame(WidgetTester tester, SavedOfflineComputerGame savedGame) async {
  final gameStorage = MockOfflineComputerGameStorage();
  when(() => gameStorage.fetchGame()).thenAnswer((_) async => savedGame);
  when(() => gameStorage.save(any())).thenAnswer((_) async {});

  final app = await makeTestProviderScopeApp(
    tester,
    home: const OfflineComputerGameScreen(),
    overrides: {
      offlineComputerGameStorageProvider: offlineComputerGameStorageProvider.overrideWith(
        (_) => gameStorage,
      ),
    },
  );
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
}
