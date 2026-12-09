import 'dart:convert';

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show Abortable, RequestAbortedException, StreamedResponse;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/explorer/opening_explorer.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/explorer/explorer_view.dart';
import 'package:lichess_mobile/src/view/explorer/opening_explorer_view.dart';
import 'package:lichess_mobile/src/view/explorer/opening_explorer_widgets.dart';
import 'package:lichess_mobile/src/view/explorer/tablebase_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../network/fake_http_client_factory.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  final user = LightUser(id: UserId.fromUserName('John'), name: 'John');
  final authUser = AuthUser(user: user, token: 'test-token');

  final mockClient = MockClient((request) {
    if (request.url.host == kLichessOpeningExplorerHost) {
      if (request.url.path == '/masters') {
        return mockResponse(mastersOpeningExplorerResponse, 200);
      }
    }
    if (request.url.host == kLichessTablebaseHost) {
      if (request.url.path == '/standard') {
        return mockResponse(tablebaseResponse, 200);
      }
    }
    return mockResponse('', 404);
  });

  group('ExplorerView', () {
    testWidgets('shows opening explorer for position with >8 pieces', (WidgetTester tester) async {
      final position = Chess.fromSetup(
        Setup.parseFen('r4rk1/pb2qppp/2n1pn2/1pb5/8/PP1N1NP1/1Q2PPBP/R1B2RK1 b - - 2 15'),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: ExplorerView(
            pov: Side.white,
            position: position,
            onMoveSelected: (move) => {},
            isComputerAnalysisAllowed: true,
          ),
        ),
        authUser: authUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
        },
      );
      await tester.pumpWidget(app);

      // wait for opening explorer data to load
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(OpeningExplorerView), findsOneWidget);
      expect(find.byType(TablebaseView), findsNothing);
    });

    testWidgets('uses lichess database for crazyhouse when masters is selected', (
      WidgetTester tester,
    ) async {
      Uri? openingExplorerUrl;
      final mockClient = MockClient((request) {
        if (request.url.host == kLichessOpeningExplorerHost) {
          openingExplorerUrl = request.url;
          if (request.url.path == '/lichess') {
            return mockResponse(mastersOpeningExplorerResponse, 200);
          }
        }
        return mockResponse('', 404);
      });

      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: ExplorerView(
            pov: Side.white,
            position: Crazyhouse.initial,
            onMoveSelected: (move) {},
            isComputerAnalysisAllowed: true,
          ),
        ),
        authUser: authUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 350));

      expect(openingExplorerUrl?.path, '/lichess');
      expect(openingExplorerUrl?.queryParameters['variant'], 'crazyhouse');
    });

    testWidgets('shows tablebase for 8-piece endgame', (WidgetTester tester) async {
      // 8-piece endgame position
      final position = Chess.fromSetup(Setup.parseFen('6k1/8/8/8/3RPP1P/4K3/4N2q/8 b - - 0 114'));

      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: ExplorerView(
            pov: Side.white,
            position: position,
            onMoveSelected: (move) => {},
            isComputerAnalysisAllowed: true,
          ),
        ),
        authUser: authUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
        },
      );
      await tester.pumpWidget(app);

      // wait for tablebase data to load
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(TablebaseView), findsOneWidget);
      expect(find.byType(OpeningExplorerView), findsNothing);
    });
    testWidgets('shows tablebase for endgame position', (WidgetTester tester) async {
      final position = Chess.fromSetup(Setup.parseFen('4k3/8/4q3/4PR2/5P2/6NK/8/8 w - - 3 131'));

      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: ExplorerView(
            pov: Side.white,
            position: position,
            onMoveSelected: (move) => {},
            isComputerAnalysisAllowed: true,
          ),
        ),
        authUser: authUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
        },
      );
      await tester.pumpWidget(app);

      // wait for tablebase data to load
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(TablebaseView), findsOneWidget);
      expect(find.byType(OpeningExplorerView), findsNothing);
      // Check if the specific move is parsed correctly
      expect(find.text('Winning'), findsOneWidget);
      expect(find.text('Kh4'), findsOneWidget);
    });

    testWidgets('shows checkmate message for checkmate position', (WidgetTester tester) async {
      // Fool's mate position
      final position = Chess.fromSetup(
        Setup.parseFen('r1bqkb1r/pppp1Qpp/2n2n2/4p3/2B1P3/8/PPPP1PPP/RNB1K1NR b KQkq - 0 4'),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: ExplorerView(
            pov: Side.white,
            position: position,
            onMoveSelected: (move) => {},
            isComputerAnalysisAllowed: true,
          ),
        ),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
        },
      );
      await tester.pumpWidget(app);

      expect(find.text('Checkmate'), findsOneWidget);
      expect(find.byType(OpeningExplorerView), findsNothing);
      expect(find.byType(TablebaseView), findsNothing);
    });

    testWidgets('shows stalemate message for stalemate position', (WidgetTester tester) async {
      // Stalemate position
      final position = Chess.fromSetup(Setup.parseFen('6k1/6P1/6K1/8/8/8/8/8 b - - 0 1'));

      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: ExplorerView(
            pov: Side.white,
            position: position,
            onMoveSelected: (move) => {},
            isComputerAnalysisAllowed: true,
          ),
        ),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(() => mockClient);
          }),
        },
      );
      await tester.pumpWidget(app);

      expect(find.text('Stalemate'), findsOneWidget);
      expect(find.byType(OpeningExplorerView), findsNothing);
      expect(find.byType(TablebaseView), findsNothing);
    });
  });

  group('OpeningExplorerView requests', () {
    final afterE4 = Chess.initial.play(Move.parse('e2e4')!);
    final afterE5 = afterE4.play(Move.parse('e7e5')!);
    final afterNf3Nf6 = Chess.initial.play(Move.parse('g1f3')!).play(Move.parse('g8f6')!);

    /// The explorer requests: the FEN and whether the request was aborted.
    late List<({String fen, bool Function() isAborted})> requests;
    late ValueNotifier<Position> positions;

    /// The FENs whose requests fail.
    late Set<String> failingFens;

    Future<void> pumpView(WidgetTester tester) async {
      requests = [];
      failingFens = {};
      positions = ValueNotifier(Chess.initial);
      addTearDown(positions.dispose);

      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: ValueListenableBuilder<Position>(
            valueListenable: positions,
            builder: (context, position, _) => OpeningExplorerView(
              pov: Side.white,
              position: position,
              onMoveSelected: (move) => positions.value = position.play(move),
            ),
          ),
        ),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(
              () => MockClient.streaming((request, _) async {
                StreamedResponse respond(String body, int code) =>
                    StreamedResponse(Stream.value(utf8.encode(body)), code);
                if (request.url.host != kLichessOpeningExplorerHost) return respond('', 404);
                // The mock client leaves aborting a request to its handler.
                var aborted = false;
                (request as Abortable).abortTrigger?.then((_) => aborted = true);
                requests.add((fen: request.url.queryParameters['fen']!, isAborted: () => aborted));
                await Future<void>.delayed(const Duration(milliseconds: 100));
                if (aborted) throw RequestAbortedException(request.url);
                if (failingFens.contains(request.url.queryParameters['fen'])) {
                  return respond('', 500);
                }
                return respond(mastersOpeningExplorerResponse, 200);
              }),
            );
          }),
        },
      );
      await tester.pumpWidget(app);
      await tester.pump();
    }

    testWidgets('requests a position at once, unless stepping through moves', (tester) async {
      await pumpView(tester);
      expect(requests.map((r) => r.fen), [Chess.initial.fen]);
      await tester.pump(const Duration(milliseconds: 200));

      positions.value = afterE4;
      await tester.pump();
      expect(requests.map((r) => r.fen), [Chess.initial.fen, afterE4.fen]);

      // Stepping on before the wait is over: the request of the previous position is aborted, and
      // the new position is requested once the user stops.
      await tester.pump(const Duration(milliseconds: 50));
      positions.value = afterE5;
      await tester.pump();
      await tester.pump();
      expect(requests, hasLength(2));
      expect(requests[1].isAborted(), isTrue);

      await tester.pump(const Duration(milliseconds: 349));
      expect(requests, hasLength(2));
      await tester.pump(const Duration(milliseconds: 1));
      expect(requests.map((r) => r.fen), [Chess.initial.fen, afterE4.fen, afterE5.fen]);
      expect(requests[2].isAborted(), isFalse);

      await tester.pump(const Duration(milliseconds: 200));
    });

    testWidgets('waits less after a move selected in the explorer', (tester) async {
      await pumpView(tester);
      await tester.pump(const Duration(milliseconds: 200));

      // Moving on, then selecting a move in the explorer within the wait after it.
      positions.value = afterNf3Nf6;
      await tester.pump();
      expect(requests, hasLength(2));
      await tester.pump(const Duration(milliseconds: 150));

      await tester.tap(find.widgetWithText(TableRowInkWell, 'e4'));
      await tester.pump();
      expect(requests, hasLength(2));
      await tester.pump(const Duration(milliseconds: 49));
      expect(requests, hasLength(2));
      await tester.pump(const Duration(milliseconds: 1));
      expect(requests.last.fen, afterNf3Nf6.play(Move.parse('e2e4')!).fen);

      await tester.pump(const Duration(milliseconds: 200));
    });

    testWidgets('shows the last error, not an older position, while loading', (tester) async {
      await pumpView(tester);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(Table), findsOneWidget);

      failingFens = {afterE4.fen, afterE5.fen};
      positions.value = afterE4;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Could not load opening explorer data.'), findsOneWidget);

      // Loading the next position, which fails as well.
      positions.value = afterE5;
      await tester.pump();
      expect(find.text('Could not load opening explorer data.'), findsOneWidget);
      expect(find.byType(Table), findsNothing);

      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Could not load opening explorer data.'), findsOneWidget);
      expect(find.byType(Table), findsNothing);
    });
  });

  group('TablebaseView', () {
    for (final pieceNotation in PieceNotation.values) {
      testWidgets('uses ${pieceNotation.name} piece notation', (tester) async {
        final position = Chess.fromSetup(Setup.parseFen('4k3/8/4q3/4PR2/5P2/6NK/8/8 w - - 3 131'));

        final app = await makeTestProviderScopeApp(
          tester,
          home: Scaffold(body: TablebaseView(position: position)),
          authUser: authUser,
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
              return FakeHttpClientFactory(() => mockClient);
            }),
            pieceNotationProvider: pieceNotationProvider.overrideWithValue(
              AsyncValue.data(pieceNotation),
            ),
          },
        );
        await tester.pumpWidget(app);
        await tester.pump(const Duration(milliseconds: 350));

        final moveText = tester.widget<Text>(find.text('Kh4'));
        expect(
          moveText.style?.fontFamily,
          pieceNotation == PieceNotation.symbol ? 'ChessFont' : isNull,
        );
      });
    }
  });

  group('OpeningExplorerMoveTable', () {
    for (final pieceNotation in PieceNotation.values) {
      testWidgets('uses ${pieceNotation.name} piece notation', (tester) async {
        final app = await makeTestProviderScopeApp(
          tester,
          home: Scaffold(
            body: OpeningExplorerMoveTable(
              moves: IList(const [
                OpeningMove(uci: 'g1f3', san: 'Nf3', white: 50, draws: 10, black: 40),
              ]),
              whiteWins: 50,
              draws: 10,
              blackWins: 40,
            ),
          ),
          overrides: {
            pieceNotationProvider: pieceNotationProvider.overrideWithValue(
              AsyncValue.data(pieceNotation),
            ),
          },
        );
        await tester.pumpWidget(app);
        await tester.pump();

        final moveText = tester.widget<Text>(find.text('Nf3'));
        expect(
          moveText.style?.fontFamily,
          pieceNotation == PieceNotation.symbol ? 'ChessFont' : isNull,
        );
      });
    }

    testWidgets('calls onMoveSelected with a DropMove when tapping a drop move row', (
      tester,
    ) async {
      Move? selectedMove;

      final app = await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: OpeningExplorerMoveTable(
            moves: IList(const [
              OpeningMove(uci: 'P@c4', san: 'P@c4', white: 50, draws: 10, black: 40),
            ]),
            whiteWins: 50,
            draws: 10,
            blackWins: 40,
            onMoveSelected: (move) => selectedMove = move,
          ),
        ),
      );
      await tester.pumpWidget(app);

      // Tap the move SAN cell to trigger onMoveSelected
      await tester.tap(find.text('P@c4'));
      await tester.pump();

      expect(selectedMove, isNotNull);
      expect(selectedMove, isA<DropMove>());
      expect((selectedMove as DropMove?)?.role, Role.pawn);
      expect(selectedMove?.to, Square.c4);
    });
  });
}

const mastersOpeningExplorerResponse = '''
{
  "white": 834333,
  "draws": 1085272,
  "black": 600303,
  "moves": [
    {
      "uci": "e2e4",
      "san": "e4",
      "averageRating": 2399,
      "white": 372266,
      "draws": 486092,
      "black": 280238,
      "game": null
    }
  ],
  "topGames": [],
  "opening": null
}
''';

const tablebaseResponse = '''
{
    "checkmate": false,
    "stalemate": false,
    "variant_win": false,
    "variant_loss": false,
    "insufficient_material": false,
    "dtz": 63,
    "precise_dtz": 63,
    "dtm": null,
    "dtw": null,
    "dtc": null,
    "category": "win",
    "moves": [{
        "uci": "h3h4",
        "san": "Kh4",
        "zeroing": false,
        "checkmate": false,
        "stalemate": false,
        "variant_win": false,
        "variant_loss": false,
        "insufficient_material": false,
        "dtz": -62,
        "precise_dtz": -62,
        "dtm": null,
        "dtw": null,
        "dtc": null,
        "category": "loss"
    }
  ]
}
''';
