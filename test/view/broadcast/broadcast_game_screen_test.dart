import 'dart:async';
import 'dart:convert';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast_analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_mixin.dart';
import 'package:lichess_mobile/src/model/engine/position_evaluator.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_game_screen.dart';
import 'package:lichess_mobile/src/view/engine/engine_button.dart';
import 'package:lichess_mobile/src/view/engine/engine_gauge.dart';
import 'package:lichess_mobile/src/view/engine/engine_lines.dart';
import 'package:lichess_mobile/src/widgets/variations_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../model/broadcast/example_data.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';
import '../engine/test_engine_app.dart';

const _tournamentId = BroadcastTournamentId('RAIoMC7L');
const _roundId = BroadcastRoundId('6VuqTjes');
const _gameId = BroadcastGameId('G2LUflKg');
const _gameIdWithServerAnalysis = BroadcastGameId('Wf2MqRBR');
const _gameIdWithEmptyFideId = BroadcastGameId('EmptyFide1');

final client = MockClient((request) {
  if (request.url.path == '/api/broadcast/-/-/$_roundId') {
    return mockResponse(
      broadcastRoundMockResponses[(_tournamentId, _roundId)]!,
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }
  if (request.url.path == '/api/study/$_roundId/$_gameId.pgn') {
    if (request.url.queryParameters['analysisHeader'] == '1') {
      return mockResponse(
        broadcastGamePgnResponses[_gameId]!,
        200,
        headers: {
          'content-type': 'application/x-chess-pgn',
          'x-lichess-analysis': jsonEncode(analysisSummaryJson),
        },
      );
    }
    return mockResponse(
      broadcastGamePgnResponses[_gameId]!,
      200,
      headers: {'content-type': 'application/x-chess-pgn'},
    );
  }
  if (request.url.path == '/api/study/$_roundId/$_gameIdWithEmptyFideId.pgn') {
    return mockResponse(
      broadcastGamePgnResponses[_gameIdWithEmptyFideId]!,
      200,
      headers: {'content-type': 'application/x-chess-pgn'},
    );
  }
  return mockResponse('', 404);
});

void main() {
  group('Broadcast game screen', () {
    testWidgets('displays screen', variant: kPlatformVariant, (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const BroadcastGameScreen(
          tournamentId: _tournamentId,
          roundId: _roundId,
          gameId: _gameId,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Load the broadcast analysis controller
      await tester.pump();

      expect(find.byType(Chessboard), findsOneWidget);

      // Load the broadcast round game provider
      await tester.pump();

      expect(find.text('Dastan, Muhammed Batuhan'), findsOne);
      expect(find.text('Gokerkan, Cem Kaan'), findsOne);
    });

    testWidgets('the bottom bar floats over the tab view on iOS only', variant: kPlatformVariant, (
      tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const BroadcastGameScreen(
          tournamentId: _tournamentId,
          roundId: _roundId,
          gameId: _gameId,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      final bottomInset = expectBottomBarOverTabView(tester);
      // The moves scroll under the bar.
      final movesScrollView = find.descendant(
        of: find.byType(TabBarView),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is SingleChildScrollView &&
              widget.padding == EdgeInsets.only(bottom: bottomInset),
        ),
      );
      expect(movesScrollView, findsOneWidget);
    });

    testWidgets('board is oriented as white by default', variant: kPlatformVariant, (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const BroadcastGameScreen(
          tournamentId: _tournamentId,
          roundId: _roundId,
          gameId: _gameId,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);
      // Load the broadcast analysis controller
      await tester.pump();

      expect(tester.widget<Chessboard>(find.byType(Chessboard)).orientation, Side.white);
    });

    testWidgets(
      'initialPov orients the board once the controller is loaded',
      variant: kPlatformVariant,
      (tester) async {
        final app = await makeTestProviderScopeApp(
          tester,
          home: const BroadcastGameScreen(
            tournamentId: _tournamentId,
            roundId: _roundId,
            gameId: _gameId,
            initialPov: Side.black,
          ),
          overrides: {
            lichessClientProvider: lichessClientProvider.overrideWith(
              (ref) => LichessClient(client, ref),
            ),
          },
        );

        await tester.pumpWidget(app);
        // Load the broadcast analysis controller
        await tester.pump();
        // Apply the initial point of view, which is deferred to a microtask
        await tester.pump();

        expect(tester.widget<Chessboard>(find.byType(Chessboard)).orientation, Side.black);
      },
    );

    // TODO investigate this failing test

    // testWidgets('Receives a new move of the game', variant: kPlatformVariant, (tester) async {
    //   final app = await makeTestProviderScopeApp(
    //     tester,
    //     home: const BroadcastGameScreen(
    //       tournamentId: _tournamentId,
    //       roundId: _roundId,
    //       gameId: _gameId,
    //     ),
    //     overrides: [lichessClientProvider.overrideWith((ref) => LichessClient(client, ref))],
    //   );

    //   await tester.pumpWidget(app);

    //   // Load the game analysis controller
    //   await tester.pump();

    //   expect(find.byKey(const Key('c1-whitebishop')), findsOneWidget);

    //   sendServerSocketMessages(BroadcastAnalysisController.broadcastSocketUri(_roundId), [
    //     r'''{"v":151,"t":"addNode","d":{"n":{"ply":23,"fen":"rnq2rk1/pp2ppbp/5np1/2P1N3/2N5/4B1P1/PP2PPKP/R2Q1R2 b - - 2 12","id":"%7","uci":"c1e3","san":"Be3","clock":359500},"p":{"chapterId":"G2LUflKg","path":")8aP19YQ(1`Y'*_b.>VF-=F=$3UE3=]O8GOF>EF1)1^]"},"d":"0S 978 TCEJNZ8 WGO 3NV 6xEILQSYZ78 !? UM 5OQZ 2V? XHP","s":false,"relayPath":"!"}}''',
    //   ]);
    //   await tester.pump();

    //   expect(find.byKey(const Key('e3-whitebishop')), findsOneWidget);
    // });
    testWidgets('PGN tags tab shows player info and FIDE ID links', variant: kPlatformVariant, (
      tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const BroadcastGameScreen(
          tournamentId: _tournamentId,
          roundId: _roundId,
          gameId: _gameId,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );
      await tester.pumpWidget(app);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // Load the broadcast analysis controller
      await tester.pump();
      expect(find.byType(Chessboard), findsOneWidget);
      // Load the broadcast round game provider
      await tester.pump();

      await tester.tap(find.byIcon(Icons.sell_outlined));
      await tester.pumpAndSettle();

      expect(find.text('White: '), findsOne);
      expect(find.text('WhiteElo: '), findsOne);
      expect(find.text('WhiteFideId: '), findsOne);
      expect(find.text('6300014', findRichText: true), findsOne);
      expect(find.text('BlackFideId: '), findsOne);
      expect(find.text('6336760', findRichText: true), findsOne);
    });
    testWidgets('Variations bar displays variations and can be tapped', variant: kPlatformVariant, (
      tester,
    ) async {
      const gameIdVariations = BroadcastGameId('VarTest1');
      final customClient = MockClient((request) {
        if (request.url.path == '/api/broadcast/-/-/$_roundId') {
          return mockResponse(
            broadcastRoundMockResponses[(_tournamentId, _roundId)]!,
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (request.url.path == '/api/study/$_roundId/$gameIdVariations.pgn') {
          return mockResponse(
            '1. d4 d5 (1... Nf6)',
            200,
            headers: {'content-type': 'application/x-chess-pgn'},
          );
        }
        return mockResponse('', 404);
      });

      final app = await makeTestProviderScopeApp(
        tester,
        home: const BroadcastGameScreen(
          tournamentId: _tournamentId,
          roundId: _roundId,
          gameId: gameIdVariations,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(customClient, ref),
          ),
        },
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle(); // Loads the broadcast PGN

      // Jump to 1. d4
      await tester.tap(find.text('d4'));
      await tester.pump();

      // The variations bar should now display both d5 and Nf6
      expect(find.byType(VariationsBar), findsOneWidget);

      expect(
        find.descendant(of: find.byType(VariationsBar), matching: find.text('d5')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(VariationsBar), matching: find.text('Nf6')),
        findsOneWidget,
      );

      // Tap the 'Nf6' variation inside the VariationsBar widget
      await tester.tap(find.descendant(of: find.byType(VariationsBar), matching: find.text('Nf6')));

      await tester.pump();

      // Verify the board advanced properly (a black knight is placed on f6)
      expect(boardHasPiece(tester, Square.f6, Piece.blackKnight), isTrue);
    });

    testWidgets('PGN tags tab shows dash for empty FIDE ID', variant: kPlatformVariant, (
      tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const BroadcastGameScreen(
          tournamentId: _tournamentId,
          roundId: _roundId,
          gameId: _gameIdWithEmptyFideId,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );
      await tester.pumpWidget(app);
      // Load the broadcast analysis controller
      await tester.pump();
      expect(find.byType(Chessboard), findsOneWidget);
      // Load the broadcast round game provider
      await tester.pump();

      await tester.tap(find.byIcon(Icons.sell_outlined));
      await tester.pumpAndSettle();

      expect(find.text('WhiteFideId: '), findsOne);
      expect(find.text('BlackFideId: '), findsOne);
      expect(find.text('-'), findsAtLeast(2));
    });

    testWidgets('Broadcast Game Summary available', variant: kPlatformVariant, (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const BroadcastGameScreen(
          tournamentId: _tournamentId,
          roundId: _roundId,
          gameId: _gameId,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );
      await tester.pumpWidget(app);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Load the broadcast analysis controller
      await tester.pump();

      expect(find.byType(Chessboard), findsOneWidget);

      // Load the broadcast round game provider
      await tester.pump();

      await tester.tap(find.bySemanticsLabel(RegExp('Computer analysis')));
      //allow switching tabs animation to complete
      await tester.pumpAndSettle();
      expect(find.text('61%'), findsOne);
      expect(find.text('Blunders'), findsOne);
      // Check that the evaluation chart is displayed
      expect(find.byType(LineChart), findsOne);
    });
  });

  group('Engine evaluation:', () {
    group('Engine lines', () {
      testWidgets('are displayed if enabled', (tester) async {
        await makeEngineTestApp(
          tester,
          broadcastGame: (_tournamentId, _roundId, _gameId),
          showEngineLines: true,
        );
        await tester.pump(kRequestEvalDebounceDelay + kFakeWebSocketConnectionLag);
        expect(find.byType(Engineline), findsOne);
      });

      testWidgets('are not displayed if computer analysis is not enabled', (tester) async {
        await makeEngineTestApp(
          tester,
          broadcastGame: (_tournamentId, _roundId, _gameId),
          isServerAnalysisEnabled: false,
          isEngineEnabled: false,
        );
        await tester.pump(kRequestEvalDebounceDelay + kFakeWebSocketConnectionLag);
        expect(find.byType(Engineline), findsNothing);
      });

      testWidgets('are not displayed if engine is disabled by user preferences', (tester) async {
        await makeEngineTestApp(
          tester,
          broadcastGame: (_tournamentId, _roundId, _gameId),
          isEngineEnabled: false,
        );
        await tester.pump(kRequestEvalDebounceDelay + kFakeWebSocketConnectionLag);
        expect(find.byType(Engineline), findsNothing);
      });

      testWidgets('are not displayed if they are disabled by user preferences', (tester) async {
        await makeEngineTestApp(
          tester,
          broadcastGame: (_tournamentId, _roundId, _gameId),
          numEvalLines: 0,
        );
        await tester.pump(kRequestEvalDebounceDelay + kFakeWebSocketConnectionLag);
        expect(find.byType(Engineline), findsNothing);
      });
    });

    group('Engine gauge', () {
      testWidgets('is not displayed if computer analysis is not enabled', (tester) async {
        await makeEngineTestApp(
          tester,
          broadcastGame: (_tournamentId, _roundId, _gameIdWithServerAnalysis),
          isServerAnalysisEnabled: false,
          isEngineEnabled: false,
        );
        await tester.pump(kRequestEvalDebounceDelay + kFakeWebSocketConnectionLag);
        expect(find.byType(EngineGauge), findsNothing);
      });

      testWidgets('is not displayed if engine is disabled and no server eval available', (
        tester,
      ) async {
        await makeEngineTestApp(
          tester,
          broadcastGame: (_tournamentId, _roundId, _gameId),
          isEngineEnabled: false,
        );
        await tester.pump(kRequestEvalDebounceDelay + kFakeWebSocketConnectionLag);
        expect(find.byType(EngineGauge), findsNothing);
      });

      testWidgets('engine gauge is displayed if engine is available', (tester) async {
        await makeEngineTestApp(tester, broadcastGame: (_tournamentId, _roundId, _gameId));
        await tester.pump(kRequestEvalDebounceDelay + kFakeWebSocketConnectionLag);
        expect(find.byType(EngineGauge), findsOne);
      });

      testWidgets('engine gauge is displayed if engine is disabled but an eval is available', (
        tester,
      ) async {
        await makeEngineTestApp(
          tester,
          broadcastGame: (_tournamentId, _roundId, _gameIdWithServerAnalysis),
          isEngineEnabled: false,
        );
        await tester.pump(kRequestEvalDebounceDelay + kFakeWebSocketConnectionLag);
        expect(find.byType(EngineGauge), findsOne);
      });
    });

    group('Engine best move arrow', () {
      testWidgets('is not displayed if best move arrow is disabled', (tester) async {
        await makeEngineTestApp(
          tester,
          broadcastGame: (_tournamentId, _roundId, _gameId),
          showBestMoveArrow: false,
        );
        await tester.pump(kRequestEvalDebounceDelay + kFakeWebSocketConnectionLag);
        expect(find.byType(BoardShapeWidget), findsNothing);
      });

      testWidgets('is not displayed if engine is disabled by user preferences', (tester) async {
        await makeEngineTestApp(
          tester,
          broadcastGame: (_tournamentId, _roundId, _gameId),
          isEngineEnabled: false,
        );
        await tester.pump(kRequestEvalDebounceDelay + kFakeWebSocketConnectionLag);
        expect(find.byType(BoardShapeWidget), findsNothing);
      });

      testWidgets('is displayed if engine is available', (tester) async {
        await makeEngineTestApp(tester, broadcastGame: (_tournamentId, _roundId, _gameId));
        await tester.pump(kRequestEvalDebounceDelay + kFakeWebSocketConnectionLag);
        expect(find.byType(BoardShapeWidget), findsOne);
      });
    });

    group('Local engine is delayed:', () {
      testWidgets('starts local engine if cloud eval is not available', (tester) async {
        await makeEngineTestApp(
          tester,
          broadcastGame: (_tournamentId, _roundId, _gameId),
          isCloudEvalEnabled: false,
        );
        expect(find.byType(EngineButton), findsOne);
        // displays initial state
        expect(find.widgetWithText(EngineButton, '-'), findsOne);

        await tester.pump(kRequestEvalDebounceDelay + kFakeWebSocketConnectionLag);
        // cloud eval is not available, so it still display initial state
        expect(find.widgetWithText(EngineButton, '-'), findsOne);
        expect(isCloudEvalDisplayed(), isFalse);

        // Now wait for local engine
        await tester.pump(kLocalEngineAfterCloudEvalDelay + kEngineEvalEmissionThrottleDelay);
        expect(find.widgetWithText(EngineButton, '16'), findsOne);
      });

      testWidgets('Cloud eval will override local engine eval', (tester) async {
        // Simulates a connection lag that will make the cloud eval come 300ms after the local engine
        final connectionLag =
            kLocalEngineAfterCloudEvalDelay -
            kRequestEvalDebounceDelay +
            const Duration(milliseconds: 300);
        await makeEngineTestApp(
          tester,
          broadcastGame: (_tournamentId, _roundId, _gameId),
          connectionLag: connectionLag,
        );

        // Wait for local engine eval
        await tester.pump(kLocalEngineAfterCloudEvalDelay);
        expect(find.widgetWithText(EngineButton, '15'), findsOne);

        // cloud eval will be available 300ms after the local engine eval
        await tester.pump(const Duration(milliseconds: 300));
        expect(isCloudEvalDisplayed(), isTrue);
        expect(find.widgetWithText(EngineButton, '36'), findsOne);
      });

      testWidgets('Local engine will not override cloud eval with greater depth', (tester) async {
        // Simulates a connection lag that will make the local engine come 100ms after the cloud eval
        final connectionLag =
            kLocalEngineAfterCloudEvalDelay -
            kRequestEvalDebounceDelay +
            const Duration(milliseconds: 100);
        await makeEngineTestApp(
          tester,
          broadcastGame: (_tournamentId, _roundId, _gameId),
          connectionLag: connectionLag,
        );

        // Wait for local engine eval
        await tester.pump(kLocalEngineAfterCloudEvalDelay);
        expect(find.widgetWithText(EngineButton, '15'), findsOne);

        // Cloud eval will be available 100ms after the first local engine eval emission
        await tester.pump(const Duration(milliseconds: 100));
        expect(isCloudEvalDisplayed(), isTrue);
        expect(find.widgetWithText(EngineButton, '36'), findsOne);

        // local engine is still running, but it will not override the cloud eval
        // wait for the next local engine eval emission (after throttle delay minus the 100ms already waited)
        await tester.pump(kEngineEvalEmissionThrottleDelay - const Duration(milliseconds: 100));
        expect(isCloudEvalDisplayed(), isTrue);
        expect(find.widgetWithText(EngineButton, '36'), findsOne);
      });
    });
  });

  group('User-added moves', () {
    testWidgets('extending the mainline renders the move in italic', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const BroadcastGameScreen(
          tournamentId: _tournamentId,
          roundId: _roundId,
          gameId: _gameId,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);
      // Load the broadcast analysis controller
      await tester.pump();
      // Load the broadcast round game provider
      await tester.pump();

      // Game ends at 11... Qc8, white to move.
      // Play Ne5-c6 to extend the mainline beyond the broadcast game.
      await playMove(tester, 'e5', 'c6');

      expect(_hasMoveWithItalic(tester, 'Nc6'), isTrue);
    });

    testWidgets('promoting a sideline to mainline does not render the move in italic', (
      tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const BroadcastGameScreen(
          tournamentId: _tournamentId,
          roundId: _roundId,
          gameId: _gameId,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);
      // Load the broadcast analysis controller
      await tester.pump();
      // Load the broadcast round game provider
      await tester.pump();

      // Go back one move to after 11. Kxg2 (black to move).
      await tester.tap(find.byKey(const ValueKey('goto-previous')));
      await tester.pump();

      // Play e7-e6 as a sideline (not italic because it is not on the mainline).
      await playMove(tester, 'e7', 'e6');

      final container = ProviderScope.containerOf(tester.element(find.byType(BroadcastGameScreen)));
      final ctrlProvider = broadcastAnalysisControllerProvider((
        roundId: _roundId,
        gameId: _gameId,
      ));

      // Capture the sideline path, then promote it to mainline.
      final sidelinePath = container.read(ctrlProvider).requireValue.currentPath;
      container.read(ctrlProvider.notifier).promoteVariation(sidelinePath, true);
      await tester.pump();

      // promoteAt only reorders children — italic style stays false after promotion.
      expect(_hasMoveWithItalic(tester, 'e6'), isFalse);
    });

    testWidgets('adding a sideline does not render the move in italic', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const BroadcastGameScreen(
          tournamentId: _tournamentId,
          roundId: _roundId,
          gameId: _gameId,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);
      // Load the broadcast analysis controller
      await tester.pump();
      // Load the broadcast round game provider
      await tester.pump();

      // Go back one move to after 11. Kxg2 (black to move).
      await tester.tap(find.byKey(const ValueKey('goto-previous')));
      await tester.pump();

      // Play e7-e6 instead of the mainline 11... Qc8, creating a sideline.
      await playMove(tester, 'e7', 'e6');

      expect(_hasMoveWithItalic(tester, 'e6'), isFalse);
    });
  });

  group('Socket of the round', () {
    // Non-regression tests for https://github.com/lichess-org/mobile/issues/4239: opening a game of
    // another round closes the socket, which was not reopened when coming back.
    const otherRoundId = BroadcastRoundId('OtherRnd');
    final pgn = broadcastGamePgnResponses[_gameId]!;
    // The mainline ends at 11... Qc8: this is the next move.
    final pgnWithNextMove = pgn.replaceFirst(RegExp(r'\*\s*$'), '12. Be3 { [%clk 0:59:55] } *\n');

    /// Goes from the game to one of another round, and back once the idle socket of the other round
    /// is disposed.
    Future<void> openOtherRoundAndComeBack(
      WidgetTester tester, {
      required SocketPool socketPool,
      VoidCallback? whileAway,
    }) async {
      final navigator = Navigator.of(tester.element(find.byType(BroadcastGameScreen)));
      navigator.push(
        BroadcastGameScreen.buildRoute(
          tournamentId: _tournamentId,
          roundId: otherRoundId,
          gameId: _gameIdWithEmptyFideId,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(
        socketPool.currentClient.route,
        BroadcastAnalysisController.broadcastSocketUri(otherRoundId),
      );

      whileAway?.call();

      navigator.pop();
      await tester.pump();
      // Longer than the time after which the pool goes back to the default socket.
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 3));
    }

    Future<SocketPool> pumpGameScreen(
      WidgetTester tester, {
      required FutureOr<String> Function() getPgn,
      int Function()? getStatus,
      WebSocketChannelFactory factory = defaultFakeWebSocketChannelFactory,
    }) async {
      final mockClient = MockClient((request) async {
        final path = request.url.path;
        if (path == '/api/study/$_roundId/$_gameId.pgn') {
          return await mockResponse(
            await getPgn(),
            getStatus?.call() ?? 200,
            headers: {'content-type': 'application/x-chess-pgn; charset=utf-8'},
          );
        }
        return await client.get(request.url);
      });

      final app = await makeTestProviderScopeApp(
        tester,
        home: const BroadcastGameScreen(
          tournamentId: _tournamentId,
          roundId: _roundId,
          gameId: _gameId,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(mockClient, ref),
          ),
          webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith(
            (_) => factory,
          ),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final context = tester.element(find.byType(BroadcastGameScreen));
      final socketPool = ProviderScope.containerOf(context).read(socketPoolProvider);
      return socketPool;
    }

    testWidgets('is reopened when coming back from a game of another round', (tester) async {
      final socketPool = await pumpGameScreen(tester, getPgn: () => pgn);
      expect(boardHasPiece(tester, Square.c1, Piece.whiteBishop), isTrue);

      await openOtherRoundAndComeBack(tester, socketPool: socketPool);

      expect(
        socketPool.currentClient.route,
        BroadcastAnalysisController.broadcastSocketUri(_roundId),
      );
      expect(socketPool.currentClient.isConnected, isTrue);

      final livePath = Root.fromPgnGame(PgnGame.parsePgn(pgn)).mainlinePath;
      sendServerSocketMessages(Uri(path: '/study/$_roundId/socket/v6'), [
        jsonEncode({
          't': 'addNode',
          'd': {
            'n': {
              'fen': 'rnq2rk1/pp2ppbp/5np1/2P1N3/2N5/4B1P1/PP2PPKP/R2Q1R2 b - - 2 12',
              'uci': 'c1e3',
              'san': 'Be3',
              'clock': 359500,
            },
            'p': {'chapterId': _gameId.value, 'path': livePath.value},
            'relayPath': '!',
          },
        }),
      ]);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(boardHasPiece(tester, Square.e3, Piece.whiteBishop), isTrue);
    });

    testWidgets('is reopened when coming back with a predictive back gesture', (tester) async {
      final socketPool = await pumpGameScreen(tester, getPgn: () => pgn);

      Navigator.of(tester.element(find.byType(BroadcastGameScreen))).push(
        BroadcastGameScreen.buildRoute(
          tournamentId: _tournamentId,
          roundId: otherRoundId,
          gameId: _gameIdWithEmptyFideId,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(
        socketPool.currentClient.route,
        BroadcastAnalysisController.broadcastSocketUri(otherRoundId),
      );

      await predictiveBack(tester);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 3));

      expect(find.byType(BroadcastGameScreen), findsOneWidget);
      expect(
        socketPool.currentClient.route,
        BroadcastAnalysisController.broadcastSocketUri(_roundId),
      );
      expect(socketPool.currentClient.isConnected, isTrue);
    });

    testWidgets('loads and evaluates the moves missed while it was closed', (tester) async {
      final factory = ListenableFakeWebSocketChannelFactory(createDefaultFakeWebSocketChannel);
      addTearDown(factory.dispose);
      final evalPaths = <String>[];
      factory.outgoingMessages(Uri(path: '/study/$_roundId/socket/v6')).listen((message) {
        if (jsonDecode(message as String) case {'t': 'evalGet', 'd': {'path': final String path}}) {
          evalPaths.add(path);
        }
      });

      var currentPgn = pgn;
      final socketPool = await pumpGameScreen(tester, getPgn: () => currentPgn, factory: factory);

      final container = ProviderScope.containerOf(tester.element(find.byType(BroadcastGameScreen)));
      final ctrlProvider = broadcastAnalysisControllerProvider((
        roundId: _roundId,
        gameId: _gameId,
      ));
      container.read(ctrlProvider.notifier).toggleEngineThreatMode();
      expect(container.read(ctrlProvider).requireValue.engineInThreatMode, isTrue);

      await openOtherRoundAndComeBack(
        tester,
        socketPool: socketPool,
        whileAway: () => currentPgn = pgnWithNextMove,
      );

      expect(boardHasPiece(tester, Square.e3, Piece.whiteBishop), isTrue);
      expect(
        evalPaths.last,
        Root.fromPgnGame(PgnGame.parsePgn(pgnWithNextMove)).mainlinePath.value,
      );
      expect(container.read(ctrlProvider).requireValue.engineInThreatMode, isFalse);
    });

    testWidgets('evaluates a missed move only once the screen has the socket again', (
      tester,
    ) async {
      var currentPgn = pgn;
      await pumpGameScreen(tester, getPgn: () => currentPgn);
      final container = ProviderScope.containerOf(tester.element(find.byType(BroadcastGameScreen)));
      final ctrlProvider = broadcastAnalysisControllerProvider((
        roundId: _roundId,
        gameId: _gameId,
      ));
      final livePath = Root.fromPgnGame(PgnGame.parsePgn(pgnWithNextMove)).mainlinePath;
      UciPath? evaluatedPath() => container
          .read(
            positionEvaluatorProvider(container.read(ctrlProvider).requireValue.evaluationContext),
          )
          .currentWork
          ?.path;

      final navigator = Navigator.of(tester.element(find.byType(BroadcastGameScreen)));
      navigator.push(
        BroadcastGameScreen.buildRoute(
          tournamentId: _tournamentId,
          roundId: otherRoundId,
          gameId: _gameIdWithEmptyFideId,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // The game under the other one is also reloaded when the app is resumed.
      currentPgn = pgnWithNextMove;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 3));
      expect(container.read(ctrlProvider).requireValue.currentPath, livePath);
      expect(evaluatedPath(), isNot(livePath));

      navigator.pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 3));
      expect(evaluatedPath(), livePath);
    });

    testWidgets('loads the game that failed to load when coming back', (tester) async {
      var status = 500;
      final socketPool = await pumpGameScreen(tester, getPgn: () => pgn, getStatus: () => status);
      expect(find.byType(Chessboard), findsNothing);

      status = 200;
      await openOtherRoundAndComeBack(tester, socketPool: socketPool);

      expect(boardHasPiece(tester, Square.c1, Piece.whiteBishop), isTrue);
    });

    testWidgets('loads the game again if the socket was closed while it was loading', (
      tester,
    ) async {
      final firstPgn = Completer<String>();
      var requests = 0;
      final socketPool = await pumpGameScreen(
        tester,
        getPgn: () => ++requests == 1 ? firstPgn.future : pgnWithNextMove,
      );
      expect(requests, 1);

      await openOtherRoundAndComeBack(tester, socketPool: socketPool);
      // The response to the first request is older than the last move.
      firstPgn.complete(pgn);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(requests, 2);
      expect(boardHasPiece(tester, Square.e3, Piece.whiteBishop), isTrue);
    });

    testWidgets('loads the game when the socket was closed in the background before connecting', (
      tester,
    ) async {
      final factory = _OfflineWebSocketChannelFactory();
      final socketPool = await pumpGameScreen(tester, getPgn: () => pgn, factory: factory);
      expect(find.byType(Chessboard), findsNothing);

      // The test pool doesn't observe the app lifecycle: it has to be told about it.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      socketPool.onAppHidden();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(kDisconnectOnBackgroundTimeout + const Duration(seconds: 1));
      expect(socketPool.currentClient.isActive, isFalse);

      factory.isOnline = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      socketPool.onAppShown();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(Chessboard), findsOneWidget);
    });
  });
}

