import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/game/exported_game.dart';
import 'package:lichess_mobile/src/model/user/leaderboard.dart';
import 'package:lichess_mobile/src/model/user/report_reason.dart';
import 'package:lichess_mobile/src/model/user/streamer.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/aggregator.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/utils/json.dart';

/// A provider for the [UserRepository].
final userRepositoryProvider = Provider<UserRepository>((ref) {
  final client = ref.watch(lichessClientProvider);
  final aggregator = ref.watch(aggregatorProvider);
  return UserRepository(client, aggregator);
}, name: 'UserRepositoryProvider');

typedef UserScreenData = ({
  User user,
  IList<UserActivity> activity,
  IList<LightExportedGameWithPov> recentGames,
  bool? isOnline,
  bool? isPlayingLive,
  Crosstable? crosstable,
});

class UserRepository(final LichessClient client, final Aggregator aggregator) {
  Future<void> reportUser(UserId userId, {required ReportReason reason, required String text}) {
    return client
        .postReadJson<void>(
          Uri(path: '/report'),
          headers: {'Accept': 'application/json'},
          body: {'username': userId.value, 'reason': reason.apiKey, 'text': text},
          mapper: (json) {
            if (json['ok'] != true) {
              throw const FormatException('Unexpected report response');
            }
          },
        )
        .timeout(LichessClient.defaultRequestTimeout);
  }

  Future<UserScreenData> getUserScreenData(UserId id) {
    return client.readJson(
      Uri(path: '/api/mobile/profile/$id'),
      mapper: (json) {
        final user = User.fromPick(pick(json, 'profile').required());
        final activity = pick(
          json,
          'activity',
        ).asListOrEmpty((p) => _userActivityFromPick(p.required())).toIList();
        final recentGames = pick(json, 'games')
            .asListOrEmpty((gamePick) => LightExportedGame.fromPick(gamePick.required()))
            .map(
              (e) => (
                game: e,
                // we know here user is not null for at least one of the players
                pov: e.white.user?.id == id ? Side.white : Side.black,
              ),
            )
            .toIList();

        final isOnline = pick(json, 'status').letOrNull((p) => p('online').asBoolOrNull());
        final isPlayingLive = pick(
          json,
          'status',
        ).letOrNull((p) => p('playing').asMapOrNull<String, dynamic>() != null);
        final crosstable = pick(json, 'crosstable').letOrNull(Crosstable.fromPick);

        return (
          user: user,
          activity: activity,
          recentGames: recentGames,
          isOnline: isOnline,
          isPlayingLive: isPlayingLive,
          crosstable: crosstable,
        );
      },
    );
  }

  Future<User> getUser(UserId id, {bool withCanChallenge = false}) {
    return client.readJson(
      Uri(path: '/api/user/$id', queryParameters: withCanChallenge ? {'challenge': 'true'} : null),
      mapper: User.fromServerJson,
    );
  }

  Future<IList<User>> getOnlineBots() {
    return client.readNdJsonList(
      Uri(path: '/api/bot/online', queryParameters: {'nb': '500'}),
      mapper: User.fromServerJson,
    );
  }

  Future<UserPerfStats> getPerfStats(UserId id, Perf perf) {
    return client.readJson(
      Uri(path: '/api/user/$id/perf/${perf.name}'),
      mapper: _userPerfStatsFromJson,
    );
  }

  /// Get the currently playing game of a user.
  Future<ExportedGame> getCurrentGame(UserId id) {
    return client.readJson(
      Uri(path: '/api/user/$id/current-game'),
      headers: {'Accept': 'application/json'},
      mapper: ExportedGame.fromServerJson,
    );
  }

  Future<IList<UserStatus>> getUsersStatuses(ISet<UserId> ids) {
    return client.readJsonList(
      Uri(path: '/api/users/status', queryParameters: {'ids': ids.join(',')}),
      mapper: UserStatus.fromJson,
    );
  }

  Future<Crosstable> getCrosstable(UserId id1, UserId id2, {bool matchup = false}) {
    return client.readJson(
      Uri(path: '/api/crosstable/$id1/$id2', queryParameters: {'matchup': matchup.toString()}),
      mapper: Crosstable.fromJson,
    );
  }

