import 'dart:convert';

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/game/game.dart';
import 'package:lichess_mobile/src/model/game/game_status.dart';
import 'package:lichess_mobile/src/model/game/playable_game.dart';
import 'package:lichess_mobile/src/model/game/player.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/game/game_player.dart';
import 'package:lichess_mobile/src/view/game/opponent_info_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../network/fake_http_client_factory.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

final _recentCreatedAt = DateTime.now().subtract(const Duration(days: 10));

final _mockUserJson = jsonEncode({
  'id': 'opponent',
  'username': 'OpponentUser',
  'title': 'FM',
  'createdAt': _recentCreatedAt.millisecondsSinceEpoch,
  'seenAt': DateTime.now().subtract(const Duration(minutes: 5)).millisecondsSinceEpoch,
  'tosViolation': true,
  'followable': true,
  'following': false,
  'blocking': false,
  'playTime': {'total': 90000, 'tv': 0},
  'count': {'all': 120, 'win': 70, 'draw': 20, 'loss': 30, 'bookmark': 0},
  'profile': {
    'flag': 'MT',
    'location': 'Valletta',
    'realName': 'Alex Borg',
    'bio': 'Tactics enjoyer and club chess player.',
    'fideRating': 2310,
    'links': 'https://github.com/opponent',
  },
  'perfs': {
    'blitz': {'games': 80, 'rating': 2250, 'rd': 45, 'prog': 15},
    'bullet': {'games': 30, 'rating': 2180, 'rd': 60, 'prog': -8},
    'rapid': {'games': 10, 'rating': 2300, 'rd': 80, 'prog': 4},
  },
});

final _mockPerfStatsJson = jsonEncode({
  'perf': {
    'glicko': {'rating': 2250.0, 'deviation': 45.0, 'provisional': false},
    'progress': 15,
  },
  'stat': {
    'highest': {'int': 2320, 'at': '2026-01-01T00:00:00.000Z', 'gameId': 'abcdefgh'},
    'lowest': {'int': 1950, 'at': '2025-01-01T00:00:00.000Z', 'gameId': 'ijklmnop'},
    'count': {
      'all': 80,
      'berserk': 16,
      'tour': 10,
      'rated': 75,
      'win': 50,
      'loss': 20,
      'draw': 10,
      'disconnects': 3,
      'seconds': 36000,
    },
    'resultStreak': {
      'win': {
        'cur': {'v': 7},
        'max': {'v': 9},
      },
      'loss': {
        'cur': {'v': 0},
        'max': {'v': 5},
      },
    },
    'playStreak': {
      'nb': {
        'cur': {'v': 2},
        'max': {'v': 12},
      },
      'time': {
        'cur': {'v': 600},
        'max': {'v': 7200},
      },
    },
  },
});

PlayableGame _sampleGame() {
  return PlayableGame(
    id: const GameId('test1234'),
    meta: GameMeta(
      createdAt: DateTime.utc(2026, 12, 1),
      rated: true,
      variant: Variant.standard,
      speed: Speed.blitz,
      perf: Perf.blitz,
    ),
    source: GameSource.lobby,
    steps: [const GameStep(position: Chess.initial)].lock,
    status: GameStatus.started,
    youAre: Side.white,
    moretimeable: false,
    takebackable: false,
    white: Player(
      user: LightUser(id: fakeAuthUser.user.id, name: fakeAuthUser.user.name),
      rating: 2200,
    ),
    black: const Player(
      user: LightUser(id: UserId('opponent'), name: 'OpponentUser', title: 'FM'),
      rating: 2250,
      onGame: true,
    ),
  );
}

