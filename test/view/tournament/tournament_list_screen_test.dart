import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/tournament/tournament_filter_storage.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/tournament/tournament_list_screen.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';

import '../../network/fake_http_client_factory.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  group('Tournament list screen', () {
    MockClient mockClient({String tournamentResponse = kTournamentApiResponse}) =>
        MockClient((request) {
          if (request.url.path == '/api/tournament') {
            return mockResponse(tournamentResponse, 200);
          }
          return mockResponse('', 404);
        });

    testWidgets('Displays tournament list', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TournamentListScreen(),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(mockClient);
          }),
        },
      );
      await tester.pumpWidget(app);

      // Wait for tournament list to load
      await tester.pumpAndSettle();

      // Should display ongoing tournaments by default
      expect(find.text('<=2000 SuperBlitz Arena'), findsOneWidget);

      // Should display supported variants
      expect(find.text('Hourly Crazyhouse Arena'), findsOneWidget);

      // Should display team battle tournaments
      expect(find.text('Team Battle Arena'), findsOneWidget);

      await tester.tap(find.text('Completed'));
      // Wait for tab switch animation
      await tester.pumpAndSettle();
      expect(find.text('Hourly Bullet Arena'), findsOneWidget);

      await tester.tap(find.text('Upcoming'));
      // Wait for tab switch animation
      await tester.pumpAndSettle();
      expect(find.text('Hourly UltraBullet Arena'), findsOneWidget);
    });

    testWidgets('Displays a retry action rather than an HTML error response', (
      WidgetTester tester,
    ) async {
      var failing = true;
      const errorHtml = '<!DOCTYPE html><html><title>Just a moment...</title></html>';
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TournamentListScreen(),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(
              () => MockClient((request) {
                if (request.url.path == '/api/tournament') {
                  return failing
                      ? mockResponse(errorHtml, 403, headers: {'content-type': 'text/html'})
                      : mockResponse(kTournamentApiResponse, 200);
                }
                return mockResponse('', 404);
              }),
            );
          }),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.byType(FullScreenRetryRequest), findsOneWidget);
      expect(find.textContaining(errorHtml), findsNothing);

      failing = false;
      await tester.tap(find.text('Retry').hitTestable());
      await tester.pumpAndSettle();
      expect(find.byType(FullScreenRetryRequest), findsNothing);
      expect(find.text('<=2000 SuperBlitz Arena'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('Filters by time control across tabs and includes variant tournaments', (
      WidgetTester tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TournamentListScreen(),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(mockClient);
          }),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bullet').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('<=2000 SuperBlitz Arena'), findsNothing);
      expect(find.text('Hourly Crazyhouse Arena'), findsOneWidget);
      expect(find.text('Team Battle Arena'), findsOneWidget);

      await tester.ensureVisible(find.text('Blitz'));
      await tester.tap(find.text('Blitz').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('<=2000 SuperBlitz Arena'), findsOneWidget);
      expect(find.text('Hourly Crazyhouse Arena'), findsOneWidget);
      expect(find.text('Team Battle Arena'), findsOneWidget);

      await tester.ensureVisible(find.text('Blitz'));
      await tester.tap(find.text('Blitz').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('<=2000 SuperBlitz Arena'), findsNothing);
      expect(find.text('Hourly Crazyhouse Arena'), findsOneWidget);

      await tester.tap(find.text('Upcoming').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Hourly UltraBullet Arena'), findsNothing);
      expect(find.text('<=1300 Rapid Arena'), findsNothing);
      expect(find.text('No results'), findsOneWidget);

      await tester.ensureVisible(find.text('Rapid'));
      await tester.tap(find.text('Rapid').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('<=1300 Rapid Arena'), findsOneWidget);
      expect(find.text('Hourly UltraBullet Arena'), findsNothing);

      await tester.ensureVisible(find.text('Time control'));
      await tester.tap(find.text('Time control').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Hourly UltraBullet Arena'), findsOneWidget);
      expect(find.text('<=1300 Rapid Arena'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), '1300');
      await tester.pumpAndSettle();
      expect(find.text('<=1300 Rapid Arena'), findsOneWidget);
      expect(find.text('Hourly UltraBullet Arena'), findsNothing);
    }, variant: kPlatformVariant);

    testWidgets('Combines name search with speed and clears search independently', (
      WidgetTester tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TournamentListScreen(),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(mockClient);
          }),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(EditableText), '  TEAM battle  ');
      await tester.pumpAndSettle();
      expect(find.text('Team Battle Arena'), findsOneWidget);
      expect(find.text('Hourly Crazyhouse Arena'), findsNothing);

      await tester.ensureVisible(find.text('Blitz'));
      await tester.tap(find.text('Blitz').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('No results'), findsOneWidget);
      expect(find.text('Team Battle Arena'), findsNothing);

      await tester.tap(find.byTooltip('Clear').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('<=2000 SuperBlitz Arena'), findsOneWidget);
      expect(find.text('Team Battle Arena'), findsNothing);
    }, variant: kPlatformVariant);

    testWidgets('Filters by actual maximum rating across tabs and combines with speed', (
      WidgetTester tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TournamentListScreen(),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(
              () => mockClient(
                tournamentResponse: kTournamentApiResponse.replaceFirst(
                  '<=2000 SuperBlitz Arena',
                  'Capped Blitz Arena',
                ),
              ),
            );
          }),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('≤2000'));
      await tester.tap(find.text('≤2000').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Capped Blitz Arena'), findsOneWidget);
      expect(find.text('Hourly Crazyhouse Arena'), findsNothing);

      await tester.ensureVisible(find.text('Unlimited'));
      await tester.tap(find.text('Unlimited').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Capped Blitz Arena'), findsOneWidget);
      expect(find.text('Hourly Crazyhouse Arena'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'capped');
      await tester.pumpAndSettle();
      expect(find.text('Capped Blitz Arena'), findsOneWidget);
      expect(find.text('Hourly Crazyhouse Arena'), findsNothing);
      await tester.tap(find.byTooltip('Clear').hitTestable());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bullet').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Capped Blitz Arena'), findsNothing);
      expect(find.text('Hourly Crazyhouse Arena'), findsOneWidget);

      await tester.ensureVisible(find.text('Time control'));
      await tester.tap(find.text('Time control').hitTestable());
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('≤1300'));
      await tester.tap(find.text('≤1300').hitTestable());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Upcoming').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('<=1300 Rapid Arena'), findsOneWidget);
      expect(find.text('Hourly UltraBullet Arena'), findsOneWidget);

      await tester.ensureVisible(find.text('Unlimited'));
      await tester.tap(find.text('Unlimited').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('<=1300 Rapid Arena'), findsOneWidget);
      expect(find.text('Hourly UltraBullet Arena'), findsNothing);

      await tester.ensureVisible(find.text('Rating filter'));
      await tester.tap(find.text('Rating filter').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('<=1300 Rapid Arena'), findsOneWidget);
      expect(find.text('Hourly UltraBullet Arena'), findsOneWidget);
    }, variant: kPlatformVariant);
    testWidgets('Restores and saves tournament filters and combines variants with other filters', (
      WidgetTester tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const TournamentListScreen(),
        defaultPreferences: {
          TournamentFilterStorage.storageKey:
              '{"speeds":["bullet"],"ratingLimits":[null],"variants":["standard"],"search":"Team"}',
        },
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
            return FakeHttpClientFactory(mockClient);
          }),
        },
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(find.text('Team'), findsOneWidget);
      expect(find.text('Team Battle Arena'), findsOneWidget);
      expect(find.text('Hourly Crazyhouse Arena'), findsNothing);
      expect(find.text('<=2000 SuperBlitz Arena'), findsNothing);

      await tester.tap(find.byTooltip('Clear').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Team Battle Arena'), findsOneWidget);
      expect(find.text('Hourly Crazyhouse Arena'), findsNothing);

      await tester.ensureVisible(find.text('Crazyhouse'));
      await tester.tap(find.text('Crazyhouse').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Team Battle Arena'), findsOneWidget);
      expect(find.text('Hourly Crazyhouse Arena'), findsOneWidget);
      const storage = TournamentFilterStorage();
      final saved = storage.load();
      expect(saved.speeds.contains(Speed.bullet), isTrue);
      expect(saved.ratingLimits.contains(null), isTrue);
      expect(saved.variants.contains(Variant.standard), isTrue);
      expect(saved.variants.contains(Variant.crazyhouse), isTrue);
      expect(saved.search, isEmpty);

      await tester.ensureVisible(find.text('Standard'));
      await tester.tap(find.text('Standard').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Team Battle Arena'), findsNothing);
      expect(find.text('Hourly Crazyhouse Arena'), findsOneWidget);
      expect(storage.load().variants.contains(Variant.standard), isFalse);

      await tester.ensureVisible(find.text('Variants'));
      await tester.tap(find.text('Variants').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('Team Battle Arena'), findsOneWidget);
      expect(storage.load().variants, isEmpty);
    }, variant: kPlatformVariant);
  });
}

