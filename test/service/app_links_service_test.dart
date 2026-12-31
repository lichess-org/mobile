import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/account/account_repository.dart';
import 'package:lichess_mobile/src/model/account/ongoing_game.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/challenge/challenge.dart';
import 'package:lichess_mobile/src/model/challenge/challenge_repository.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/game.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_repository.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/practice/practice_repository.dart';
import 'package:lichess_mobile/src/model/practice/practice_structure.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_angle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/model/tv/tv_channel.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/model/user/user_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/app_links_service.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';
import 'package:lichess_mobile/src/view/board_editor/board_editor_screen.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_game_screen.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_player_results_screen.dart';
import 'package:lichess_mobile/src/view/broadcast/broadcast_round_screen.dart';
import 'package:lichess_mobile/src/view/game/game_body.dart';
import 'package:lichess_mobile/src/view/game/game_loading_board.dart';
import 'package:lichess_mobile/src/view/game/game_screen.dart';
import 'package:lichess_mobile/src/view/game/game_screen_providers.dart';
import 'package:lichess_mobile/src/view/practice/practice_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_screen.dart';
import 'package:lichess_mobile/src/view/study/study_screen.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_screen.dart';
import 'package:lichess_mobile/src/view/user/user_screen.dart';
import 'package:lichess_mobile/src/view/watch/tv_screen.dart';
import 'package:lichess_mobile/src/widgets/rich_link_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../example_data.dart';
import '../model/auth/fake_auth_storage.dart';
import '../model/game/game_socket_example_data.dart';
import '../model/puzzle/mock_server_responses.dart';
import '../network/fake_http_client_factory.dart';
import '../network/fake_websocket_channel.dart';
import '../test_provider_scope.dart';

// Mock response for a cached widget puzzle with a different id than the daily.
// Built from the daily mock data to share the same valid game/pgn structure.
final _mockStalePuzzleJson = mockDailyPuzzleResponse.trim().replaceFirst(
  '"id":"0XqV2"',
  '"id":"stale1"',
);

class MockAppLinks() extends Mock implements AppLinks;

class MockGameRepository() extends Mock implements GameRepository;

class MockChallengeRepository() extends Mock implements ChallengeRepository;

class MockUserRepository() extends Mock implements UserRepository;

class MockAccountRepository() extends Mock implements AccountRepository;

class const _DailyPuzzleLinkTestWidget({final String? puzzleId}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async {
        await ref.read(appLinksServiceProvider).handleDailyPuzzleLink(context, puzzleId);
      },
      child: const Text('test daily link'),
    );
  }
}

class const _TestWidget({required final Uri uri}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async {
        await ref.read(appLinksServiceProvider).start();
        await ref.read(appLinksServiceProvider).handleAppLink(context, uri);
      },
      child: const Text('test link'),
    );
  }
}

/// Starts the [AppLinksService] when mounted, as the real app does at launch.
class const _ColdStartLauncher() extends ConsumerStatefulWidget {
  @override
  ConsumerState<_ColdStartLauncher> createState() => _ColdStartLauncherState();
}

class _ColdStartLauncherState() extends ConsumerState<_ColdStartLauncher> {
  @override
  void initState() {
    super.initState();
    ref.read(appLinksServiceProvider).start();
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: SizedBox.shrink());
}

Future<void> triggerAppLink(
  WidgetTester tester,
  Uri appLinkUri, {
  Map<ProviderOrFamily, Override>? overrides,
  AuthUser? authUser,
  Map<String, Object>? defaultPreferences,
}) async {
  final app = await makeTestProviderScopeApp(
    tester,
    overrides: overrides,
    authUser: authUser,
    defaultPreferences: defaultPreferences,
    home: Scaffold(body: _TestWidget(uri: appLinkUri)),
  );
  await tester.pumpWidget(app);
  await tester.tap(find.text('test link'));
}

Future<void> triggerDailyPuzzleLink(
  WidgetTester tester,
  String? puzzleId, {
  Map<ProviderOrFamily, Override>? overrides,
}) async {
  final app = await makeTestProviderScopeApp(
    tester,
    overrides: overrides,
    home: _DailyPuzzleLinkTestWidget(puzzleId: puzzleId),
  );
  await tester.pumpWidget(app);
  await tester.tap(find.text('test daily link'));
}

class const _LinkifyTestWidget({required final String url}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async {
        await ref.read(appLinksServiceProvider).onLinkifyOpen(context, UrlElement(url));
      },
      child: const Text('test linkify'),
    );
  }
}

Future<void> triggerLinkifyOpen(WidgetTester tester, String url) async {
  final app = await makeTestProviderScopeApp(
    tester,
    home: Scaffold(body: _LinkifyTestWidget(url: url)),
  );
  await tester.pumpWidget(app);
  await tester.tap(find.text('test linkify'));
}

/// Records the URLs passed to `launchUrl` during the test.
List<String> recordLaunchedUrls(WidgetTester tester) {
  const channel = MethodChannel('plugins.flutter.io/url_launcher');
  final urls = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
    if (call.method == 'launch') {
      urls.add((call.arguments as Map<Object?, Object?>)['url']! as String);
    }
    return true;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
  return urls;
}

/// Serves [response] for the challenge `abcdefgh`, and 404 for anything else, recording in
/// [requests] each request for that challenge or its game.
Override challengeHttpOverride(
  http.Response response,
  List<Uri> requests, {
  http.Response? acceptResponse,
}) {
  return httpClientFactoryProvider.overrideWith(
    (_) => FakeHttpClientFactory(
      () => MockClient((request) async {
        if (request.url.path.contains('abcdefgh')) requests.add(request.url);
        if (request.url.path == '/api/challenge/abcdefgh/accept' && acceptResponse != null) {
          return acceptResponse;
        }
        return request.url.path.startsWith('/api/challenge/abcdefgh/')
            ? response
            : http.Response('', 404);
      }),
    ),
  );
}

http.Response challengeResponse({
  required String status,
  required String direction,
  String? fullId,
  bool directed = false,
  String color = 'white',
}) => http.Response('''
      {
        "id": "abcdefgh",
        "status": "$status",
        ${directed ? '"destUser": {"id": "second", "name": "Second"},' : ''}
        ${fullId != null ? '"fullId": "$fullId",' : ''}
        "challenger": {"id": "thibault", "name": "Thibault", "rating": 3000},
        "variant": {"key": "standard"},
        "rated": false,
        "speed": "blitz",
        "timeControl": {"type": "clock", "limit": 300, "increment": 0},
        "color": "$color",
        "direction": "$direction"
      }
      ''', 200);

