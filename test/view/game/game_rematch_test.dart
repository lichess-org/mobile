import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_controller.dart';
import 'package:lichess_mobile/src/model/user/report_reason.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/view/game/game_body.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/view/user/report_user_screen.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../network/fake_http_client_factory.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

/// A finished game viewed as white, with configurable correspondence/real-time mode
/// and opponent `onGame` flag.
String finishedGameFullEvent({required bool opponentOnGame, bool isCorrespondence = true}) =>
    '''
{
  "t": "full",
  "d": {
    "game": {
      "id": "qVChCOTc",
      "variant": {"key": "standard", "name": "Standard", "short": "Std"},
      "speed": "${isCorrespondence ? 'correspondence' : 'blitz'}",
      "perf": "${isCorrespondence ? 'correspondence' : 'blitz'}",
      "rated": false,
      "source": "lobby",
      "status": {"id": 31, "name": "resign"},
      "winner": "white",
      "createdAt": 1685698678928,
      "pgn": "e4 e5"
    },
    ${isCorrespondence ? '' : '"clock": {"running": false, "initial": 180, "increment": 2, "white": 150, "black": 140},'}
    "white": {
      "user": {"name": "Homer", "id": "homer"},
      "rating": 1500,
      "onGame": true
    },
    "black": {
      "user": {"name": "Moe", "id": "moe"},
      "rating": 1500,
      "onGame": $opponentOnGame
    },
    "youAre": "white",
    "socket": 0
  }
}
''';

String rematchOfferEvent(String? side, {int version = 1}) => jsonEncode({
  'v': version,
  't': 'reload',
  'd': {'t': 'rematchOffer', 'd': side},
});

