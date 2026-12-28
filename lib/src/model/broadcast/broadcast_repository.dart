import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:dartchess/dartchess.dart';
import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_summary.dart';
import 'package:lichess_mobile/src/model/broadcast/broadcast.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/network/aggregator.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/utils/json.dart';

/// A provider for the [BroadcastRepository].
final broadcastRepositoryProvider = Provider<BroadcastRepository>((ref) {
  final client = ref.watch(lichessClientProvider);
  final aggregator = ref.watch(aggregatorProvider);
  return BroadcastRepository(client, aggregator);
}, name: 'BroadcastRepositoryProvider');

class BroadcastRepository(final LichessClient client, final Aggregator aggregator) {
  Future<BroadcastList> getBroadcasts({int page = 1}) {
    return aggregator.readJson(
      Uri(path: '/api/broadcast/top', queryParameters: {'page': page.toString()}),
      atomicMapper: broadcastListFromServerJson,
    );
  }

  Future<BroadcastSearchList> searchBroadcasts({required String searchTerm, int page = 1}) {
    return client.readJson(
      Uri(
        path: '/api/broadcast/search',
        queryParameters: {'q': searchTerm, 'page': page.toString()},
      ),
      mapper: _makeBroadcastSearchResponseFromJson,
    );
  }

  Future<BroadcastTournament> getTournament(BroadcastTournamentId broadcastTournamentId) {
    return client.readJson(
      Uri(path: 'api/broadcast/$broadcastTournamentId'),
      mapper: _makeTournamentFromJson,
    );
  }

  Future<BroadcastRoundResponse> getRound(BroadcastRoundId broadcastRoundId) {
    return client.readJson(
      Uri(path: 'api/broadcast/-/-/$broadcastRoundId'),
      // The path parameters with - are the broadcast tournament and round slugs
      // They are only used for SEO, so we can safely use - for these parameters
      mapper: _makeRoundWithGamesFromJson,
    );
  }

  ///https://github.com/lichess-org/lila/commit/babed07950fd2028be66128ff33ff3d34a0f291f
  Future<BroadcastGamePgnWithAnalysisSummary> getGamePgn(
    BroadcastRoundId roundId,
    BroadcastGameId gameId, {
    bool withAnalysisSummary = true,
  }) async {
    final queryParams = withAnalysisSummary ? {'analysisHeader': '1'} : null;
    final response = await client.readResponse(
      Uri(path: 'api/study/$roundId/$gameId.pgn', queryParameters: queryParams),
    );
    return (pgn: response.body, analysisSummary: readAnalysisSummaryFromHeader(response));
  }

  Future<IList<BroadcastPlayerWithOverallResult>> getPlayers(BroadcastTournamentId tournamentId) {
    return client.readJsonList(
      Uri(path: '/broadcast/$tournamentId/players'),
      mapper: _makePlayerWithOverallResultFromJson,
    );
  }

  Future<BroadcastPlayerWithGameResults> getPlayerResults(
    BroadcastTournamentId tournamentId,
    String playerId,
  ) {
    return client.readJson(
      Uri(path: 'broadcast/$tournamentId/players/$playerId'),
      mapper: _makePlayerWithGameResultsFromJson,
    );
  }

  Future<IList<BroadcastTeamMatch>> getTeamMatches(BroadcastRoundId roundId) {
    return client.readJson(
      Uri(path: 'broadcast/$roundId/teams'),
      mapper: (json) =>
          pick(json, 'table').asListOrThrow<BroadcastTeamMatch>(_teamMatchFromPick).toIList(),
    );
  }

  Future<IList<BroadcastTeamStanding>> getTeamStandings(BroadcastTournamentId tournamentId) {
    return client.readJsonList(
      Uri(path: 'broadcast/$tournamentId/teams/standings'),
      mapper: (json) => _teamStandingFromPick(pick(json).required()),
    );
  }

  Future<IList<Broadcast>> getCalendar({required int year, required int month}) async {
    final broadcasts = await client.readJsonList(
      Uri(path: '/api/broadcast/calendar/$year/$month'),
      mapper: (json) => _broadcastFromPick(pick(json).required()),
    );
    final sorted = broadcasts.toList(growable: false)
      ..sort((a, b) {
        final aStart = a.round.startsAt;
        final bStart = b.round.startsAt;
        if (aStart == null) return bStart == null ? 0 : 1;
        if (bStart == null) return -1;
        return aStart.compareTo(bStart);
      });
    return sorted.toIList();
  }