/// Checks if the cloud eval label is displayed in the EngineButton widget
bool isCloudEvalDisplayed() {
  return find.widgetWithText(EngineButton, 'CLOUD').evaluate().isNotEmpty;
}

/// Returns true if any [RichText] in the widget tree contains a [TextSpan]
/// with [text] rendered in italic.
bool _hasMoveWithItalic(WidgetTester tester, String text) {
  return tester
      .widgetList<RichText>(find.byType(RichText))
      .any((richText) => _spanHasItalicText(richText.text, text));
}

bool _spanHasItalicText(InlineSpan span, String text) {
  if (span is TextSpan) {
    if (span.text == text && span.style?.fontStyle == FontStyle.italic) return true;
    for (final child in span.children ?? <InlineSpan>[]) {
      if (_spanHasItalicText(child, text)) return true;
    }
  }
  return false;
}

/// A [WebSocketChannelFactory] that cannot connect until [isOnline] is set.
class _OfflineWebSocketChannelFactory() implements WebSocketChannelFactory {
  bool isOnline = false;

  @override
  Future<WebSocketChannel> create(
    String url, {
    Map<String, String> headers = const {},
    Duration timeout = const Duration(seconds: 1),
  }) async {
    if (!isOnline) throw Exception('No network');
    return createDefaultFakeWebSocketChannel(Uri.parse(url));
  }
}