  Future<IList<UserActivity>> getActivity(UserId id) {
    return client.readJsonList(Uri(path: '/api/user/$id/activity'), mapper: _userActivityFromJson);
  }

  Future<IList<Streamer>> getLiveStreamers() {
    return aggregator.readJsonList(
      Uri(path: '/api/streamer/live'),
      mapper: Streamer.fromServerJson,
    );
  }

  Future<IMap<Perf, LeaderboardUser>> getTop1() {
    return client.readJson(Uri(path: '/api/player/top/1/standard'), mapper: _top1FromJson);
  }

  Future<Leaderboard> getLeaderboard() {
    return client.readJson(Uri(path: '/api/player'), mapper: _leaderboardFromJson);
  }

  Future<IList<LightUser>> autocompleteUser(String term) {
    return client.readJson(
      Uri(
        path: '/api/player/autocomplete',
        queryParameters: {'term': term, 'friend': '1', 'object': '1'},
      ),
      mapper: _autocompleteFromJson,
    );
  }

  /// Whether [username] is an existing lichess account.
  Future<bool> usernameExists(String username) async {
    final term = username.toLowerCase();
    // TODO use a dedicated endpoint if/when it becomes available.
    final body = await client.read(
      Uri(path: '/api/player/autocomplete', queryParameters: {'term': term}),
    );
    final names = jsonDecode(body) as List<dynamic>;

    // Completions are prefix matches, so the name is only known if one comes back verbatim.
    return names.any((name) => name is String && name == term);
  }

  Future<IList<UserRatingHistoryPerf>> getRatingHistory(UserId id) {
    return client.readJsonList(
      Uri(path: '/api/user/$id/rating-history'),
      mapper: _ratingHistoryFromJson,
    );
  }
}

UserRatingHistoryPerf? _ratingHistoryFromJson(Map<String, dynamic> json) =>
    _ratingHistoryFromPick(pick(json).required());

UserRatingHistoryPerf? _ratingHistoryFromPick(RequiredPick pick) {
  final perf = pick('name').asPerfOrNull();

  if (perf == null) {
    return null;
  }

  return UserRatingHistoryPerf(
    perf: perf,
    points: pick('points').asListOrThrow((point) {
      final values = point.asListOrThrow((point) => point.asIntOrThrow());
      return UserRatingHistoryPoint(
        date: DateTime.utc(values[0], values[1] + 1, values[2]),
        elo: values[3],
      );
    }).toIList(),
  );
}

// --
IList<LightUser> _autocompleteFromJson(Map<String, dynamic> json) =>
    _autocompleteFromPick(pick(json).required());

IList<LightUser> _autocompleteFromPick(RequiredPick pick) {
  return pick('result').asListOrThrow((userPick) => userPick.asLightUserOrThrow()).toIList();
}

UserActivity _userActivityFromJson(Map<String, dynamic> json) =>
    _userActivityFromPick(pick(json).required());

UserActivity _userActivityFromPick(RequiredPick pick) {
  final receivedGamesMap = pick('games').asMapOrEmpty<String, Map<String, dynamic>>();

  final games = IMap({
    for (final entry in receivedGamesMap.entries)
      if (Perf.nameMap.containsKey(entry.key))
        Perf.nameMap.get(entry.key)!: UserActivityScore.fromJson(entry.value),
  });

  final correspondenceEnds = IMap({
    for (final entry in pick(
      'correspondenceEnds',
    ).asMapOrEmpty<String, Map<String, dynamic>>().entries)
      if (Perf.nameMap.containsKey(entry.key))
        Perf.nameMap.get(entry.key)!: UserActivityScore.fromJson(
          entry.value['score'] as Map<String, dynamic>,
        ),
  });

  final bestTour = pick(
    'tournaments',
    'best',
  ).asListOrNull((p0) => UserActivityTournament.fromPick(p0));

  return UserActivity(
    startTime: pick('interval', 'start').asDateTimeFromMillisecondsOrThrow(),
    endTime: pick('interval', 'end').asDateTimeFromMillisecondsOrThrow(),
    games: games.isEmpty ? null : games,
    followInNb: pick('follows', 'in', 'nb').asIntOrNull(),
    followOutNb: pick('follows', 'in', 'nb').asIntOrNull(),
    tournamentNb: pick('tournaments', 'nb').asIntOrNull(),
    bestTournament: bestTour?.firstOrNull,
    puzzles: pick('puzzles', 'score').letOrNull(UserActivityScore.fromPick),
    streak: pick('streak').letOrNull(UserActivityStreak.fromPick),
    storm: pick('storm').letOrNull(UserActivityStreak.fromPick),
    correspondenceEnds: correspondenceEnds.isEmpty ? null : correspondenceEnds,
    correspondenceMovesNb: pick('correspondenceMoves', 'nb').asIntOrNull(),
    correspondenceGamesNb: pick(
      'correspondenceMoves',
      'games',
    ).asListOrNull((p) => p('id').asStringOrThrow())?.length,
  );
}

