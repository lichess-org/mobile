import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/db/database.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/tv/tv_channel.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/view/watch/tv_screen.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../example_data.dart';
import '../../model/game/game_socket_example_data.dart';
import '../../network/fake_http_client_factory.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  const gameId = GameId('qVChCOTc');
  // The TV controller opens this socket route for the initial game.
  final tvSocketUri = Uri(path: '/watch/$gameId/white/v6');

  Uri watchSocketUri(GameId id, Side orientation) =>
      Uri(path: '/watch/${id.value}/${orientation.name}/v6');

  Future<void> loadGame(
    WidgetTester tester, {
    String pgn = '',
    Uri? socketUri,
    GameId? gameId,
    ExportedGame? game,
    String whiteUserName = 'Peter',
    String blackUserName = 'Steven',
    TournamentMeta? tournament,
  }) async {
    final uri = socketUri ?? tvSocketUri;
    final id = gameId ?? game?.id ?? const GameId('qVChCOTc');
    await tester.pump(kFakeWebSocketConnectionLag);
    sendServerSocketMessages(uri, [
      makeFullEvent(
        id,
        pgn,
        whiteUserName: game?.white.user?.name ?? whiteUserName,
        blackUserName: game?.black.user?.name ?? blackUserName,
        tournament: tournament,
      ),
    ]);
    await tester.pump();
  }

  group('TvScreen (readonly GameLayout board)', () {
    testWidgets('loads the game and displays a non-interactive board', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TvScreen(channel: TvChannel.best, initialGame: (gameId, Side.white)),
      );
      await tester.pumpWidget(app);

      // While loading, an empty board is shown.
      expect(find.byType(Chessboard), findsOneWidget);
      expect(getBoardPieces(tester), isEmpty);

      await loadGame(tester);

      // The full position is displayed once the game loads.
      expect(getBoardPieces(tester).length, 32);
      expect(find.text('Peter'), findsOneWidget);
      expect(find.text('Steven'), findsOneWidget);

      // The TV board is a spectator board: it must not be interactive.
      expect(tester.widget<Chessboard>(find.byType(Chessboard)).interactive, isFalse);
    });

    testWidgets('updates the board when a move event is received', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TvScreen(channel: TvChannel.best, initialGame: (gameId, Side.white)),
      );
      await tester.pumpWidget(app);
      await loadGame(tester);

      expect(boardHasPiece(tester, Square.e2, Piece.whitePawn), isTrue);

      // Server broadcasts the first move (e2-e4).
      sendServerSocketMessages(tvSocketUri, [
        '{"t": "move", "v": 1, "d": {"ply": 1, "uci": "e2e4", "san": "e4", "clock": {"white": 180, "black": 180}}}',
      ]);
      await tester.pump();

      // The board advances to the new position and stays non-interactive.
      expect(boardHasPiece(tester, Square.e4, Piece.whitePawn), isTrue);
      expect(getBoardPieces(tester).containsKey(Square.e2), isFalse);
      expect(getBoardLastMove(tester), const NormalMove(from: Square.e2, to: Square.e4));
      expect(tester.widget<Chessboard>(find.byType(Chessboard)).interactive, isFalse);
    });

    testWidgets('navigates to the previous move with the bottom bar', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TvScreen(channel: TvChannel.best, initialGame: (gameId, Side.white)),
      );
      await tester.pumpWidget(app);
      await loadGame(tester);

      sendServerSocketMessages(tvSocketUri, [
        '{"t": "move", "v": 1, "d": {"ply": 1, "uci": "e2e4", "san": "e4", "clock": {"white": 180, "black": 180}}}',
      ]);
      await tester.pump();
      expect(boardHasPiece(tester, Square.e4, Piece.whitePawn), isTrue);

      // Step back one move via the bottom bar.
      await tester.tap(find.byKey(const ValueKey('goto-previous')));
      await tester.pump();

      // The board shows the position before the move again.
      expect(boardHasPiece(tester, Square.e2, Piece.whitePawn), isTrue);
      expect(getBoardPieces(tester).containsKey(Square.e4), isFalse);
      expect(tester.widget<Chessboard>(find.byType(Chessboard)).interactive, isFalse);
    });

    testWidgets('catches up with the game from the full event sent after a reconnect', (
      tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TvScreen(channel: TvChannel.best, initialGame: (gameId, Side.white)),
      );
      await tester.pumpWidget(app);
      await loadGame(tester);
      expect(boardHasPiece(tester, Square.e2, Piece.whitePawn), isTrue);

      // The socket was down while e4 and e5 were played: the server sends the game as it is now.
      sendServerSocketMessages(tvSocketUri, [
        makeFullEvent(
          gameId,
          'e4 e5',
          whiteUserName: 'Peter',
          blackUserName: 'Steven',
          socketVersion: 2,
        ),
      ]);
      await tester.pump();
      expect(boardHasPiece(tester, Square.e4, Piece.whitePawn), isTrue);
      expect(boardHasPiece(tester, Square.e5, Piece.blackPawn), isTrue);

      // The next move follows the version of that full event, with no gap.
      sendServerSocketMessages(tvSocketUri, [
        '{"t": "move", "v": 3, "d": {"ply": 3, "uci": "g1f3", "san": "Nf3", "clock": {"white": 180, "black": 180}}}',
      ]);
      await tester.pump();
      expect(boardHasPiece(tester, Square.f3, Piece.whiteKnight), isTrue);
    });

    testWidgets('channel TV moves on when the game ended while the socket was down', (
      tester,
    ) async {
      const nextGameId = GameId('nextGame');
      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: const TvScreen(channel: TvChannel.best, initialGame: (gameId, Side.white)),
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
              (_) => FakeHttpClientFactory(
                () => MockClient(
                  (r) => r.url.path == '/api/tv/channels'
                      ? mockResponse(_bestChannelJson(nextGameId), 200)
                      : mockResponse('', 404),
                ),
              ),
            ),
          },
        ),
      );
      await loadGame(tester);
      expect(find.text('Peter'), findsOneWidget);

      // The game ended during the outage, and the `tvSelect` that moved the channel on was lost.
      sendServerSocketMessages(tvSocketUri, [
        makeFullEvent(
          gameId,
          'e4 e5',
          whiteUserName: 'Peter',
          blackUserName: 'Steven',
          socketVersion: 2,
          status: .resign,
        ),
      ]);
      await tester.pump();
      await tester.pump(kFakeWebSocketConnectionLag);
      await loadGame(
        tester,
        socketUri: watchSocketUri(nextGameId, Side.black),
        gameId: nextGameId,
        whiteUserName: 'Alice',
        blackUserName: 'Bob',
      );
      expect(find.text('Peter'), findsNothing);
      expect(find.text('Alice'), findsOneWidget);
    });

    testWidgets('channel TV tries again while the channel still features the ended game', (
      tester,
    ) async {
      const nextGameId = GameId('nextGame');
      var lookups = 0;
      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: const TvScreen(channel: TvChannel.best, initialGame: (gameId, Side.white)),
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
              (_) => FakeHttpClientFactory(
                () => MockClient((r) {
                  if (r.url.path != '/api/tv/channels') return mockResponse('', 404);
                  lookups++;
                  return mockResponse(
                    lookups == 1
                        ? _bestChannelJson(gameId, side: Side.white)
                        : _bestChannelJson(nextGameId),
                    200,
                  );
                }),
              ),
            ),
          },
        ),
      );
      await loadGame(tester);

      sendServerSocketMessages(tvSocketUri, [
        makeFullEvent(
          gameId,
          'e4 e5',
          whiteUserName: 'Peter',
          blackUserName: 'Steven',
          socketVersion: 2,
          status: .resign,
        ),
      ]);
      await tester.pump();
      await tester.pump();
      expect(lookups, 1);
      expect(find.text('Peter'), findsOneWidget, reason: 'the channel still features the game');

      await tester.pump(const Duration(seconds: 3));
      expect(lookups, 2);
      await tester.pump(kFakeWebSocketConnectionLag);
      await loadGame(
        tester,
        socketUri: watchSocketUri(nextGameId, Side.black),
        gameId: nextGameId,
        whiteUserName: 'Alice',
        blackUserName: 'Bob',
      );
      expect(find.text('Alice'), findsOneWidget);

      // The new game's controller does not look any further.
      await tester.pump(const Duration(seconds: 10));
      expect(lookups, 2);
    });

    testWidgets('reconnects when moves went by while the first state was being built', (
      tester,
    ) async {
      final user = LightUser(id: UserId.fromUserName('nfchess13'), name: 'NFChess13');
      final watchUri = watchSocketUri(gameId, Side.white);
      var connections = 0;

      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: TvScreen(user: user, initialGame: (gameId, Side.white)),
          overrides: {
            webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith(
              (_) => FakeWebSocketChannelFactory((uri) {
                if (uri.path == watchUri.path) connections++;
                return createDefaultFakeWebSocketChannel(uri);
              }),
            ),
          },
        ),
      );
      await tester.pump(kFakeWebSocketConnectionLag);
      expect(connections, 1);

      // A move comes right behind the full event, while user TV loads its chat.
      sendServerSocketMessages(watchUri, [
        makeFullEvent(gameId, '', whiteUserName: 'Peter', blackUserName: 'Steven'),
        '{"t": "move", "v": 1, "d": {"ply": 1, "uci": "e2e4", "san": "e4", "clock": {"white": 180, "black": 180}}}',
      ]);
      await tester.pump();
      await tester.pump();
      expect(connections, 2, reason: 'the move went by with no state to apply it to');

      // The server sends the game as it is now on the new connection.
      await tester.pump(kFakeWebSocketConnectionLag);
      sendServerSocketMessages(watchUri, [
        makeFullEvent(
          gameId,
          'e4',
          whiteUserName: 'Peter',
          blackUserName: 'Steven',
          socketVersion: 1,
        ),
      ]);
      await tester.pump(const Duration(milliseconds: 500));
      expect(boardHasPiece(tester, Square.e4, Piece.whitePawn), isTrue);
    });

    testWidgets('loads when the app went to the background and back before the game came', (
      tester,
    ) async {
      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: const TvScreen(channel: TvChannel.best, initialGame: (gameId, Side.white)),
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
              (_) => FakeHttpClientFactory(
                () => MockClient(
                  (r) => r.url.path == '/api/tv/channels'
                      ? mockResponse(_bestChannelJson(gameId, side: Side.white), 200)
                      : mockResponse('', 404),
                ),
              ),
            ),
          },
        ),
      );

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      await loadGame(tester);
      expect(find.text('Peter'), findsOneWidget);
      expect(getBoardPieces(tester).length, 32);
    });

    testWidgets('recovers from a failed first load when the app comes back to the foreground', (
      tester,
    ) async {
      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: const TvScreen(channel: TvChannel.best, initialGame: (gameId, Side.white)),
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
              (_) => FakeHttpClientFactory(
                () => MockClient(
                  (r) => r.url.path == '/api/tv/channels'
                      ? mockResponse(_bestChannelJson(gameId, side: Side.white), 200)
                      : mockResponse('', 404),
                ),
              ),
            ),
          },
        ),
      );

      // The first full event cannot be read: the game fails to load, with a TypeError that riverpod
      // never retries.
      await tester.pump(kFakeWebSocketConnectionLag);
      sendServerSocketMessages(tvSocketUri, ['{"t": "full", "d": []}']);
      await tester.pump();
      expect(getBoardPieces(tester), isEmpty);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      await loadGame(tester);
      // [onFocusRegained] writes the state built from the full event a frame later.
      await tester.pump();
      expect(find.text('Peter'), findsOneWidget);
      expect(getBoardPieces(tester).length, 32);
    });

    testWidgets('loads when the app went to the background and back while reloading', (
      tester,
    ) async {
      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: const TvScreen(channel: TvChannel.best, initialGame: (gameId, Side.white)),
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
              (_) => FakeHttpClientFactory(
                () => MockClient(
                  (r) => r.url.path == '/api/tv/channels'
                      ? mockResponse(_bestChannelJson(gameId, side: Side.white), 200)
                      : mockResponse('', 404),
                ),
              ),
            ),
          },
        ),
      );
      await loadGame(tester);
      expect(getBoardPieces(tester).length, 32);

      // The reload keeps the game on screen while it waits for the full event of its connection.
      sendServerSocketMessages(tvSocketUri, ['{"t": "resync"}']);
      await tester.pump();

      // The app goes to the background before the full event comes.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      await tester.pump(kFakeWebSocketConnectionLag);
      sendServerSocketMessages(tvSocketUri, [
        makeFullEvent(gameId, 'e4', whiteUserName: 'Peter', blackUserName: 'Steven'),
      ]);
      await tester.pump();
      await tester.pump();
      expect(boardHasPiece(tester, Square.e4, Piece.whitePawn), isTrue);
    });

    testWidgets('drops a build that the app coming back to the foreground replaced', (
      tester,
    ) async {
      final games = generateExportedGames(count: 1, username: 'nfchess13');
      final game = games[0];
      final user = LightUser(id: UserId.fromUserName('nfchess13'), name: 'NFChess13');
      final watchUri = watchSocketUri(game.id, game.youAre!);
      // Holds user TV in [initChat], which reads the database, after its full event came.
      final databaseGate = Completer<void>();
      var connections = 0;

      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: TvScreen(user: user, initialGame: (game.id, game.youAre!)),
          overrides: {
            databaseProvider: databaseProvider.overrideWith((ref) async {
              await databaseGate.future;
              final db = await openAppDatabase(databaseFactoryFfiNoIsolate, inMemoryDatabasePath);
              ref.onDispose(db.close);
              return db;
            }),
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
              (_) => FakeHttpClientFactory(
                () => MockClient(
                  (r) => r.url.path == '/api/user/nfchess13/current-game'
                      ? mockResponse(_currentGameJson(game), 200)
                      : mockResponse('', 404),
                ),
              ),
            ),
            webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith(
              (_) => FakeWebSocketChannelFactory((uri) {
                if (uri.path == watchUri.path) connections++;
                return createDefaultFakeWebSocketChannel(uri);
              }),
            ),
          },
        ),
      );
      await tester.pump(kFakeWebSocketConnectionLag);
      sendServerSocketMessages(watchUri, [
        makeFullEvent(game.id, '', whiteUserName: 'Peter', blackUserName: 'Steven'),
      ]);
      await tester.pump();
      expect(connections, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      // The build that replaced the first one gets the game as it is now.
      await tester.pump(kFakeWebSocketConnectionLag);
      sendServerSocketMessages(watchUri, [
        makeFullEvent(
          game.id,
          'e4',
          whiteUserName: 'Peter',
          blackUserName: 'Steven',
          socketVersion: 1,
        ),
      ]);
      await tester.pump();
      expect(connections, 2);

      databaseGate.complete();
      await tester.pump();
      await tester.pump();
      await tester.pump(kFakeWebSocketConnectionLag);
      expect(boardHasPiece(tester, Square.e4, Piece.whitePawn), isTrue);
      expect(connections, 2, reason: 'the replaced build must not reconnect the socket');
    });

    testWidgets('user TV advances when the watched player starts a new game', (tester) async {
      final user = LightUser(id: UserId.fromUserName('nfchess13'), name: 'NFChess13');
      final games = generateExportedGames(count: 2, username: 'nfchess13');
      Uri? userTvWatch;

      await tester.pumpWidget(
        await makeTestProviderScopeApp(
          tester,
          home: TvScreen(user: user, initialGame: (games[0].id, Side.white)),
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
              (_) => FakeHttpClientFactory(
                () => MockClient(
                  (r) => r.url.path == '/api/user/nfchess13/current-game'
                      ? mockResponse(_currentGameJson(games[1]), 200)
                      : mockResponse('', 404),
                ),
              ),
            ),
            webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith(
              (_) => FakeWebSocketChannelFactory((uri) {
                if (uri.queryParameters.containsKey('userTv')) {
                  userTvWatch = Uri(path: uri.path);
                }
                return createDefaultFakeWebSocketChannel(uri);
              }),
            ),
          },
        ),
      );
      // load first game, opponent is called "Black"
      await loadGame(tester, socketUri: watchSocketUri(games[0].id, Side.white), game: games[0]);
      expect(find.text('Black'), findsOneWidget);
      expect(
        userTvWatch,
        isNotNull,
        reason: 'The user TV socket should have been opened when loading the first game.',
      );
      // server sends a resync event, which should trigger a request to the current-game endpoint and load the new game
      sendServerSocketMessages(userTvWatch!, ['{"t": "resync"}']);
      await tester.pump();
      await tester.pump(kFakeWebSocketConnectionLag);
      await loadGame(
        tester,
        socketUri: watchSocketUri(games[1].id, games[1].youAre!),
        game: games[1],
      );
      // new game is loaded and opponent is called "White"
      expect(find.text('Black'), findsNothing);
      expect(find.text('White'), findsOneWidget);
    });

    testWidgets('app bar is not blank (Lichess TV)', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TvScreen(channel: TvChannel.best, initialGame: (gameId, Side.white)),
      );
      await tester.pumpWidget(app);
      await loadGame(tester);

      expect(find.widgetWithText(PlatformAppBar, 'Top games TV'), findsOneWidget);
      expect(find.widgetWithText(PlatformAppBar, '3+2 • Casual'), findsOneWidget);
    });

    testWidgets('app bar is not blank (User TV)', (tester) async {
      final user = LightUser(id: UserId.fromUserName('nfchess13'), name: 'NFChess13');
      final games = generateExportedGames(count: 1, username: 'nfchess13');

      final app = await makeTestProviderScopeApp(
        tester,
        home: TvScreen(user: user, initialGame: (games[0].id, Side.white)),
      );

      await tester.pumpWidget(app);
      await loadGame(tester, socketUri: watchSocketUri(games[0].id, Side.white), game: games[0]);

      expect(find.widgetWithText(PlatformAppBar, 'NFChess13'), findsOneWidget);
      expect(find.widgetWithText(PlatformAppBar, '3+2 • Casual'), findsOneWidget);
    });

    testWidgets('app bar is not blank (Tournament TV)', (tester) async {
      final user = LightUser(id: UserId.fromUserName('nfchess13'), name: 'NFChess13');
      final games = generateExportedGames(count: 1, username: 'nfchess13');

      final app = await makeTestProviderScopeApp(
        tester,
        home: TvScreen(user: user, initialGame: (games[0].id, Side.white)),
      );

      await tester.pumpWidget(app);
      await loadGame(
        tester,
        socketUri: watchSocketUri(games[0].id, Side.white),
        game: games[0],
        tournament: TournamentMeta(
          id: const TournamentId('asdf'),
          name: 'Awesome Tourney',
          clock: (at: DateTime(2025), timeLeft: const Duration(seconds: 60)),
          berserkable: true,
          ranks: (black: 1, white: 2),
        ),
      );
      expect(find.widgetWithText(PlatformAppBar, 'Awesome Tourney Arena'), findsOneWidget);
      expect(find.widgetWithText(PlatformAppBar, '3+2 • Casual'), findsOneWidget);
    });
  });
}

String _currentGameJson(ExportedGame game) {
  final white = game.white.user!;
  final black = game.black.user!;
  return '''
{"id":"${game.id.value}","rated":true,"source":"lobby","variant":"standard","speed":"blitz","perf":"blitz","createdAt":0,"lastMoveAt":0,"status":"started","players":{"white":{"user":{"name":"${white.name}","id":"${white.id}"},"rating":1500},"black":{"user":{"name":"${black.name}","id":"${black.id}"},"rating":1500}},"moves":"","clock":{"initial":120,"increment":3,"totalTime":160},"lastFen":"rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"}
''';
}

String _bestChannelJson(GameId id, {Side side = Side.black}) =>
    '{"best": {"color": "${side.name}", "gameId": "${id.value}", "rating": 2500, '
    '"user": {"id": "bob", "name": "Bob"}}}';