  /// Subscribes to, or unsubscribes from, a tournament.
  ///
  /// Subscribers get a notification when each round of the tournament starts.
  Future<void> setSubscribed(BroadcastTournamentId tournamentId, bool subscribed) async {
    await client.postRead(
      Uri(
        path: '/broadcast/$tournamentId/subscribe',
        queryParameters: {'set': subscribed.toString()},
      ),
    );
  }

  /// Follows, or unfollows, a FIDE player.
  ///
  /// Followers get a notification when the player starts a game in an official broadcast.
  Future<void> setFollowingPlayer(FideId fideId, bool following) async {
    final url = Uri(
      path: '/fide/$fideId/follow',
      queryParameters: {'follow': following.toString()},
    );
    // TODO: remove, temporary logging to debug FIDE player follow errors.
    final response = await client.post(url);
    final body = response.body;
    debugPrint(
      'POST $url -> ${response.statusCode}, '
      'server: ${response.headers['server']}, '
      'cf-mitigated: ${response.headers['cf-mitigated']}, '
      'cf-ray: ${response.headers['cf-ray']}, '
      'content-type: ${response.headers['content-type']}, '
      'body: ${body.length > 500 ? '${body.substring(0, 500)}…' : body}',
    );
    if (response.statusCode >= 400) {
      throw ServerException(response.statusCode, 'Request to $url failed', url, null);
    }
  }
}

BroadcastList broadcastListFromServerJson(Map<String, dynamic> json) {
  return (
    active: pick(json, 'active').asListOrThrow(_broadcastFromPick).toIList(),
    past: pick(json, 'past', 'currentPageResults').asListOrThrow(_broadcastFromPick).toIList(),
    nextPage: pick(json, 'past', 'nextPage').asIntOrNull(),
  );
}

BroadcastSearchList _makeBroadcastSearchResponseFromJson(Map<String, dynamic> json) {
  return (
    broadcasts: pick(json, 'currentPageResults').asListOrThrow(_broadcastFromPick).toIList(),
    nextPage: pick(json, 'nextPage').asIntOrNull(),
  );
}

Broadcast _broadcastFromPick(RequiredPick pick) {
  final roundId = pick('round', 'id').asBroadcastRoundIdOrThrow();

  return Broadcast(
    tour: _tournamentDataFromPick(pick('tour').required()),
    round: _roundFromPick(pick('round').required()),
    group: pick('group').asStringOrNull(),
    roundToLinkId: pick('roundToLink', 'id').asBroadcastRoundIdOrNull() ?? roundId,
  );
}

BroadcastTournamentData _tournamentDataFromPick(RequiredPick pick) => BroadcastTournamentData(
  id: pick('id').asBroadcastTournamentIdOrThrow(),
  name: pick('name').asStringOrThrow(),
  slug: pick('slug').asStringOrThrow(),
  tier: pick('tier').asIntOrNull(),
  imageUrl: pick('image').asStringOrNull(),
  description: pick('description').asStringOrNull(),
  teamTable: pick('teamTable').asBoolOrFalse(),
  showTeamScores: pick('showTeamScores').asBoolOrFalse(),
  information: (
    format: pick('info', 'format').asStringOrNull(),
    timeControl: pick('info', 'tc').asStringOrNull(),
    fideTC: pick('info', 'fideTC').letOrNull(_fideTCFromString),
    players: pick('info', 'players').asStringOrNull(),
    location: pick('info', 'location').asStringOrNull(),
    dates: pick('dates').letOrNull(
      (pick) => (
        startsAt: pick(0).asDateTimeFromMillisecondsOrThrow(),
        endsAt: pick(1).asDateTimeFromMillisecondsOrNull(),
      ),
    ),
    website: pick('info', 'website').letOrNull((p) => Uri.tryParse(p.asStringOrThrow())),
    standings: pick('info', 'standings').letOrNull((p) => Uri.tryParse(p.asStringOrThrow())),
    regulations: pick('info', 'regulations').letOrNull((p) => Uri.tryParse(p.asStringOrThrow())),
  ),
);