void main() {
  const testGameFullId = GameFullId('qVChCOTcHSeW');
  final testGameSocketUri = GameController.socketUri(testGameFullId);
  const rematchPath = '/challenge/rematch-of/qVChCOTc';

  testWidgets('reports the opponent with the public game URL from the finished game menu', (
    tester,
  ) async {
    http.Request? reportRequest;
    final app = await makeTestProviderScopeApp(
      tester,
      home: const GameScreen(source: ExistingGameSource(testGameFullId)),
      authUser: fakeAuthUser.copyWith(
        user: const LightUser(id: UserId('homer'), name: 'Homer'),
      ),
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(
            () => MockClient((request) {
              if (request.url.path == '/report') {
                reportRequest = request;
                return mockResponse('{"ok":true}', 200);
              }
              return mockResponse('', 404);
            }),
          );
        }),
      },
    );
    await tester.pumpWidget(app);
    await tester.pump(kFakeWebSocketConnectionLag);
    sendServerSocketMessages(testGameSocketUri, [finishedGameFullEvent(opponentOnGame: false)]);
    await tester.pump();
    await tester.pump(kGameEndDialogDelay);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    final report = find.text('Report opponent').hitTestable();
    expect(report, findsNothing);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu).hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(report);
    await tester.pumpAndSettle();
    expect(find.byType(ReportUserScreen), findsOneWidget);
    final description = find.byType(TextFormField);
    final publicUrl = lichessGameUri(testGameFullId.gameId);
    expect(tester.widget<TextFormField>(description).controller!.text, '$publicUrl\n\n');
    expect(reportRequest, isNull);

    await tester.tap(find.byType(DropdownButtonFormField<ReportReason>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stalling / Leaving Games').last);
    await tester.pumpAndSettle();
    const details = 'The opponent repeatedly ran down the clock.';
    await tester.enterText(description, '$publicUrl\n\n$details');
    final submit = find.text('Submit report');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(reportRequest!.bodyFields, {
      'username': 'moe',
      'reason': 'stall',
      'text': '$publicUrl\n\n$details',
    });
    expect(find.byType(ReportUserScreen), findsNothing);
    expect(find.byType(GameScreen), findsOneWidget);
  }, variant: kPlatformVariant);

  for (final scenario in ['live game', 'signed out', 'different account', 'anonymous opponent']) {
    testWidgets('omits the report action in the game menu for $scenario', (tester) async {
      final authUser = switch (scenario) {
        'signed out' => null,
        'different account' => fakeAuthUser,
        _ => fakeAuthUser.copyWith(
          user: const LightUser(id: UserId('homer'), name: 'Homer'),
        ),
      };
      final app = await makeTestProviderScopeApp(
        tester,
        home: const GameScreen(source: ExistingGameSource(testGameFullId)),
        authUser: authUser,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(() => MockClient((_) => mockResponse('', 404))),
          ),
        },
      );
      final finished = finishedGameFullEvent(opponentOnGame: false, isCorrespondence: false);
      final event = switch (scenario) {
        'live game' =>
          finished
              .replaceFirst('"id": 31, "name": "resign"', '"id": 20, "name": "started"')
              .replaceFirst('"winner": "white",', ''),
        'anonymous opponent' => finished.replaceFirst('"user": {"name": "Moe", "id": "moe"},', ''),
        _ => finished,
      };
      await tester.pumpWidget(app);
      await tester.pump(kFakeWebSocketConnectionLag);
      sendServerSocketMessages(testGameSocketUri, [event]);
      await tester.pump();
      await tester.pump(kGameEndDialogDelay);
      await tester.pumpAndSettle();
      if (scenario != 'live game') {
        tester.state<NavigatorState>(find.byType(Navigator).first).pop();
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byIcon(Icons.menu).hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Flip board'), findsOneWidget);
      expect(find.text('Report opponent'), findsNothing);
    });
  }

  /// Builds a [MockClient] that records every request path and returns
  /// [rematchStatus] for the rematch-of endpoint.
  ({MockClient client, List<String> requestedPaths}) makeRecordingClient({
    int rematchStatus = 200,
  }) {
    final requestedPaths = <String>[];
    final client = MockClient((request) async {
      requestedPaths.add('${request.method} ${request.url.path}');
      if (request.url.path == rematchPath) {
        return rematchStatus == 200
            ? http.Response('{"ok":true}', 200)
            : http.Response('{"error":"Sorry, couldn\'t create the rematch."}', rematchStatus);
      }
      return await mockResponse('', 404);
    });
    return (client: client, requestedPaths: requestedPaths);
  }

  /// Loads a finished game into a [GameScreen] and returns the recorded request paths list.
  Future<List<String>> pumpFinishedGame(
    WidgetTester tester, {
    required MockClient client,
    required List<String> requestedPaths,
    required bool opponentOnGame,
    bool isCorrespondence = true,
    WebSocketChannelFactory? webSocketChannelFactory,
  }) async {
    final app = await makeTestProviderScopeApp(
      tester,
      home: const GameScreen(source: ExistingGameSource(testGameFullId)),
      overrides: {
        lichessClientProvider: lichessClientProvider.overrideWith(
          (ref) => LichessClient(client, ref),
        ),
        if (webSocketChannelFactory != null)
          webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWithValue(
            webSocketChannelFactory,
          ),
      },
    );
    await tester.pumpWidget(app);
    await tester.pump(kFakeWebSocketConnectionLag);

    sendServerSocketMessages(testGameSocketUri, [
      finishedGameFullEvent(opponentOnGame: opponentOnGame, isCorrespondence: isCorrespondence),
    ]);
    await tester.pump();
    return requestedPaths;
  }

  /// Loads a finished game with socket recording and dismisses the auto-opened result dialog.
  Future<({List<String> sentSocket, List<String> requestedPaths})> pumpDismissedFinishedGame(
    WidgetTester tester, {
    bool isCorrespondence = false,
  }) async {
    final (:client, :requestedPaths) = makeRecordingClient();
    final sentSocket = <String>[];
    final factory = ListenableFakeWebSocketChannelFactory(createDefaultFakeWebSocketChannel);
    final sub = factory.outgoingMessages(testGameSocketUri).listen((msg) {
      sentSocket.add(msg.toString());
    });
    addTearDown(() {
      sub.cancel();
      factory.dispose();
    });

    await pumpFinishedGame(
      tester,
      client: client,
      requestedPaths: requestedPaths,
      opponentOnGame: true,
      isCorrespondence: isCorrespondence,
      webSocketChannelFactory: factory,
    );

    await tester.pump(kGameEndDialogDelay);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    return (sentSocket: sentSocket, requestedPaths: requestedPaths);
  }

  group('Correspondence rematch (offline opponent)', () {
    testWidgets('result dialog enables the rematch button and posts a challenge', (tester) async {
      final (:client, :requestedPaths) = makeRecordingClient();
      await pumpFinishedGame(
        tester,
        client: client,
        requestedPaths: requestedPaths,
        opponentOnGame: false,
      );

      // The result dialog is shown after kGameEndDialogDelay, then its buttons
      // activate after a further second.
      await tester.pump(kGameEndDialogDelay);
      await tester.pump(const Duration(seconds: 1));

      final rematchButton = find.widgetWithText(FilledButton, 'Rematch');
      expect(rematchButton, findsOneWidget);
      expect(
        tester.widget<FilledButton>(rematchButton).onPressed,
        isNotNull,
        reason: 'rematch must be enabled for a finished correspondence game vs an offline opponent',
      );

      await tester.tap(rematchButton);
      await tester.pump();

      expect(requestedPaths, contains('POST $rematchPath'));
    });

    testWidgets('result dialog shows an error snackbar when the challenge fails', (tester) async {
      final (:client, :requestedPaths) = makeRecordingClient(rematchStatus: 400);
      await pumpFinishedGame(
        tester,
        client: client,
        requestedPaths: requestedPaths,
        opponentOnGame: false,
      );

      await tester.pump(kGameEndDialogDelay);
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.widgetWithText(FilledButton, 'Rematch'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Could not send the rematch challenge'), findsOneWidget);
    });

    testWidgets('game menu posts a challenge and shows an error snackbar on failure', (
      tester,
    ) async {
      final (:client, :requestedPaths) = makeRecordingClient(rematchStatus: 400);
      await pumpFinishedGame(
        tester,
        client: client,
        requestedPaths: requestedPaths,
        opponentOnGame: false,
      );

      // Let the auto result dialog appear, then pop it to reach the bottom bar
      // menu underneath.
      await tester.pump(kGameEndDialogDelay);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      // Open the game menu (bottom sheet) and tap the rematch action.
      await tester.tap(find.widgetWithIcon(BottomBarButton, Icons.menu));
      await tester.pumpAndSettle();

      final rematchAction = find.text('Rematch');
      expect(rematchAction, findsOneWidget);

      await tester.tap(rematchAction);
      // The sheet is dismissed on tap; the snackbar must still render afterwards.
      await tester.pumpAndSettle();

      expect(requestedPaths, contains('POST $rematchPath'));
      expect(find.text('Could not send the rematch challenge'), findsOneWidget);
    });
  });

  group('Correspondence rematch (online opponent)', () {
    testWidgets('rematch uses the socket path and does not post a challenge', (tester) async {
      final (:client, :requestedPaths) = makeRecordingClient();
      await pumpFinishedGame(
        tester,
        client: client,
        requestedPaths: requestedPaths,
        opponentOnGame: true,
      );

      await tester.pump(kGameEndDialogDelay);
      await tester.pump(const Duration(seconds: 1));

      final rematchButton = find.widgetWithText(FilledButton, 'Rematch');
      expect(tester.widget<FilledButton>(rematchButton).onPressed, isNotNull);

      await tester.tap(rematchButton);
      await tester.pump();

      // The online-opponent path goes over the websocket, never the HTTP endpoint.
      expect(requestedPaths, isNot(contains('POST $rematchPath')));
    });
  });

  group('Incoming rematch offer in game menu', () {
    testWidgets('shows Accept and Decline rematch and sends rematch-yes on accept', (tester) async {
      final (:sentSocket, requestedPaths: _) = await pumpDismissedFinishedGame(tester);

      sendServerSocketMessages(testGameSocketUri, [rematchOfferEvent('black')]);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithIcon(BottomBarButton, Icons.menu));
      await tester.pumpAndSettle();

      expect(find.text('Accept rematch'), findsOneWidget);
      expect(find.text('Decline rematch'), findsOneWidget);
      expect(find.text('Rematch'), findsNothing);

      await tester.tap(find.text('Accept rematch'));
      await tester.pumpAndSettle();

      expect(sentSocket.any((m) => m.contains('rematch-yes')), isTrue);
    }, variant: kPlatformVariant);

    testWidgets('sends rematch-no on decline', (tester) async {
      final (:sentSocket, requestedPaths: _) = await pumpDismissedFinishedGame(tester);

      sendServerSocketMessages(testGameSocketUri, [rematchOfferEvent('black')]);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithIcon(BottomBarButton, Icons.menu));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Decline rematch'));
      await tester.pumpAndSettle();

      expect(sentSocket.any((m) => m.contains('rematch-no')), isTrue);
    }, variant: kPlatformVariant);

    testWidgets(
      'correspondence game accepts pending rematch via socket even after opponent leaves',
      (tester) async {
        final (:sentSocket, :requestedPaths) = await pumpDismissedFinishedGame(
          tester,
          isCorrespondence: true,
        );

        sendServerSocketMessages(testGameSocketUri, [
          rematchOfferEvent('black'),
          jsonEncode({
            't': 'crowd',
            'd': {'white': true, 'black': false},
          }),
        ]);
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithIcon(BottomBarButton, Icons.menu));
        await tester.pumpAndSettle();

        expect(find.text('Accept rematch'), findsOneWidget);
        await tester.tap(find.text('Accept rematch'));
        await tester.pumpAndSettle();

        expect(sentSocket.any((m) => m.contains('rematch-yes')), isTrue);
        expect(requestedPaths, isNot(contains('POST $rematchPath')));
      },
      variant: kPlatformVariant,
    );
  });

  group('Incoming rematch offer in bottom bar', () {
    testWidgets(
      'highlights Show result on incoming offer, clears on cancel, and opens Accept/Decline dialog',
      (tester) async {
        final (:sentSocket, requestedPaths: _) = await pumpDismissedFinishedGame(tester);

        final showResultFinder = find.widgetWithIcon(BottomBarButton, Icons.info_outline);
        expect(tester.widget<BottomBarButton>(showResultFinder).highlighted, isFalse);

        sendServerSocketMessages(testGameSocketUri, [rematchOfferEvent('black', version: 1)]);
        await tester.pumpAndSettle();
        expect(tester.widget<BottomBarButton>(showResultFinder).highlighted, isTrue);

        sendServerSocketMessages(testGameSocketUri, [rematchOfferEvent(null, version: 2)]);
        await tester.pumpAndSettle();
        expect(tester.widget<BottomBarButton>(showResultFinder).highlighted, isFalse);

        sendServerSocketMessages(testGameSocketUri, [rematchOfferEvent('black', version: 3)]);
        await tester.pumpAndSettle();
        expect(tester.widget<BottomBarButton>(showResultFinder).highlighted, isTrue);

        await tester.tap(showResultFinder);
        await tester.pumpAndSettle();

        expect(find.text('Your opponent wants to play a new game with you'), findsOneWidget);
        await tester.tap(find.byTooltip('Accept'));
        await tester.pump();

        expect(sentSocket.any((m) => m.contains('rematch-yes')), isTrue);
      },
      variant: kPlatformVariant,
    );
  });
}