void main() {
  group('opponent info helpers', () {
    test('isNewAccount respects 30-day threshold', () {
      final now = DateTime.utc(2026, 12, 28);
      expect(isNewAccount(null, now: now), isFalse);
      expect(isNewAccount(now.subtract(const Duration(days: 29)), now: now), isTrue);
      expect(isNewAccount(now.subtract(const Duration(days: 30)), now: now), isFalse);
    });

    test('formatAccountAge formats days, months, and years', () {
      final now = DateTime.utc(2026, 12, 28);
      expect(formatAccountAge(now.subtract(const Duration(days: 1)), now: now), '1 day');
      expect(formatAccountAge(now.subtract(const Duration(days: 12)), now: now), '12 days');
      expect(formatAccountAge(now.subtract(const Duration(days: 65)), now: now), '2 mos');
      expect(formatAccountAge(now.subtract(const Duration(days: 400)), now: now), '1 yr');
      expect(formatAccountAge(now.subtract(const Duration(days: 800)), now: now), '2 yrs');
    });

    test('formatCrosstableScore renders half points cleanly', () {
      expect(formatCrosstableScore(0.5), '½');
      expect(formatCrosstableScore(2.5), '2½');
      expect(formatCrosstableScore(3.0), '3');
    });
  });

  testWidgets('Shows inline opponent badges and lazy-fetches deep stats on tap', (tester) async {
    final requestedPaths = <String>[];
    final crosstable = Crosstable(
      nbGames: 4,
      users: IMap({fakeAuthUser.user.id: 2.5, const UserId('opponent'): 1.5}),
    );

    final app = await makeTestProviderScopeApp(
      tester,
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(
            () => MockClient((request) {
              requestedPaths.add(request.url.path);
              if (request.url.path == '/api/user/opponent') {
                return mockResponse(_mockUserJson, 200);
              }
              if (request.url.path == '/api/user/opponent/perf/blitz') {
                return mockResponse(_mockPerfStatsJson, 200);
              }
              return mockResponse('', 404);
            }),
          );
        }),
      },
      home: Scaffold(
        body: GamePlayer(
          game: _sampleGame(),
          side: Side.black,
          showOpponentInfo: true,
          crosstable: crosstable,
          otherUserId: fakeAuthUser.user.id,
        ),
      ),
    );

    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.text('NEW'), findsOne);
    expect(find.byIcon(Icons.error), findsOne);
    expect(find.byIcon(Icons.expand_more), findsOne);
    expect(find.text('↑15'), findsOne);
    expect(find.text('H2H 2½–1½'), findsOne);

    // Deep perf stats are NOT fetched before the sheet opens.
    expect(requestedPaths, contains('/api/user/opponent'));
    expect(requestedPaths, isNot(contains('/api/user/opponent/perf/blitz')));

    await tester.tap(find.text('OpponentUser'));
    await tester.pumpAndSettle();

    expect(requestedPaths, contains('/api/user/opponent/perf/blitz'));
    expect(find.text('Alex Borg'), findsOne);
    expect(find.text('Tactics enjoyer and club chess player.'), findsOne);
    expect(find.text('FIDE rating: 2310'), findsOne);
    expect(find.text('2320'), findsOne);
    expect(find.text('1950'), findsOne);
    expect(find.text('7'), findsOne);
    expect(find.text('20%'), findsOne);
    expect(find.text('GitHub'), findsOne);
    expect(find.text('Follow'), findsOne);
    expect(find.text('Block'), findsOne);
  });

  testWidgets('Hides inline opponent info when zenMode is enabled', (tester) async {
    final app = await makeTestProviderScopeApp(
      tester,
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(
            () => MockClient((request) => mockResponse(_mockUserJson, 200)),
          );
        }),
      },
      home: Scaffold(
        body: GamePlayer(
          game: _sampleGame(),
          side: Side.black,
          showOpponentInfo: true,
          zenMode: true,
        ),
      ),
    );

    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.text('NEW'), findsNothing);
    expect(find.byIcon(Icons.expand_more), findsNothing);
    expect(find.text('↑15'), findsNothing);
  });

  testWidgets('Own bar hides inline H2H when disabled but still opens preview sheet cleanly', (
    tester,
  ) async {
    final selfJson = jsonEncode({
      'id': fakeAuthUser.user.id.value,
      'username': fakeAuthUser.user.name,
      'createdAt': _recentCreatedAt.millisecondsSinceEpoch,
      'seenAt': DateTime.now().millisecondsSinceEpoch,
      'playTime': {'total': 90000, 'tv': 0},
      'count': {'all': 120, 'win': 70, 'draw': 20, 'loss': 30, 'bookmark': 0},
      'perfs': {
        'blitz': {'games': 80, 'rating': 2200, 'rd': 45, 'prog': 12},
      },
    });
    final crosstable = Crosstable(
      nbGames: 4,
      users: IMap({fakeAuthUser.user.id: 2.5, const UserId('opponent'): 1.5}),
    );

    final app = await makeTestProviderScopeApp(
      tester,
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
          return FakeHttpClientFactory(
            () => MockClient((request) {
              if (request.url.path == '/api/user/${fakeAuthUser.user.id.value}') {
                return mockResponse(selfJson, 200);
              }
              if (request.url.path == '/api/user/${fakeAuthUser.user.id.value}/perf/blitz') {
                return mockResponse(_mockPerfStatsJson, 200);
              }
              return mockResponse('', 404);
            }),
          );
        }),
      },
      home: Scaffold(
        body: GamePlayer(
          game: _sampleGame(),
          side: Side.white,
          showOpponentInfo: true,
          showInlineH2H: false,
          mePlaying: true,
          crosstable: crosstable,
          otherUserId: const UserId('opponent'),
        ),
      ),
    );

    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.expand_more), findsOne);
    expect(find.text('↑12'), findsOne);
    expect(find.textContaining('H2H'), findsNothing);

    await tester.tap(find.text(fakeAuthUser.user.name));
    await tester.pumpAndSettle();

    expect(find.textContaining('2½ – 1½'), findsOne);
    expect(find.text('Follow'), findsNothing);
    expect(find.text('Block'), findsNothing);
  });
}