BroadcastTournament _makeTournamentFromJson(Map<String, dynamic> json) {
  return BroadcastTournament(
    data: _tournamentDataFromPick(pick(json, 'tour').required()),
    rounds: pick(json, 'rounds').asListOrThrow(_roundFromPick).toIList(),
    defaultRoundId: pick(json, 'defaultRoundId').asBroadcastRoundIdOrThrow(),
    group: pick(json, 'group', 'tours').asListOrNull(_tournamentGroupFromPick)?.toIList(),
    photos: _photosFromJson(json),
  );
}

BroadcastTournamentGroup _tournamentGroupFromPick(RequiredPick pick) {
  final id = pick('id').asBroadcastTournamentIdOrThrow();
  final name = pick('name').asStringOrThrow();
  final active = pick('active').asBoolOrFalse();
  final live = pick('live').asBoolOrFalse();

  return (id: id, name: name, active: active, live: live);
}

BroadcastCustomPointsPerColor _customPointsPerColorFromPick(RequiredPick pick) =>
    (win: pick('win').asDoubleOrThrow(), draw: pick('draw').asDoubleOrThrow());

BroadcastCustomScoring _customScoringFromPick(RequiredPick pick) => {
  Side.white: _customPointsPerColorFromPick(pick('white').required()),
  Side.black: _customPointsPerColorFromPick(pick('black').required()),
}.lock;

BroadcastRound _roundFromPick(RequiredPick pick) {
  final live = pick('ongoing').asBoolOrFalse();
  final finished = pick('finished').asBoolOrFalse();
  final status = live
      ? RoundStatus.live
      : finished
      ? RoundStatus.finished
      : RoundStatus.upcoming;

  return BroadcastRound(
    id: pick('id').asBroadcastRoundIdOrThrow(),
    name: pick('name').asStringOrThrow(),
    slug: pick('slug').asStringOrThrow(),
    status: status,
    startsAt: pick('startsAt').asDateTimeFromMillisecondsOrNull(),
    finishedAt: pick('finishedAt').asDateTimeFromMillisecondsOrNull(),
    startsAfterPrevious: pick('startsAfterPrevious').asBoolOrFalse(),
    customScoring: pick('customScoring').letOrNull(_customScoringFromPick),
  );
}

BroadcastPhotos? _photosFromJson(Map<String, dynamic> json) {
  final rawPhotos = pick(json, 'photos').asMapOrNull<String, Map<String, dynamic>>();
  if (rawPhotos == null) return null;
  return IMap.fromEntries([
    for (final MapEntry(:key, :value) in rawPhotos.entries)
      if (value['small'] case final String small)
        if (value['medium'] case final String medium)
          MapEntry<FideId, BroadcastPhoto>(FideId(int.parse(key)), (
            smallUrl: small,
            mediumUrl: medium,
            // credit: value['credit']!,
          )),
  ]);
}

BroadcastRoundResponse _makeRoundWithGamesFromJson(Map<String, dynamic> json) {
  final groupName = pick(json, 'group', 'name').asStringOrNull();
  final group = pick(json, 'group', 'tours').asListOrNull(_tournamentGroupFromPick)?.toIList();
  final tournament = pick(json, 'tour').required();
  final roundPick = pick(json, 'round').required();
  final games = pick(json, 'games').required();
  final pinnedComment = pick(json, 'study', 'pinnedComment').asStringOrNull();

  return (
    groupName: groupName,
    group: group,
    tournament: _tournamentDataFromPick(tournament),
    round: _roundFromPick(roundPick).copyWith(pinnedComment: pinnedComment),
    games: _gamesFromPick(games),
    photos: _photosFromJson(json),
    isSubscribed: pick(json, 'isSubscribed').asBoolOrNull(),
  );
}

BroadcastRoundGames _gamesFromPick(RequiredPick pick) =>
    IMap.fromEntries(pick.asListOrThrow(gameFromPick));