void main() {
  group('handleDailyPuzzleLink', () {
    // Builds an httpClientFactoryProvider override whose mock client routes
    // puzzle API endpoints to controlled responses.
    Override puzzleHttpOverride({bool failStaleFetch = false}) {
      return httpClientFactoryProvider.overrideWith((ref) {
        return FakeHttpClientFactory(
          () => MockClient((request) async {
            if (request.url.path == '/api/puzzle/daily') {
              return http.Response(mockDailyPuzzleResponse.trim(), 200);
            }
            if (request.url.path == '/api/puzzle/stale1') {
              if (failStaleFetch) return http.Response('Server error', 500);
              return http.Response(_mockStalePuzzleJson, 200);
            }
            return http.Response('', 200);
          }),
        );
      });
    }

    testWidgets("no puzzle id: opens today's daily puzzle", (tester) async {
      await triggerDailyPuzzleLink(
        tester,
        null,
        overrides: {httpClientFactoryProvider: puzzleHttpOverride()},
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget(find.byType(PuzzleScreen)),
        isA<PuzzleScreen>()
            .having((s) => s.puzzle?.puzzle.id, 'puzzle id', const PuzzleId('0XqV2'))
            .having((s) => s.puzzle?.isDailyPuzzle, 'is daily', true),
      );
    });

    testWidgets('puzzle id matches daily: opens daily puzzle without extra fetch', (tester) async {
      // PuzzleRepository.fetch() does not set isDailyPuzzle, so if puzzleProvider
      // were called (wrongly) the assertion on isDailyPuzzle: true would fail.
      await triggerDailyPuzzleLink(
        tester,
        '0XqV2', // same id as the daily puzzle
        overrides: {httpClientFactoryProvider: puzzleHttpOverride()},
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget(find.byType(PuzzleScreen)),
        isA<PuzzleScreen>()
            .having((s) => s.puzzle?.puzzle.id, 'puzzle id', const PuzzleId('0XqV2'))
            .having((s) => s.puzzle?.isDailyPuzzle, 'is daily', true),
      );
    });

    testWidgets('puzzle id differs from daily: opens specific puzzle not flagged as daily', (
      tester,
    ) async {
      await triggerDailyPuzzleLink(
        tester,
        'stale1',
        overrides: {httpClientFactoryProvider: puzzleHttpOverride()},
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget(find.byType(PuzzleScreen)),
        isA<PuzzleScreen>()
            .having((s) => s.puzzle?.puzzle.id, 'puzzle id', const PuzzleId('stale1'))
            .having((s) => s.puzzle?.isDailyPuzzle, 'is daily', isNot(true)),
      );
    });

    testWidgets('puzzle id differs from daily and fetch fails: falls back to daily puzzle', (
      tester,
    ) async {
      await triggerDailyPuzzleLink(
        tester,
        'stale1',
        overrides: {httpClientFactoryProvider: puzzleHttpOverride(failStaleFetch: true)},
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget(find.byType(PuzzleScreen)),
        isA<PuzzleScreen>()
            .having((s) => s.puzzle?.puzzle.id, 'puzzle id', const PuzzleId('0XqV2'))
            .having((s) => s.puzzle?.isDailyPuzzle, 'is daily', true),
      );
    });

    testWidgets('replaces existing PuzzleScreen instead of stacking a duplicate', (tester) async {
      AppLinksService? capturedService;
      BuildContext? capturedContext;

      final app = await makeTestProviderScopeApp(
        tester,
        overrides: {httpClientFactoryProvider: puzzleHttpOverride()},
        home: Consumer(
          builder: (context, ref, _) {
            capturedService = ref.read(appLinksServiceProvider);
            capturedContext = context;
            return ElevatedButton(
              onPressed: () async {
                await ref.read(appLinksServiceProvider).handleDailyPuzzleLink(context, null);
              },
              child: const Text('go to puzzle'),
            );
          },
        ),
      );
      await tester.pumpWidget(app);

      // First tap: pushes PuzzleScreen.
      await tester.tap(find.text('go to puzzle'));
      await tester.pumpAndSettle();
      expect(find.byType(PuzzleScreen), findsOneWidget);

      // Second call from the home context (still mounted below PuzzleScreen):
      // should replace rather than push. Fire-and-forget: the push future only
      // resolves when the route is popped, so we drive it via pumpAndSettle.
      unawaited(capturedService!.handleDailyPuzzleLink(capturedContext!, null));
      await tester.pumpAndSettle();

      // Pressing back must return to the home widget — no extra PuzzleScreen in the stack.
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('go to puzzle'), findsOneWidget);
      expect(find.byType(PuzzleScreen), findsNothing);
    });
  });

  group('resolveAppLinkUri', () {
    testWidgets('Nothing happens for an empty path', (WidgetTester tester) async {
      final uri = Uri.parse('https://lichess.org/');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle(); // Wait for any navigation to complete
      expect(find.text('test link'), findsOneWidget); // Still on the same screen
    });

    testWidgets('resolves /study/{id} to StudyScreen route', (WidgetTester tester) async {
      final uri = Uri.parse('https://lichess.org/study/p9uY0321');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle(); // Wait study screen to load
      expect(
        tester.widget(find.byType(StudyScreen)),
        isA<StudyScreen>()
            .having((s) => s.options.id, 'id', 'p9uY0321')
            .having((s) => s.options.initialChapter, 'initialChapter', isNull),
      );
    });

    testWidgets('resolves /study/{id}/{chapter} to StudyScreen route with initial chapter', (
      WidgetTester tester,
    ) async {
      final uri = Uri.parse('https://lichess.org/study/p9uY0321/abcd1234');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle(); // Wait study screen to load
      expect(
        tester.widget(find.byType(StudyScreen)),
        isA<StudyScreen>()
            .having((s) => s.options.id, 'id', 'p9uY0321')
            .having((s) => s.options.initialChapter, 'initialChapter', 'abcd1234'),
      );
    });

    testWidgets('resolves /training/{id} to PuzzleScreen route', (WidgetTester tester) async {
      final uri = Uri.parse('https://lichess.org/training/61044');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle(); // Wait puzzle screen to load
      expect(
        tester.widget(find.byType(PuzzleScreen)),
        isA<PuzzleScreen>()
            .having((s) => s.puzzleId, 'id', '61044')
            .having((s) => s.openCasual, 'openCasual', true),
      );
    });

    testWidgets('resolves bare /training to PuzzleScreen with the mix angle', (
      WidgetTester tester,
    ) async {
      final uri = Uri.parse('https://lichess.org/training');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle(); // Wait puzzle screen to load
      expect(
        tester.widget(find.byType(PuzzleScreen)),
        isA<PuzzleScreen>()
            .having((s) => s.puzzleId, 'id', isNull)
            .having((s) => s.angle, 'angle', const PuzzleTheme(PuzzleThemeKey.mix)),
      );
    });

    testWidgets('resolves /practice to PracticeScreen route', (WidgetTester tester) async {
      final uri = Uri.parse('https://lichess.org/practice');
      await triggerAppLink(
        tester,
        uri,
        overrides: {
          // The asset is parsed in an isolate, which pumpAndSettle cannot wait for.
          practiceStructureProvider: practiceStructureProvider.overrideWith(
            (ref) => PracticeStructure.fromJson(const {'sections': <dynamic>[]}),
          ),
        },
      );
      await tester.pumpAndSettle(); // Wait practice screen to load
      expect(find.byType(PracticeScreen), findsOneWidget);
    });

    testWidgets('resolves /analysis to a standalone AnalysisScreen', (WidgetTester tester) async {
      final uri = Uri.parse('https://lichess.org/analysis');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle(); // Wait analysis screen to load
      expect(
        tester.widget(find.byType(AnalysisScreen)),
        isA<AnalysisScreen>().having(
          (s) => s.options,
          'options',
          const AnalysisOptions.standalone(variant: Variant.standard),
        ),
      );
    });

    testWidgets('does not take /analysis/white for the analysis board', (
      WidgetTester tester,
    ) async {
      final uri = Uri.parse('https://lichess.org/analysis/white');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();
      expect(find.byType(AnalysisScreen), findsNothing);
    });

    testWidgets('resolves bare /editor to BoardEditorScreen with default position', (
      WidgetTester tester,
    ) async {
      final uri = Uri.parse('https://lichess.org/editor');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();
      expect(
        tester.widget(find.byType(BoardEditorScreen)),
        isA<BoardEditorScreen>()
            .having((s) => s.params?.initialFen, 'initialFen', isNull)
            .having((s) => s.params?.initialOrientation, 'orientation', Side.white),
      );
    });

    testWidgets('resolves trailing-slash /editor/ to BoardEditorScreen with default position', (
      WidgetTester tester,
    ) async {
      // /editor/ parses to an empty trailing path segment, so the reconstructed FEN is
      // empty: it must fall back to the default position rather than fail validation.
      final uri = Uri.parse('https://lichess.org/editor/?color=black');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();
      expect(find.textContaining('Invalid FEN'), findsNothing);
      expect(
        tester.widget(find.byType(BoardEditorScreen)),
        isA<BoardEditorScreen>()
            .having((s) => s.params?.initialFen, 'initialFen', isNull)
            .having((s) => s.params?.initialOrientation, 'orientation', Side.black),
      );
    });

    testWidgets('resolves /editor/{fen} reconstructing the FEN from path segments', (
      WidgetTester tester,
    ) async {
      // Ranks are split by '/' and metadata spaces are encoded as '_'.
      final uri = Uri.parse(
        'https://lichess.org/editor/rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR_w_KQkq_-_0_1',
      );
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();
      expect(
        tester.widget(find.byType(BoardEditorScreen)),
        isA<BoardEditorScreen>()
            .having(
              (s) => s.params?.initialFen,
              'initialFen',
              'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 1',
            )
            .having((s) => s.params?.initialOrientation, 'orientation', Side.white),
      );
    });

    testWidgets('resolves /editor/{fen}?color=black with black orientation', (
      WidgetTester tester,
    ) async {
      final uri = Uri.parse(
        'https://lichess.org/editor/rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR_w_KQkq_-_0_1?color=black',
      );
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();
      expect(
        tester.widget(find.byType(BoardEditorScreen)),
        isA<BoardEditorScreen>().having(
          (s) => s.params?.initialOrientation,
          'orientation',
          Side.black,
        ),
      );
    });

    testWidgets(
      'shows error snackbar but still opens editor with default position for invalid FEN',
      (WidgetTester tester) async {
        final uri = Uri.parse('https://lichess.org/editor/not-a-valid-fen');
        await triggerAppLink(tester, uri);
        await tester.pumpAndSettle();
        expect(find.textContaining('Invalid FEN'), findsOneWidget);
        expect(
          tester.widget(find.byType(BoardEditorScreen)),
          isA<BoardEditorScreen>().having((s) => s.params?.initialFen, 'initialFen', isNull),
        );
      },
    );

    testWidgets('resolves /tournament/{id} to TournamentScreen route', (WidgetTester tester) async {
      final uri = Uri.parse('https://lichess.org/tournament/61044');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle(); // Wait tournament screen to load
      expect(
        tester.widget(find.byType(TournamentScreen)),
        isA<TournamentScreen>()
            .having((s) => s.id, 'id', '61044')
            .having((s) => s.initialPlayerId, 'initialPlayerId', isNull),
      );
    });

    testWidgets(
      'resolves /tournament/{id}?player={name} to TournamentScreen with initialPlayerId',
      (WidgetTester tester) async {
        final uri = Uri.parse('https://lichess.org/tournament/spring26?player=realcyberbird');
        await triggerAppLink(tester, uri);
        await tester.pumpAndSettle();
        expect(
          tester.widget(find.byType(TournamentScreen)),
          isA<TournamentScreen>()
              .having((s) => s.id, 'id', 'spring26')
              .having((s) => s.initialPlayerId, 'initialPlayerId', const UserId('realcyberbird')),
        );
      },
    );

    testWidgets('resolves /broadcast/.../{roundId}#players to players tab', (
      WidgetTester tester,
    ) async {
      final uri = Uri.parse(
        'https://lichess.org/broadcast/grenke-chess-festival-2026--freestyle-open-a/round-3/ioIYmuar#players',
      );
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();

      expect(
        tester.widget(find.byType(BroadcastRoundScreenLoading)),
        isA<BroadcastRoundScreenLoading>()
            .having((s) => s.roundId, 'id', 'ioIYmuar')
            .having((s) => s.initialTab, 'initialTab', BroadcastRoundTab.players),
      );
    });

    testWidgets('resolves /broadcast/.../{roundId}#players/{playerId} to player results screen', (
      WidgetTester tester,
    ) async {
      final uri = Uri.parse(
        'https://lichess.org/broadcast/grenke-chess-festival-2026--freestyle-open-a/round-3/ioIYmuar#players/250511',
      );
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();

      // Top of stack: player results screen
      expect(
        tester.widget(find.byType(BroadcastPlayerResultsScreenLoading)),
        isA<BroadcastPlayerResultsScreenLoading>()
            .having((s) => s.roundId, 'id', 'ioIYmuar')
            .having((s) => s.playerId, 'id', '250511'),
      );

      // Back navigates to the round screen on the players tab
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(
        tester.widget(find.byType(BroadcastRoundScreenLoading)),
        isA<BroadcastRoundScreenLoading>()
            .having((s) => s.roundId, 'id', 'ioIYmuar')
            .having((s) => s.initialTab, 'initialTab', BroadcastRoundTab.players),
      );
    });

    testWidgets(
      'resolves /broadcast/.../{roundId}#players/{playerId} with percent-encoded non-FIDE playerId',
      (WidgetTester tester) async {
        // Players without a FIDE ID use their name as playerId in the URL fragment
        final uri = Uri.parse(
          'https://lichess.org/broadcast/tcec-s29-leagues--superfinal/match/RSIGxDYD#players/Stockfish%20dev-20260318-d173a065',
        );
        await triggerAppLink(tester, uri);
        await tester.pumpAndSettle();

        expect(
          tester.widget(find.byType(BroadcastPlayerResultsScreenLoading)),
          isA<BroadcastPlayerResultsScreenLoading>()
              .having((s) => s.roundId, 'id', 'RSIGxDYD')
              .having((s) => s.playerId, 'id', 'Stockfish dev-20260318-d173a065'),
        );

        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(
          tester.widget(find.byType(BroadcastRoundScreenLoading)),
          isA<BroadcastRoundScreenLoading>()
              .having((s) => s.roundId, 'id', 'RSIGxDYD')
              .having((s) => s.initialTab, 'initialTab', BroadcastRoundTab.players),
        );
      },
    );

    testWidgets('resolves /broadcast/.../{roundId}/{gameId} to two routes (stacking)', (
      WidgetTester tester,
    ) async {
      // Broadcast URLs have many segments: /broadcast/slug/name/roundId/gameId
      final uri = Uri.parse(
        'https://lichess.org/broadcast/candidates-2024/round-1/abcde123/zxcvb456',
      );
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle(); // Wait for navigation to complete

      expect(
        tester.widget(find.byType(BroadcastGameScreen)),
        isA<BroadcastGameScreen>().having((s) => s.gameId, 'id', 'zxcvb456'),
      );

      await tester.pageBack(); // Should have pushed round screen first, game screen on top of it
      await tester.pumpAndSettle(); // Wait for navigation to complete

      expect(
        tester.widget(find.byType(BroadcastRoundScreenLoading)),
        isA<BroadcastRoundScreenLoading>().having((s) => s.roundId, 'id', 'abcde123'),
      );
    });

    final finishedGame = generateExportedGames(count: 1).first.copyWith(status: GameStatus.draw);

    testWidgets('resolves /game/gameid link for finished game', (WidgetTester tester) async {
      // lichess.org/game/gameid -> Opens analysis at the first move
      final uri = Uri.parse('https://lichess.org/game/${finishedGame.id.value}');
      final mockGameRepository = MockGameRepository();
      when(() => mockGameRepository.getGame(finishedGame.id)).thenAnswer((_) async => finishedGame);

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait analysis screen to load

      expect(
        tester.widget(find.byType(AnalysisScreen)),
        isA<AnalysisScreen>()
            .having((s) => s.options.gameId, 'id', finishedGame.id.value)
            .having((s) => s.options.initialMoveCursor, 'move number', 0),
      );
    });

    testWidgets('opens the finished game from an expired challenge link', (
      WidgetTester tester,
    ) async {
      final uri = Uri.parse('https://lichess.org/challenge/${finishedGame.id.value}?color=black');
      final mockGameRepository = MockGameRepository();
      when(() => mockGameRepository.getGame(finishedGame.id)).thenAnswer((_) async => finishedGame);

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (_) => FakeHttpClientFactory(() => MockClient((_) async => http.Response('', 404))),
          ),
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<AnalysisScreen>(find.byType(AnalysisScreen)).options,
        isA<ArchivedGame>()
            .having((options) => options.gameId, 'game ID', finishedGame.id)
            .having((options) => options.orientation, 'orientation', Side.black),
      );
    });

    testWidgets('resolves /game/gameid link for finished game with ply fragment', (
      WidgetTester tester,
    ) async {
      // lichess.org/game/gameid#20 -> Opens analysis at move 20
      final uri = Uri.parse('https://lichess.org/game/${finishedGame.id.value}#20');
      final mockGameRepository = MockGameRepository();
      when(() => mockGameRepository.getGame(finishedGame.id)).thenAnswer((_) async => finishedGame);

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait for analysis screen to load

      expect(
        tester.widget(find.byType(AnalysisScreen)),
        isA<AnalysisScreen>()
            .having((s) => s.options.gameId, 'id', finishedGame.id.value)
            .having((s) => s.options.initialMoveCursor, 'move number', 20),
      );
    });

    testWidgets('resolves /game/gameid/black finished game link', (WidgetTester tester) async {
      final uri = Uri.parse('https://lichess.org/game/${finishedGame.id.value}/black');
      final mockGameRepository = MockGameRepository();
      when(() => mockGameRepository.getGame(finishedGame.id)).thenAnswer((_) async => finishedGame);

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait for analysis screen to load

      expect(
        tester.widget(find.byType(AnalysisScreen)),
        isA<AnalysisScreen>()
            .having((s) => s.options.gameId, 'id', finishedGame.id.value)
            .having((s) => s.options.orientation, 'player color', Side.black),
      );
    });

    testWidgets('resolves legacy /gameid link for finished game with ply fragment', (
      WidgetTester tester,
    ) async {
      // lichess.org/gameid#20 -> Opens analysis at move 20
      final uri = Uri.parse('https://lichess.org/${finishedGame.id.value}#20');
      final mockGameRepository = MockGameRepository();
      when(() => mockGameRepository.getGame(finishedGame.id)).thenAnswer((_) async => finishedGame);

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait for analysis screen to load

      expect(
        tester.widget(find.byType(AnalysisScreen)),
        isA<AnalysisScreen>()
            .having((s) => s.options.gameId, 'id', finishedGame.id.value)
            .having((s) => s.options.initialMoveCursor, 'move number', 20)
            .having((s) => s.options.orientation, 'player color', Side.white),
      );
    });

    testWidgets('resolves legacy /gameid/black finished game link', (WidgetTester tester) async {
      final uri = Uri.parse('https://lichess.org/${finishedGame.id.value}/black');
      final mockGameRepository = MockGameRepository();
      when(() => mockGameRepository.getGame(finishedGame.id)).thenAnswer((_) async => finishedGame);

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait for analysis screen to load

      expect(
        tester.widget(find.byType(AnalysisScreen)),
        isA<AnalysisScreen>()
            .having((s) => s.options.gameId, 'id', finishedGame.id.value)
            .having((s) => s.options.orientation, 'player color', Side.black),
      );
    });

    testWidgets('does not take /training/{color} for a legacy game link', (
      WidgetTester tester,
    ) async {
      // "training" is a valid game id, and "white" a valid puzzle id
      final uri = Uri.parse('https://lichess.org/training/white');
      final mockGameRepository = MockGameRepository();

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait for puzzle screen to load

      expect(
        tester.widget(find.byType(PuzzleScreen)),
        isA<PuzzleScreen>().having((s) => s.puzzleId, 'id', 'white'),
      );
      verifyNever(() => mockGameRepository.getGame(const GameId('training')));
    });

    testWidgets('does not take a path that is not 8 characters for a legacy game link', (
      WidgetTester tester,
    ) async {
      final uri = Uri.parse('https://lichess.org/blog');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();

      expect(find.text('test link'), findsOneWidget); // Still on the same screen
      expect(tester.takeException(), isNull);
    });

    testWidgets('resolves /game/gameid link for imported game to analysis', (
      WidgetTester tester,
    ) async {
      final mockGameRepository = MockGameRepository();
      final importedGame = generateExportedGames(count: 1).first.copyWith(
        status: GameStatus.started,
        source: GameSource.import,
        black: const Player(),
        white: const Player(),
      );
      when(() => mockGameRepository.getGame(importedGame.id)).thenAnswer((_) async => importedGame);

      final uri = Uri.parse('https://lichess.org/game/${importedGame.id.value}');

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget(find.byType(AnalysisScreen)),
        isA<AnalysisScreen>().having((s) => s.options.gameId, 'id', importedGame.id.value),
      );
      expect(find.byType(TvScreen), findsNothing);
    });

    testWidgets('resolves /game/gameid link for ongoing game', (WidgetTester tester) async {
      final mockGameRepository = MockGameRepository();
      final ongoingGame = generateExportedGames(count: 1).first.copyWith(
        status: GameStatus.started,
        black: const Player(
          user: LightUser(id: UserId('blackId'), name: 'Black'),
        ),
        white: const Player(
          user: LightUser(id: UserId('whiteId'), name: 'White'),
        ),
      );
      when(() => mockGameRepository.getGame(ongoingGame.id)).thenAnswer((_) async => ongoingGame);

      final uri = Uri.parse('https://lichess.org/game/${ongoingGame.id.value}');

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
        },
      );

      // First frame mounts the game controller (which opens the game socket),
      // the lag pump lets it connect before the server sends the full event.
      await tester.pump();
      await tester.pump(kFakeWebSocketConnectionLag);

      sendServerSocketMessages(Uri(path: '/watch/${ongoingGame.id.value}/white/v6'), [
        makeFullEvent(
          ongoingGame.id,
          '',
          whiteUserName: ongoingGame.white.user!.name,
          blackUserName: ongoingGame.black.user!.name,
        ),
      ]);
      await tester.pump(); // Process socket message

      await tester.pumpAndSettle(); // Wait for TV screen to load

      expect(
        tester.widget(find.byType(TvScreen)),
        isA<TvScreen>().having((s) => s.initialGame?.$1, 'id', ongoingGame.id),
      );
    });

    testWidgets('resolves /game/gameid link to GameScreen for ongoing game when user is playing', (
      WidgetTester tester,
    ) async {
      final mockGameRepository = MockGameRepository();
      final mockAccountRepository = MockAccountRepository();
      const gameFullId = GameFullId('game0000aaaa');
      final ongoingGame = generateExportedGames(count: 1).first.copyWith(
        status: GameStatus.started,
        white: Player(
          user: LightUser(id: fakeAuthUser.user.id, name: fakeAuthUser.user.name),
        ),
        black: const Player(
          user: LightUser(id: UserId('opponent'), name: 'Opponent'),
        ),
      );
      when(() => mockGameRepository.getGame(ongoingGame.id)).thenAnswer((_) async => ongoingGame);
      when(() => mockAccountRepository.getOngoingGames(nb: 50)).thenAnswer(
        (_) async => [
          OngoingGame(
            id: ongoingGame.id,
            fullId: gameFullId,
            orientation: Side.white,
            fen: kInitialFEN,
            perf: Perf.blitz,
            speed: Speed.blitz,
            variant: Variant.standard,
            isMyTurn: true,
          ),
        ].lock,
      );

      final uri = Uri.parse('https://lichess.org/game/${ongoingGame.id.value}');

      await triggerAppLink(
        tester,
        uri,
        authUser: fakeAuthUser,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
          accountRepositoryProvider: accountRepositoryProvider.overrideWith(
            (_) => mockAccountRepository,
          ),
        },
      );

      await tester.pump();
      await tester.pump(kFakeWebSocketConnectionLag);

      sendServerSocketMessages(Uri(path: '/play/${gameFullId.value}/v6'), [
        makeFullEvent(
          ongoingGame.id,
          '',
          whiteUserName: fakeAuthUser.user.name,
          blackUserName: 'Opponent',
          youAre: Side.white,
        ),
      ]);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(
        tester.widget(find.byType(GameScreen)),
        isA<GameScreen>().having((s) => s.source, 'source', const ExistingGameSource(gameFullId)),
      );
      expect(find.byType(TvScreen), findsNothing);
    });

    for (final (label, direction, acceptedGame, isPlayer) in [
      ('challenger', 'out', null, true),
      ('player who accepted on this device', 'in', 'abcdefgh1234', true),
      ('player of another game', 'in', 'otherone1234', false),
      ('spectator', 'in', null, false),
    ]) {
      testWidgets('reopens an accepted challenge as a signed-out $label', (tester) async {
        final mockGameRepository = MockGameRepository();
        final ongoingGame = generateExportedGames(count: 1).first.copyWith(
          id: const GameId('abcdefgh'),
          status: .started,
          source: .friend,
          white: const Player(
            user: LightUser(id: UserId('white'), name: 'White'),
          ),
        );
        when(() => mockGameRepository.getGame(ongoingGame.id)).thenAnswer((_) async => ongoingGame);

        await triggerAppLink(
          tester,
          Uri.parse('https://lichess.org/challenge/abcdefgh'),
          defaultPreferences: {'challenge.anonymous_game': ?acceptedGame},
          overrides: {
            gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
            httpClientFactoryProvider: challengeHttpOverride(
              challengeResponse(status: 'accepted', direction: direction, fullId: 'abcdefgh1234'),
              [],
            ),
          },
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.byType(TvScreen), isPlayer ? findsNothing : findsOneWidget);
        expect(find.byType(GameScreen), isPlayer ? findsOneWidget : findsNothing);
        if (isPlayer) {
          expect(
            tester.widget<GameScreen>(find.byType(GameScreen)).source,
            const ExistingGameSource(GameFullId('abcdefgh1234')),
          );
        }
      });
    }

    testWidgets('replaces existing screen instead of stacking a duplicate', (tester) async {
      AppLinksService? capturedService;
      BuildContext? capturedContext;

      final uri = Uri.parse('https://lichess.org/training/61044');

      final app = await makeTestProviderScopeApp(
        tester,
        home: Consumer(
          builder: (context, ref, _) {
            capturedService = ref.read(appLinksServiceProvider);
            capturedContext = context;
            return ElevatedButton(
              onPressed: () async {
                await ref.read(appLinksServiceProvider).handleAppLink(context, uri);
              },
              child: const Text('go to puzzle'),
            );
          },
        ),
      );
      await tester.pumpWidget(app);

      // First tap: pushes PuzzleScreen.
      await tester.tap(find.text('go to puzzle'));
      await tester.pumpAndSettle();
      expect(find.byType(PuzzleScreen), findsOneWidget);

      // Second call from the home context (still mounted below PuzzleScreen):
      // should replace rather than push. Fire-and-forget: the push future only
      // resolves when the route is popped, so we drive it via pumpAndSettle.
      unawaited(capturedService!.handleAppLink(capturedContext!, uri));
      await tester.pumpAndSettle();

      // Pressing back must return to the home widget — no extra PuzzleScreen in the stack.
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('go to puzzle'), findsOneWidget);
      expect(find.byType(PuzzleScreen), findsNothing);
    });

    testWidgets('resolves /game/challengeId link for open challenge', (WidgetTester tester) async {
      const challenge = Challenge(
        id: ChallengeId('abcdefgh'),
        challenger: (
          user: LightUser(id: UserId('thibault'), name: 'Thibault'),
          rating: 3000,
          provisionalRating: null,
          lagRating: null,
        ),
        status: ChallengeStatus.created,
        variant: Variant.standard,
        speed: Speed.blitz,
        timeControl: ChallengeTimeControlType.clock,
        clock: (increment: Duration.zero, time: Duration(minutes: 5)),
        rated: true,
        sideChoice: SideChoice.white,
      );
      final uri = Uri.parse('https://lichess.org/game/${challenge.id.value}');
      final mockChallengeRepository = MockChallengeRepository();
      when(() => mockChallengeRepository.show(challenge.id)).thenAnswer((_) async => challenge);

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          challengeRepositoryProvider: challengeRepositoryProvider.overrideWith(
            (_) => mockChallengeRepository,
          ),
        },
      );
      await tester.pumpAndSettle(); // Wait for challenge screen to load

      expect(find.text('Thibault challenges you: ♚ Black • Rated • 5+0'), findsOneWidget);
      expect(find.text('Accept'), findsOneWidget);
      // challenges from link cannot be declined
      expect(find.text('Cancel'), findsOneWidget);
    });

    for (final color in ['white', 'black']) {
      testWidgets('resolves /game/challengeId/$color link for open challenge', (
        WidgetTester tester,
      ) async {
        final requests = <Uri>[];
        await triggerAppLink(
          tester,
          Uri.parse('https://lichess.org/game/abcdefgh/$color'),
          overrides: {
            httpClientFactoryProvider: challengeHttpOverride(
              challengeResponse(status: 'created', direction: 'in'),
              requests,
            ),
          },
        );
        await tester.pumpAndSettle();

        expect(requests.map((uri) => uri.path), [
          '/game/export/abcdefgh',
          '/api/challenge/abcdefgh/show',
        ]);
        expect(find.text('Thibault challenges you: ♚ Black • Casual • 5+0'), findsOneWidget);
        expect(find.text('Accept'), findsOneWidget);
      });
    }

    testWidgets('accepts an invitation from /challenge/challengeId with the color of the link', (
      WidgetTester tester,
    ) async {
      final requests = <Uri>[];
      await triggerAppLink(
        tester,
        Uri.parse('https://lichess.org/challenge/abcdefgh?color=black'),
        overrides: {
          httpClientFactoryProvider: challengeHttpOverride(
            challengeResponse(status: 'created', direction: 'in'),
            requests,
          ),
        },
      );
      await tester.pumpAndSettle();

      // The game is not looked up first.
      expect(requests.map((uri) => uri.path), ['/api/challenge/abcdefgh/show']);
      expect(find.text('Thibault challenges you: ♚ Black • Casual • 5+0'), findsOneWidget);

      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();

      final accept = requests.singleWhere((uri) => uri.path == '/api/challenge/abcdefgh/accept');
      expect(accept.queryParameters, {'color': 'black'});
    });

    testWidgets('accepts a forwarded game link without requesting the occupied seat', (
      tester,
    ) async {
      final requests = <Uri>[];
      await triggerAppLink(
        tester,
        Uri.parse('https://lichess.org/game/abcdefgh?color=white'),
        overrides: {
          httpClientFactoryProvider: challengeHttpOverride(
            challengeResponse(status: 'created', direction: 'in'),
            requests,
          ),
        },
      );
      await tester.pumpAndSettle();
      expect(find.text('Thibault challenges you: ♚ Black • Casual • 5+0'), findsOneWidget);
      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();
      final accept = requests.singleWhere((uri) => uri.path == '/api/challenge/abcdefgh/accept');
      expect(accept.queryParameters, isEmpty);
    });

    testWidgets('shows feedback if the server rejects an invitation acceptance', (tester) async {
      await triggerAppLink(
        tester,
        Uri.parse('https://lichess.org/challenge/abcdefgh?color=black'),
        overrides: {
          httpClientFactoryProvider: challengeHttpOverride(
            challengeResponse(status: 'created', direction: 'in'),
            [],
            acceptResponse: http.Response('{"error":"This color has already been chosen"}', 400),
          ),
        },
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();
      expect(find.text('Failed to accept challenge'), findsOneWidget);
    });

    testWidgets('opens the browser when a tapped challenge link cannot be opened in the app', (
      WidgetTester tester,
    ) async {
      final launchedUrls = recordLaunchedUrls(tester);
      final requests = <Uri>[];
      const url = 'https://lichess.org/challenge/abcdefgh';

      await triggerAppLink(
        tester,
        Uri.parse(url),
        overrides: {
          httpClientFactoryProvider: challengeHttpOverride(
            challengeResponse(status: 'canceled', direction: 'in'),
            requests,
          ),
        },
      );
      await tester.pumpAndSettle();

      expect(requests.map((uri) => uri.path), [
        '/api/challenge/abcdefgh/show',
        '/game/export/abcdefgh',
      ]);
      expect(launchedUrls, [url]);
    });

    for (final (label, path, alreadyJoined, startsBeforeConnect) in [
      ('joins and waits', '/challenge/abcdefgh?color=white', false, false),
      ('reopens while waiting', '/challenge/abcdefgh', true, false),
      ('reopens the old share link while waiting', '/game/abcdefgh', true, false),
      ('connects after the opponent joins', '/challenge/abcdefgh', true, true),
    ]) {
      testWidgets('first player $label for an open challenge', (WidgetTester tester) async {
        var joined = alreadyJoined;
        var accepted = false;
        var acceptRequests = 0;
        const gameFullId = GameFullId('abcdefgh1234');
        final navigatorKey = GlobalKey<NavigatorState>();
        final app = await makeTestProviderScopeApp(
          tester,
          home: Navigator(
            key: navigatorKey,
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) =>
                  Scaffold(body: _TestWidget(uri: Uri.parse('https://lichess.org$path'))),
            ),
          ),
          overrides: {
            currentNavigatorKeyProvider: currentNavigatorKeyProvider.overrideWith(
              (_) => navigatorKey,
            ),
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
              (_) => FakeHttpClientFactory(
                () => MockClient((request) async {
                  if (request.url.path == '/api/challenge/abcdefgh/accept') {
                    expect(request.url.queryParameters['color'], 'white');
                    acceptRequests++;
                    joined = true;
                    return http.Response('{"ok": true}', 200);
                  }
                  if (request.url.path == '/api/challenge/abcdefgh/show') {
                    final response = challengeResponse(
                      status: accepted ? 'accepted' : 'created',
                      direction: joined ? 'out' : 'in',
                      color: joined ? 'white' : 'random',
                      fullId: accepted ? gameFullId.value : null,
                    );
                    if (startsBeforeConnect) accepted = true;
                    return response;
                  }
                  return http.Response('', 404);
                }),
              ),
            ),
          },
        );
        await tester.pumpWidget(app);
        await tester.tap(find.text('test link'));
        if (startsBeforeConnect) {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));
        } else {
          await tester.pumpAndSettle();
          if (!alreadyJoined) {
            await tester.tap(find.text('Accept'));
            await tester.pumpAndSettle();
          }
          expect(find.byType(OpenChallengeLoadingContent), findsOneWidget);
          expect(find.text('Failed to accept challenge'), findsNothing);

          accepted = true;
          sendServerSocketMessages(Uri(path: '/challenge/abcdefgh/socket/v5'), ['{"t":"reload"}']);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));
        }

        expect(acceptRequests, alreadyJoined ? 0 : 1);
        expect(find.byType(OpenChallengeLoadingContent), findsNothing);
        expect(tester.widget<GameBody>(find.byType(GameBody)).gameId, gameFullId);
        expect(
          LichessBinding.instance.sharedPreferences.getString('challenge.anonymous_game'),
          gameFullId.value,
        );
      });
    }

    for (final (label, exists, playerId) in [
      ('restores the player board', true, const GameFullId('abcdefgh1234')),
      ('explains that the seat is unavailable', true, null),
      ('reports cancellation when no game exists', false, null),
    ]) {
      testWidgets('expired challenge $label', (tester) async {
        const id = GameId('abcdefgh');
        var expired = false;
        final games = MockGameRepository();
        when(() => games.getGamesByIds(ISet(const {id}))).thenAnswer(
          (_) async => IList([if (exists) finishedGame.data.copyWith(id: id, fullId: playerId)]),
        );
        await triggerAppLink(
          tester,
          Uri.parse('https://lichess.org/challenge/abcdefgh'),
          authUser: playerId == null ? null : fakeAuthUser,
          overrides: {
            gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => games),
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
              (_) => FakeHttpClientFactory(
                () => MockClient((request) async {
                  if (!expired && request.url.path == '/api/challenge/abcdefgh/show') {
                    return challengeResponse(status: 'created', direction: 'out');
                  }
                  return http.Response('', 404);
                }),
              ),
            ),
          },
        );
        await tester.pumpAndSettle();
        expect(find.byType(OpenChallengeLoadingContent), findsOneWidget);
        expired = true;
        sendServerSocketMessages(Uri(path: '/challenge/abcdefgh/socket/v5'), ['{"t":"reload"}']);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        verify(() => games.getGamesByIds(ISet(const {id}))).called(1);
        if (playerId != null) {
          expect(tester.widget<GameBody>(find.byType(GameBody)).gameId, playerId);
        } else {
          expect(
            tester.widget<LoadGameError>(find.byType(LoadGameError)).errorMessage,
            exists
                ? 'The game started, but your player seat could not be recovered.'
                : 'The challenge was cancelled.',
          );
        }
      });
    }

    testWidgets('does not resolve legacy /challengeId link', (WidgetTester tester) async {
      const challengeId = ChallengeId('abcdefgh');
      final uri = Uri.parse('https://lichess.org/${challengeId.value}');
      final mockGameRepository = MockGameRepository();
      when(() => mockGameRepository.getGame(const GameId('abcdefgh')))
          .thenThrow(Exception('Not found'));
      final mockChallengeRepository = MockChallengeRepository();

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          gameRepositoryProvider: gameRepositoryProvider.overrideWith((_) => mockGameRepository),
          challengeRepositoryProvider: challengeRepositoryProvider.overrideWith(
            (_) => mockChallengeRepository,
          ),
        },
      );
      await tester.pumpAndSettle();

      verify(() => mockGameRepository.getGame(const GameId('abcdefgh'))).called(1);
      verifyNever(() => mockChallengeRepository.show(challengeId));
      expect(find.text('test link'), findsOneWidget); // Still on the same screen
    });

    testWidgets('resolves /@/user link', (WidgetTester tester) async {
      final uri = Uri.parse('https://lichess.org/@/thibault');
      final mockUserRepository = MockUserRepository();
      when(() => mockUserRepository.getUser(const UserId('thibault'))).thenAnswer(
        (_) async => const User(id: UserId('thibault'), username: 'Thibault', perfs: IMap.empty()),
      );

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          userRepositoryProvider: userRepositoryProvider.overrideWith((_) => mockUserRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait for user screen to load

      expect(
        tester.widget(find.byType(UserScreen)),
        isA<UserScreen>().having((s) => s.user.id, 'user id', const UserId('thibault')),
      );
    });

    testWidgets('resolves /@/user/tv link', (WidgetTester tester) async {
      final uri = Uri.parse('https://lichess.org/@/thibault/tv');
      final mockUserRepository = MockUserRepository();
      when(() => mockUserRepository.getUser(const UserId('thibault'))).thenAnswer(
        (_) async => const User(id: UserId('thibault'), username: 'Thibault', perfs: IMap.empty()),
      );
      final testGame = generateExportedGames(count: 1).first;
      when(() => mockUserRepository.getCurrentGame(const UserId('thibault')))
          .thenAnswer((_) async => testGame);

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          userRepositoryProvider: userRepositoryProvider.overrideWith((_) => mockUserRepository),
        },
      );

      // Wait a frame for the async getCurrentGame lookup to complete, then a
      // frame for the game controller to mount and open the game socket.
      await tester.pump();
      await tester.pump();

      sendServerSocketMessages(Uri(path: '/watch/${testGame.id.value}/white/v6'), [
        makeFullEvent(
          testGame.id,
          '',
          whiteUserName: testGame.white.user?.name ?? 'White',
          blackUserName: testGame.black.user?.name ?? 'Black',
        ),
      ]);
      await tester.pump(); // Process socket message

      await tester.pumpAndSettle(); // Wait for tv screen to load

      expect(
        tester.widget(find.byType(TvScreen)),
        isA<TvScreen>().having((s) => s.user?.id, 'user id', const UserId('thibault')),
      );
    });

    testWidgets('Shows error snackbar for invalid user', (WidgetTester tester) async {
      final uri = Uri.parse('https://lichess.org/@/hikaru');
      final mockUserRepository = MockUserRepository();
      when(() => mockUserRepository.getUser(const UserId('hikaru')))
          .thenThrow(Exception('User not found'));

      await triggerAppLink(
        tester,
        uri,
        overrides: {
          userRepositoryProvider: userRepositoryProvider.overrideWith((_) => mockUserRepository),
        },
      );
      await tester.pumpAndSettle(); // Wait for snackbar to show

      expect(find.byType(UserScreen), findsNothing);

      expect(find.text('Cannot find user hikaru'), findsOneWidget);
    });

    testWidgets('Shows tv screen for /tv/<channel> link', (WidgetTester tester) async {
      final uri = Uri.parse('https://lichess.org/tv/blitz');
      await triggerAppLink(
        tester,
        uri,
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(
              () => MockClient((request) async {
                if (request.url.path == '/api/tv/channels') {
                  const body = '''
                  {
                    "blitz": {"color": "white", "gameId": "v3pIFdTz", "rating": 2615, "user": {"id": "whitePlayer", "name": "whitePlayer"}}
                  }''';
                  return http.Response(body, 200, headers: {'content-type': 'application/json'});
                }
                return http.Response('', 404);
              }),
            );
          }),
        },
      );
      // First frame resolves the channel and mounts the game controller, which
      // opens the game socket; the lag pump lets it connect before the server
      // sends the full event.
      await tester.pump();
      await tester.pump(kFakeWebSocketConnectionLag);
      sendServerSocketMessages(Uri(path: '/watch/v3pIFdTz/white/v6'), [
        makeFullEvent(
          const GameId('gameid11'),
          '',
          whiteUserName: 'whitePlayer',
          blackUserName: 'blackPlayer',
        ),
      ]);
      await tester.pump(); // Process socket message

      await tester.pumpAndSettle(); // Wait for TV screen to load

      expect(
        tester.widget(find.byType(TvScreen)),
        isA<TvScreen>().having((s) => s.channel, 'channel', TvChannel.blitz),
      );
    });

    testWidgets('does not resolve /tv link without a channel', (WidgetTester tester) async {
      final uri = Uri.parse('https://lichess.org/tv');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();
      expect(find.byType(TvScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not resolve /tv/<invalid> link', (WidgetTester tester) async {
      final uri = Uri.parse('https://lichess.org/tv/not-a-real-channel');
      await triggerAppLink(tester, uri);
      await tester.pumpAndSettle();

      expect(find.byType(TvScreen), findsNothing);
      expect(find.text('Invalid TV channel: not-a-real-channel'), findsOneWidget);
    });
  });

  group('onLinkifyOpen', () {
    testWidgets('routes a relative url to the in-app screen', (WidgetTester tester) async {
      await triggerLinkifyOpen(tester, '/editor');
      await tester.pumpAndSettle();

      expect(find.byType(BoardEditorScreen), findsOneWidget);
    });

    testWidgets('routes a first-party url to the in-app screen', (WidgetTester tester) async {
      await triggerLinkifyOpen(tester, 'https://$kLichessHost/editor');
      await tester.pumpAndSettle();

      expect(find.byType(BoardEditorScreen), findsOneWidget);
    });

    testWidgets('does not treat a host prefixed with the lichess host as first-party', (
      WidgetTester tester,
    ) async {
      await triggerLinkifyOpen(tester, 'https://$kLichessHost.evil.com/editor');
      await tester.pumpAndSettle();

      expect(find.byType(BoardEditorScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not treat userinfo disguising an attacker host as first-party', (
      WidgetTester tester,
    ) async {
      await triggerLinkifyOpen(tester, 'https://$kLichessHost@evil.com/editor');
      await tester.pumpAndSettle();

      expect(find.byType(BoardEditorScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('start (deep link subscription)', () {
    // Android sends /challenge/{id} links to the app, so launching one that the app cannot open
    // would send it straight back, in an endless loop.
    for (final (label, response) in [
      ('canceled', challengeResponse(status: 'canceled', direction: 'in')),
      ('declined', challengeResponse(status: 'declined', direction: 'in')),
      (
        'outgoing to a specific player',
        challengeResponse(status: 'created', direction: 'out', directed: true),
      ),
      ('missing', http.Response('', 404)),
    ]) {
      testWidgets('does not relaunch a link to a challenge that is $label', (tester) async {
        final launchedUrls = recordLaunchedUrls(tester);
        final requests = <Uri>[];
        final navigatorKey = GlobalKey<NavigatorState>();
        final mockAppLinks = MockAppLinks();
        when(() => mockAppLinks.uriLinkStream)
            .thenAnswer((_) => Stream.value(Uri.parse('https://lichess.org/challenge/abcdefgh')));

        final app = await makeTestProviderScope(
          tester,
          overrides: {
            httpClientFactoryProvider: challengeHttpOverride(response, requests),
            currentNavigatorKeyProvider: currentNavigatorKeyProvider.overrideWithValue(
              navigatorKey,
            ),
            appLinksServiceProvider: appLinksServiceProvider.overrideWith((ref) {
              final service = AppLinksService(ref, appLinks: mockAppLinks);
              ref.onDispose(service.dispose);
              return service;
            }),
          },
          child: MaterialApp(
            navigatorKey: navigatorKey,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const _ColdStartLauncher(),
          ),
        );
        await tester.pumpWidget(app);
        await tester.pumpAndSettle();

        expect(requests.map((uri) => uri.path), [
          '/api/challenge/abcdefgh/show',
          '/game/export/abcdefgh',
        ]);
        expect(launchedUrls, isEmpty);
        expect(find.text('Accept'), findsNothing);
      });
    }

    testWidgets('a cold-start link is handled exactly once', (tester) async {
      // An invalid-FEN editor link shows a snackbar, and snackbars queue rather
      // than dedup, so a double-handled link surfaces as a duplicate.
      final coldStartUri = Uri.parse('https://lichess.org/editor/not-a-valid-fen');
      final navigatorKey = GlobalKey<NavigatorState>();

      final mockAppLinks = MockAppLinks();
      // The stream emits the cold-start link as its first (and only) event.
      when(() => mockAppLinks.uriLinkStream).thenAnswer((_) => Stream.value(coldStartUri));
      // getInitialLink() also returns it, so handling it too would duplicate.
      when(() => mockAppLinks.getInitialLink()).thenAnswer((_) async => coldStartUri);

      final app = await makeTestProviderScope(
        tester,
        overrides: {
          currentNavigatorKeyProvider: currentNavigatorKeyProvider.overrideWithValue(navigatorKey),
          appLinksServiceProvider: appLinksServiceProvider.overrideWith((ref) {
            final service = AppLinksService(ref, appLinks: mockAppLinks);
            ref.onDispose(service.dispose);
            return service;
          }),
        },
        child: MaterialApp(
          navigatorKey: navigatorKey,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const _ColdStartLauncher(),
        ),
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.byType(BoardEditorScreen), findsOneWidget);
      expect(find.textContaining('Invalid FEN'), findsOneWidget);
      verifyNever(() => mockAppLinks.getInitialLink());

      // Dismiss the current snackbar; a duplicate would surface behind it.
      tester
          .firstState<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
          .removeCurrentSnackBar();
      await tester.pumpAndSettle();
      expect(find.textContaining('Invalid FEN'), findsNothing);
    });
  });
}