// curl -X GET 'https://lichess.org/api/tournament' -H "Accept: application/json" 2> /dev/null | jq | sed 's/≤/<=/g'
const kTournamentApiResponse = '''
{
  "created": [
    {
      "id": "xpUhjARA",
      "createdBy": "lichess",
      "system": "arena",
      "minutes": 27,
      "clock": {
        "limit": 15,
        "increment": 0
      },
      "rated": true,
      "fullName": "Hourly UltraBullet Arena",
      "nbPlayers": 1,
      "variant": {
        "key": "standard",
        "short": "Std",
        "name": "Standard"
      },
      "startsAt": 1741595400000,
      "finishesAt": 1741597020000,
      "status": 10,
      "perf": {
        "key": "ultraBullet",
        "name": "UltraBullet",
        "position": 4,
        "icon": "{"
      },
      "secondsToStart": 1075,
      "schedule": {
        "freq": "hourly",
        "speed": "ultraBullet"
      }
    },
    {
      "id": "rapid123",
      "createdBy": "lichess",
      "system": "arena",
      "minutes": 57,
      "clock": {"limit": 600, "increment": 0},
      "rated": true,
      "fullName": "<=1300 Rapid Arena",
      "nbPlayers": 10,
      "variant": {"key": "standard", "short": "Std", "name": "Standard"},
      "startsAt": 1741599000000,
      "finishesAt": 1741602420000,
      "status": 10,
      "perf": {"key": "rapid", "name": "Rapid", "position": 2},
      "maxRating": {"rating": 1300},
      "schedule": {"freq": "hourly", "speed": "rapid"}
    }
  ],
  "started": [
    {
      "id": "JX6S5Xjz",
      "createdBy": "lichess",
      "system": "arena",
      "minutes": 57,
      "clock": {
        "limit": 180,
        "increment": 0
      },
      "rated": true,
      "fullName": "<=2000 SuperBlitz Arena",
      "nbPlayers": 252,
      "variant": {
        "key": "standard",
        "short": "Std",
        "name": "Standard"
      },
      "startsAt": 1741593600000,
      "finishesAt": 1741597020000,
      "status": 20,
      "perf": {
        "key": "blitz",
        "name": "Blitz",
        "position": 1,
        "icon": ")"
      },
      "hasMaxRating": true,
      "maxRating": {
        "rating": 2000
      },
      "minRatedGames": {
        "nb": 20
      },
      "schedule": {
        "freq": "hourly",
        "speed": "superBlitz"
      }
    },
    {
      "id": "agTCjeIk",
      "createdBy": "lichess",
      "system": "arena",
      "minutes": 27,
      "clock": {
        "limit": 60,
        "increment": 0
      },
      "rated": true,
      "fullName": "Hourly Crazyhouse Arena",
      "nbPlayers": 34,
      "variant": {
        "key": "crazyhouse",
        "short": "Crazy",
        "name": "Crazyhouse"
      },
      "startsAt": 1741593602500,
      "finishesAt": 1741595222500,
      "status": 20,
      "perf": {
        "key": "crazyhouse",
        "name": "Crazyhouse",
        "position": 5
      },
      "schedule": {
        "freq": "hourly",
        "speed": "bullet"
      }
    },
    {
        "clock": {
            "increment": 0,
            "limit": 60
        },
        "createdBy": "lichess",
        "startsAt": 1741593602500,
        "finishesAt": 1741595222500,
        "fullName": "Team Battle Arena",
        "id": "aG14a2eI",
        "minRatedGames": {
            "nb": 20
        },
        "minutes": 27,
        "nbPlayers": 0,
        "perf": {
            "icon": "T",
            "key": "bullet",
            "name": "Bullet",
            "position": 0
        },
        "rated": true,
        "secondsToStart": 18997,
        "status": 10,
        "system": "arena",
        "teamBattle": {
          "teams": ["teamId1", "teamId2"],
          "nbLeaders": 2
        },
        "variant": {
            "key": "standard",
            "name": "Standard",
            "short": "Std"
        }
    }
  ],
  "finished": [
    {
      "id": "cQMTzBpL",
      "createdBy": "lichess",
      "system": "arena",
      "minutes": 27,
      "clock": {
        "limit": 60,
        "increment": 0
      },
      "rated": true,
      "fullName": "Hourly Bullet Arena",
      "nbPlayers": 216,
      "variant": {
        "key": "standard",
        "short": "Std",
        "name": "Standard"
      },
      "startsAt": 1741591820000,
      "finishesAt": 1741593440000,
      "status": 30,
      "perf": {
        "key": "bullet",
        "name": "Bullet",
        "position": 0,
        "icon": "T"
      },
      "minRatedGames": {
        "nb": 20
      },
      "schedule": {
        "freq": "hourly",
        "speed": "bullet"
      },
      "winner": {
        "name": "Kurald_Galain",
        "patron": true,
        "patronColor": 1,
        "id": "kurald_galain"
      }
    }
  ]
}
''';