MapEntry<BroadcastGameId, BroadcastGame> gameFromPick(RequiredPick pick) {
  final stringStatus = pick('status').asStringOrNull();

  final status = BroadcastResult.resultFromString(stringStatus);

  /// The amount of time that the player whose turn it is has been thinking since his last move
  final thinkTime = pick('thinkTime').asDurationFromSecondsOrNull();
  final fen = pick('fen').asStringOrNull() ?? Variant.standard.initialPosition.fen;
  final playingSide = Setup.parseFen(fen).turn;

  return MapEntry(
    pick('id').asBroadcastGameIdOrThrow(),
    BroadcastGame(
      id: pick('id').asBroadcastGameIdOrThrow(),
      players: IMap({
        Side.white: _playerWithClockFromPick(
          pick('players', 0).required(),
          isPlaying: playingSide == Side.white,
          thinkTime: thinkTime,
        ),
        Side.black: _playerWithClockFromPick(
          pick('players', 1).required(),
          isPlaying: playingSide == Side.black,
          thinkTime: thinkTime,
        ),
      }),
      fen: pick('fen').asStringOrNull() ?? Variant.standard.initialPosition.fen,
      lastMove: pick('lastMove').asUciMoveOrNull(),
      thinkTime: thinkTime,
      status: status,
      updatedClockAt: clock.now(),
    ),
  );
}

BroadcastPlayer _playerFromPick(RequiredPick pick) {
  return BroadcastPlayer(
    name: pick('name').asStringOrNull(),
    title: pick('title').asStringOrNull(),
    rating: pick('rating').asIntOrNull(),
    federation: pick('fed').asFederationIdOrNull(),
    fideId: pick('fideId').asFideIdOrNull(),
    team: pick('team').asStringOrNull(),
  );
}

BroadcastPlayerWithClock _playerWithClockFromPick(
  RequiredPick pick, {
  required bool isPlaying,
  required Duration? thinkTime,
}) {
  final player = _playerFromPick(pick);
  final clock = pick('clock').asDurationFromCentiSecondsOrNull();
  final updatedClock = clock != null && isPlaying ? clock - (thinkTime ?? Duration.zero) : clock;

  return BroadcastPlayerWithClock(
    player: player,
    clock: (updatedClock?.isNegative ?? false) ? Duration.zero : updatedClock,
  );
}

BroadcastPlayerWithOverallResult _makePlayerWithOverallResultFromJson(Map<String, dynamic> json) {
  return _playerWithOverallResultFromPick(pick(json).required());
}

BroadcastPlayerWithOverallResult _playerWithOverallResultFromPick(RequiredPick pick) {
  final player = _playerFromPick(pick);

  return BroadcastPlayerWithOverallResult(
    player: player,
    played: pick('played').asIntOrThrow(),
    score: pick('score').asDoubleOrNull(),
    rank: pick('rank').asIntOrNull(),
    ratingsMap: pick('ratingsMap').letOrNull(_pickStats),
    ratingDiffs: pick('ratingDiffs').letOrNull(_pickStats),
    performances: pick('performances').letOrNull(_pickPerformance),
    tieBreaks: pick('tiebreaks').asListOrNull(_tieBreakDetailFromPick)?.toIList(),
    team: pick('team').asStringOrNull(),
  );
}

BroadcastTieBreakDetail _tieBreakDetailFromPick(RequiredPick pick) {
  return (
    extendedCode: pick('extendedCode').asStringOrThrow(),
    description: pick('description').asStringOrThrow(),
    points: pick('points').asDoubleOrThrow(),
  );
}

BroadcastPlayerWithGameResults _makePlayerWithGameResultsFromJson(Map<String, dynamic> json) {
  return (
    playerWithOverallResult: _playerWithOverallResultFromPick(pick(json).required()),
    fideData: _fideDataFromPick(pick(json, 'fide')),
    games: pick(json, 'games').asListOrThrow(_playerGameResultFromPick).toIList(),
    isFollowing: pick(json, 'fide', 'follow').asBoolOrNull(),
  );
}

BroadcastFideData _fideDataFromPick(Pick pick) {
  return (
    ratings: pick('ratings').letOrNull(_pickStats) ?? const IMap.empty(),
    birthYear: pick('year').asIntOrNull(),
  );
}