// --
UserPerfStats _userPerfStatsFromJson(Map<String, dynamic> json) =>
    _userPerfStatsFromPick(pick(json).required());

UserPerfStats _userPerfStatsFromPick(RequiredPick pick) {
  final perf = pick('perf');
  final stat = pick('stat');

  final lowest = stat('lowest');
  final highest = stat('highest');
  final count = stat('count');
  final resultStreak = stat('resultStreak');
  final playStreak = stat('playStreak');

  return UserPerfStats(
    rating: perf('glicko', 'rating').asDoubleOrThrow(),
    deviation: perf('glicko', 'deviation').asDoubleOrThrow(),
    provisional: perf('glicko', 'provisional').asBoolOrNull(),
    progress: perf('progress').asIntOrThrow(),
    rank: pick('rank').asIntOrNull(),
    percentile: pick('percentile').asDoubleOrNull(),
    totalGames: count('all').asIntOrThrow(),
    berserkGames: count('berserk').asIntOrThrow(),
    tournamentGames: count('tour').asIntOrThrow(),
    ratedGames: count('rated').asIntOrThrow(),
    wonGames: count('win').asIntOrThrow(),
    lostGames: count('loss').asIntOrThrow(),
    drawnGames: count('draw').asIntOrThrow(),
    disconnections: count('disconnects').asIntOrThrow(),
    avgOpponent: count('opAvg').asDoubleOrNull(),
    timePlayed: count('seconds').asDurationFromSecondsOrThrow(),
    lowestRating: lowest('int').asIntOrNull(),
    lowestRatingGame: lowest.letOrNull(_userPerfGameFromPick),
    highestRating: highest('int').asIntOrNull(),
    highestRatingGame: highest.letOrNull(_userPerfGameFromPick),
    curWinStreak: resultStreak('win', 'cur').letOrNull((p) => _userStreakFromPick(p, 'win')),
    maxWinStreak: resultStreak('win', 'max').letOrNull((p) => _userStreakFromPick(p, 'win')),
    curLossStreak: resultStreak('loss', 'cur').letOrNull((p) => _userStreakFromPick(p, 'loss')),
    maxLossStreak: resultStreak('loss', 'max').letOrNull((p) => _userStreakFromPick(p, 'loss')),
    curPlayStreak: playStreak('nb', 'cur').letOrNull((p) => _userStreakFromPick(p, 'nb')),
    maxPlayStreak: playStreak('nb', 'max').letOrNull((p) => _userStreakFromPick(p, 'nb')),
    curTimeStreak: playStreak('time', 'cur').letOrNull((p) => _userStreakFromPick(p, 'time')),
    maxTimeStreak: playStreak('time', 'max').letOrNull((p) => _userStreakFromPick(p, 'time')),
    worstLosses: IList(stat('worstLosses', 'results').asListOrNull(_userPerfGameFromPick)),
    bestWins: IList(stat('bestWins', 'results').asListOrNull(_userPerfGameFromPick)),
  );
}

UserStreak _userStreakFromPick(RequiredPick pick, String type) {
  final value = pick('v');
  final isValueEmpty = value.asIntOrThrow() == 0;
  final startGame = pick('from').letOrNull(_userPerfGameFromPick);
  final endGame = pick('to').letOrNull(_userPerfGameFromPick);

  switch (type) {
    case 'time':
      return UserStreak.timeStreak(
        timePlayed: value.asDurationFromSecondsOrThrow(),
        isValueEmpty: isValueEmpty,
        startGame: startGame,
        endGame: endGame,
      );
    case 'win':
    case 'loss':
    case 'nb':
      return UserStreak.gameStreak(
        gamesPlayed: value.asIntOrThrow(),
        isValueEmpty: isValueEmpty,
        startGame: startGame,
        endGame: endGame,
      );
    default:
      throw PickException.fromPick(pick, "unknown streak type '$type'");
  }
}

UserPerfGame _userPerfGameFromPick(RequiredPick pick) {
  final opId = pick('opId');

  return UserPerfGame(
    finishedAt: pick('at').asDateTimeOrThrow(),
    gameId: pick('gameId').asGameIdOrThrow(),
    opponentRating: pick('opRating').asIntOrNull(),
    opponentId: opId('id').asStringOrNull(),
    opponentName: opId('name').asStringOrNull(),
    opponentTitle: opId('title').asStringOrNull(),
  );
}

Leaderboard _leaderboardFromJson(Map<String, dynamic> json) =>
    _leaderBoardFromPick(pick(json).required());

Leaderboard _leaderBoardFromPick(RequiredPick pick) {
  return Leaderboard(
    bullet: pick('bullet').asListOrEmpty(_leaderboardUserFromPick),
    blitz: pick('blitz').asListOrEmpty(_leaderboardUserFromPick),
    rapid: pick('rapid').asListOrEmpty(_leaderboardUserFromPick),
    classical: pick('classical').asListOrEmpty(_leaderboardUserFromPick),
    ultrabullet: pick('ultraBullet').asListOrEmpty(_leaderboardUserFromPick),
    crazyhouse: pick('crazyhouse').asListOrEmpty(_leaderboardUserFromPick),
    chess960: pick('chess960').asListOrEmpty(_leaderboardUserFromPick),
    kingOfThehill: pick('kingOfTheHill').asListOrEmpty(_leaderboardUserFromPick),
    threeCheck: pick('threeCheck').asListOrEmpty(_leaderboardUserFromPick),
    antichess: pick('antichess').asListOrEmpty(_leaderboardUserFromPick),
    atomic: pick('atomic').asListOrEmpty(_leaderboardUserFromPick),
    horde: pick('horde').asListOrEmpty(_leaderboardUserFromPick),
    racingKings: pick('racingKings').asListOrEmpty(_leaderboardUserFromPick),
  );
}

LeaderboardUser _leaderboardUserFromPick(RequiredPick pick) {
  final prefMap = pick('perfs').asMapOrThrow<String, Map<String, dynamic>>();

  return LeaderboardUser(
    id: pick('id').asUserIdOrThrow(),
    username: pick('username').asStringOrThrow(),
    title: pick('title').asStringOrNull(),
    flair: pick('flair').asStringOrNull(),
    patronColor: pick('patronColor').asIntOrNull(),
    online: pick('online').asBoolOrNull(),
    rating: pick('perfs')
        .letOrThrow((perfsPick) => perfsPick(prefMap.keys.first, 'rating'))
        .asIntOrThrow(),
    progress: pick('perfs')
        .letOrThrow((prefsPick) => prefsPick(prefMap.keys.first, 'progress'))
        .asIntOrThrow(),
  );
}

IMap<Perf, LeaderboardUser> _top1FromJson(Map<String, dynamic> json) {
  final map = pick(json).asMapOrEmpty<String, Map<String, dynamic>>();
  return IMap({
    for (final entry in map.entries)
      if (Perf.nameMap.containsKey(entry.key))
        Perf.nameMap.get(entry.key)!: _top1userFromPick(
          pick(map[entry.key]).required(),
          Perf.nameMap.get(entry.key)!,
        ),
  });
}

LeaderboardUser _top1userFromPick(RequiredPick pick, Perf perf) {
  return LeaderboardUser(
    id: pick('id').asUserIdOrThrow(),
    username: pick('username').asStringOrThrow(),
    title: pick('title').asStringOrNull(),
    flair: pick('flair').asStringOrNull(),
    patronColor: pick('patronColor').asIntOrNull(),
    rating: pick('perfs', perf.name, 'rating').asIntOrThrow(),
    progress: pick('perfs', perf.name, 'progress').asIntOrThrow(),
  );
}