BroadcastFideTC _fideTCFromString(RequiredPick pick) {
  final tc = pick.asStringOrNull();
  final fideTC = BroadcastFideTC.values.firstWhereOrNull((fideTC) => fideTC.name == tc);
  if (fideTC == null) throw PickException('Unknown FIDE time control: $tc');
  return fideTC;
}

IMap<BroadcastFideTC, T> _byFideTC<T>(RequiredPick pick, T? Function(RequiredPick) mapper) {
  return Map.fromEntries(
    BroadcastFideTC.values.map((fideTC) {
      final value = pick(fideTC.name).letOrNull(mapper);
      if (value != null) return MapEntry(fideTC, value);
    }).nonNulls,
  ).lock;
}

StatByFideTC _pickStats(RequiredPick pick) {
  return _byFideTC(pick, (p) => p.asIntOrNull());
}

BroadcastPlayerPerformance? _performanceFromPick(RequiredPick pick) {
  final rating = pick('rating').asIntOrNull();
  final isUncertain = pick('isUncertain').asBoolOrFalse();
  if (rating == null) return null;
  return (rating: rating, isUncertain: isUncertain);
}

BroadcastPlayerPerformanceByTC _pickPerformance(RequiredPick pick) {
  return _byFideTC(pick, _performanceFromPick);
}

BroadcastPlayerGameResult _playerGameResultFromPick(RequiredPick pick) {
  final pointsString = pick('points').asStringOrNull();
  BroadcastPoints? points;
  if (pointsString == '1') {
    points = BroadcastPoints.one;
  } else if (pointsString == '1/2') {
    points = BroadcastPoints.half;
  } else if (pointsString == '0') {
    points = BroadcastPoints.zero;
  }

  return BroadcastPlayerGameResult(
    roundId: pick('round').asBroadcastRoundIdOrThrow(),
    gameId: pick('id').asBroadcastGameIdOrThrow(),
    color: pick('color').asSideOrThrow(),
    fideTC: _fideTCFromString(pick('fideTC').required()),
    ratingDiff: pick('ratingDiff').asIntOrNull(),
    points: points,
    customPoints: pick('customPoints').asDoubleOrNull(),
    opponent: _playerFromPick(pick('opponent').required()),
    ongoing: pick('ongoing').asBoolOrNull() ?? false,
  );
}

BroadcastTeamMatch _teamMatchFromPick(RequiredPick pick) {
  final teams = pick('teams').asListOrThrow(_teamFromPick).toIList();
  if (teams.length != 2) {
    throw FormatException('Expected exactly 2 teams in a match, got ${teams.length}');
  }
  return BroadcastTeamMatch(
    team1: teams[0],
    team2: teams[1],
    games: pick('games').asListOrThrow(_teamGameFromPick).toIList(),
  );
}

BroadcastTeam _teamFromPick(RequiredPick pick) {
  return BroadcastTeam(
    name: pick('name').asStringOrThrow(),
    points: pick('points').asDoubleOrThrow(),
  );
}

BroadcastTeamGame _teamGameFromPick(RequiredPick pick) {
  return BroadcastTeamGame(
    id: pick('id').asBroadcastGameIdOrThrow(),
    pov: pick('pov').asSideOrThrow(),
  );
}

BroadcastTeamStanding _teamStandingFromPick(RequiredPick pick) {
  return BroadcastTeamStanding(
    name: pick('name').asStringOrThrow(),
    mp: pick('mp').asDoubleOrThrow(),
    gp: pick('gp').asDoubleOrThrow(),
    matches: pick('matches').asListOrEmpty(_teamStandingMatchFromPick).toIList(),
    players: pick('players').asListOrEmpty(_playerWithOverallResultFromPick).toIList(),
    averageRating: pick('averageRating').asIntOrNull(),
  );
}

BroadcastTeamStandingMatch _teamStandingMatchFromPick(RequiredPick pick) {
  return BroadcastTeamStandingMatch(
    roundId: pick('roundId').asBroadcastRoundIdOrThrow(),
    opponent: pick('opponent').asStringOrThrow(),
    points: pick('points').asStringOrNull(),
    mp: pick('mp').asDoubleOrNull(),
    gp: pick('gp').asDoubleOrNull(),
  );
}
