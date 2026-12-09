import 'package:deep_pick/deep_pick.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/user/profile.dart';
import 'package:lichess_mobile/src/styles/icon_extensions.dart';
import 'package:lichess_mobile/src/utils/json.dart';
import 'package:material_ui/material_ui.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@Freezed(fromJson: true, toJson: true)
sealed class const LightUser._() with _$LightUser {
  const factory({
    required UserId id,
    required String name,
    String? title,
    String? flair,

    /// A color code selected by the patron user.
    ///
    /// Ranges from 1 to 10, higher is better.
    int? patronColor,
    bool? isOnline,
  }) = _LightUser;

  bool get isPatron => patronColor != null;

  bool get isBot => title == 'BOT';

  factory fromJson(Map<String, dynamic> json) => _$LightUserFromJson(json);
}

extension LightUserExtension on Pick {
  LightUser asLightUserOrThrow() {
    final requiredPick = this.required();
    final value = requiredPick.value;
    if (value is LightUser) {
      return value;
    }
    if (value is Map<String, dynamic>) {
      final name =
          requiredPick('username').asStringOrNull() ?? requiredPick('name').asStringOrThrow();

      // If the id is not present, we assume the user is identified by their name.
      final id = requiredPick('id').asUserIdOrNull() ?? UserId.fromUserName(name);

      return LightUser(
        id: id,
        name: name,
        title: requiredPick('title').asStringOrNull(),
        flair: requiredPick('flair').asStringOrNull(),
        patronColor: requiredPick('patronColor').asIntOrNull(),
        isOnline: requiredPick('online').asBoolOrNull(),
      );
    }
    throw PickException.fromPick(this, "can't be casted to LightUser");
  }

  LightUser? asLightUserOrNull() {
    if (value == null) return null;
    try {
      return asLightUserOrThrow();
    } catch (_) {
      return null;
    }
  }
}

@freezed
sealed class TemporaryBan with _$TemporaryBan {
  const factory({required DateTime date, required Duration duration}) = _TemporaryBan;
}

@freezed
sealed class const User._() with _$User {
  const factory({
    required UserId id,
    required String username,
    String? title,
    String? flair,
    bool? isPatron,
    int? patronColor,
    bool? disabled,
    bool? tosViolation,

    /// If true it means a BOT account is verified and can be featured
    bool? verified,
    DateTime? createdAt,
    DateTime? seenAt,
    required IMap<Perf, UserPerf> perfs,
    PlayTime? playTime,
    Profile? profile,
    UserGameCount? count,
    bool? followable,
    bool? following,
    bool? blocking,
    bool? canChallenge,
    bool? kid,
    TemporaryBan? playban,
  }) = _User;

  LightUser get lightUser =>
      LightUser(id: id, name: username, title: title, patronColor: patronColor, flair: flair);

  bool get isBot => title == 'BOT';

  factory fromServerJson(Map<String, dynamic> json) => User.fromPick(pick(json).required());

  factory fromPick(RequiredPick pick) {
    final receivedPerfsMap = pick('perfs').asMapOrEmpty<String, Map<String, dynamic>>();
    return User(
      id: pick('id').asUserIdOrThrow(),
      username: pick('username').asStringOrThrow(),
      title: pick('title').asStringOrNull(),
      flair: pick('flair').asStringOrNull(),
      patronColor: pick('patronColor').asIntOrNull(),
      disabled: pick('disabled').asBoolOrNull(),
      tosViolation: pick('tosViolation').asBoolOrNull(),
      verified: pick('verified').asBoolOrNull(),
      createdAt: pick('createdAt').asDateTimeFromMillisecondsOrNull(),
      seenAt: pick('seenAt').asDateTimeFromMillisecondsOrNull(),
      playTime: pick('playTime').letOrNull(PlayTime.fromPick),
      profile: pick('profile').letOrNull(Profile.fromPick),
      count: pick('count').letOrNull(UserGameCount.fromPick),
      perfs: IMap({
        for (final entry in receivedPerfsMap.entries)
          if (Perf.nameMap.containsKey(entry.key))
            Perf.nameMap.get(entry.key)!: (['storm', 'streak'].contains(entry.key))
                ? UserPerf.fromJsonStreak(entry.value)
                : UserPerf.fromJson(entry.value),
      }),
      followable: pick('followable').asBoolOrNull(),
      following: pick('following').asBoolOrNull(),
      blocking: pick('blocking').asBoolOrNull(),
      canChallenge: pick('canChallenge').asBoolOrNull(),
      kid: pick('kid').asBoolOrNull(),
      playban: pick('playban').letOrNull((p) {
        return TemporaryBan(
          date: p('date').asDateTimeFromMillisecondsOrThrow(),
          duration: p('mins').asDurationFromMinutesOrThrow(),
        );
      }),
    );
  }

  String get initials => accountInitials(username: username, realName: profile?.realName);
}

/// The initials shown by the avatar of an account: those of its [realName] if it has one, otherwise
/// the first letter of its [username].
String accountInitials({required String username, String? realName}) {
  final initials = (realName ?? '')
      .split(' ')
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word.characters.first)
      .join();
  return (initials.isNotEmpty ? initials : username[0]).toUpperCase();
}

@freezed
sealed class UserGameCount with _$UserGameCount {
  const factory({
    required int all,
    required int win,
    required int draw,
    required int loss,
    // TODO(#454): enable rest of fields when needed for filtering
    // required int rated,
    // required int ai,
    // required int drawH,
    // required int winH,
    // required int lossH,
    required int bookmark,
    // required int playing,
    // required int imported,
    // required int me,
  }) = _UserGameCount;

  factory fromJson(Map<String, dynamic> json) => UserGameCount.fromPick(pick(json).required());

  factory fromPick(RequiredPick pick) => UserGameCount(
    all: pick('all').asIntOrThrow(),
    win: pick('win').asIntOrThrow(),
    draw: pick('draw').asIntOrThrow(),
    loss: pick('loss').asIntOrThrow(),
    // TODO(#454): enable rest of fields when needed for filtering
    // rated: pick('rated').asIntOrThrow(),
    // ai: pick('ai').asIntOrThrow(),
    // drawH: pick('drawH').asIntOrThrow(),
    // winH: pick('winH').asIntOrThrow(),
    // lossH: pick('lossH').asIntOrThrow(),
    bookmark: pick('bookmark').asIntOrThrow(),
    // playing: pick('playing').asIntOrThrow(),
    // imported: pick('import').asIntOrThrow(),
    // me: pick('me').asIntOrThrow(),
  );
}

@freezed
sealed class PlayTime with _$PlayTime {
  const factory({required Duration total, required Duration tv}) = _PlayTime;

  factory fromJson(Map<String, dynamic> json) => PlayTime.fromPick(pick(json).required());

  factory fromPick(RequiredPick pick) {
    return PlayTime(
      total: pick('total').asDurationFromSecondsOrThrow(),
      tv: pick('tv').asDurationFromSecondsOrThrow(),
    );
  }
}

@freezed
sealed class const UserPerf._() with _$UserPerf {
  const factory({
    required int rating,
    required int ratingDeviation,
    required int progression,
    int? games,
    int? runs,
    bool? provisional,
  }) = _UserPerf;

  factory fromJson(Map<String, dynamic> json) => UserPerf.fromPick(pick(json).required());

  factory fromPick(RequiredPick pick) => UserPerf(
    rating: pick('rating').asIntOrThrow(),
    ratingDeviation: pick('rd').asIntOrThrow(),
    progression: pick('prog').asIntOrThrow(),
    games: pick('games').asIntOrNull(),
    runs: pick('runs').asIntOrNull(),
    provisional: pick('prov').asBoolOrNull(),
  );

  factory fromJsonStreak(Map<String, dynamic> json) => UserPerf(
    rating: UserActivityStreak.fromJson(json).score,
    ratingDeviation: 0,
    progression: 0,
    runs: UserActivityStreak.fromJson(json).runs,
    provisional: null,
  );

  int get numberOfGamesOrRuns => games ?? runs ?? 0;
}

@freezed
sealed class UserStatus with _$UserStatus {
  const factory({required UserId id, required String name, bool? online, bool? playing}) =
      _UserStatus;

  factory fromJson(Map<String, dynamic> json) => UserStatus.fromPick(pick(json).required());

  factory fromPick(RequiredPick pick) => UserStatus(
    id: pick('id').asUserIdOrThrow(),
    name: pick('name').asStringOrThrow(),
    online: pick('online').asBoolOrNull(),
    playing: pick('playing').asBoolOrNull(),
  );
}

@freezed
sealed class UserActivityTournament with _$UserActivityTournament {
  const factory({
    required String id,
    required String name,
    required int nbGames,
    required int score,
    required int rank,
    required int rankPercent,
  }) = _UserActivityTournament;

  factory fromJson(Map<String, dynamic> json) =>
      UserActivityTournament.fromPick(pick(json).required());

  factory fromPick(RequiredPick pick) => UserActivityTournament(
    id: pick('tournament', 'id').asStringOrThrow(),
    name: pick('tournament', 'name').asStringOrThrow(),
    nbGames: pick('nbGames').asIntOrThrow(),
    score: pick('score').asIntOrThrow(),
    rank: pick('rank').asIntOrThrow(),
    rankPercent: pick('rankPercent').asIntOrThrow(),
  );
}

@freezed
sealed class UserActivityStreak with _$UserActivityStreak {
  const factory({required int runs, required int score}) = _UserActivityStreak;

  factory fromJson(Map<String, dynamic> json) => UserActivityStreak.fromPick(pick(json).required());

  factory fromPick(RequiredPick pick) =>
      UserActivityStreak(runs: pick('runs').asIntOrThrow(), score: pick('score').asIntOrThrow());
}

@freezed
sealed class UserActivityScore with _$UserActivityScore {
  const factory({
    required int win,
    required int loss,
    required int draw,
    required int ratingBefore,
    required int ratingAfter,
  }) = _UserActivityScore;

  factory fromJson(Map<String, dynamic> json) => UserActivityScore.fromPick(pick(json).required());

  factory fromPick(RequiredPick pick) => UserActivityScore(
    win: pick('win').asIntOrThrow(),
    loss: pick('loss').asIntOrThrow(),
    draw: pick('draw').asIntOrThrow(),
    ratingBefore: pick('rp', 'before').asIntOrThrow(),
    ratingAfter: pick('rp', 'after').asIntOrThrow(),
  );
}

@freezed
sealed class const UserActivity._() with _$UserActivity {
  const factory({
    required DateTime startTime,
    required DateTime endTime,
    IMap<Perf, UserActivityScore>? games,
    int? followInNb,
    int? followOutNb,
    UserActivityTournament? bestTournament,
    int? tournamentNb,
    UserActivityScore? puzzles,
    UserActivityStreak? streak,
    UserActivityStreak? storm,
    IMap<Perf, UserActivityScore>? correspondenceEnds,
    int? correspondenceMovesNb,
    int? correspondenceGamesNb,
  }) = _UserActivity;

  bool get isEmpty =>
      games == null &&
      followInNb == null &&
      followOutNb == null &&
      tournamentNb == null &&
      bestTournament == null &&
      puzzles == null &&
      streak == null &&
      storm == null &&
      correspondenceEnds == null &&
      correspondenceMovesNb == null &&
      correspondenceGamesNb == null;

  bool get isNotEmpty => !isEmpty;
}

@freezed
sealed class UserPerfStats with _$UserPerfStats {
  const factory({
    required double rating,
    required double deviation,
    bool? provisional,
    required int totalGames,
    required int progress,
    int? rank,
    double? percentile,
    required int berserkGames,
    required int tournamentGames,
    required int ratedGames,
    required int wonGames,
    required int lostGames,
    required int drawnGames,
    required int disconnections,
    double? avgOpponent,
    required Duration timePlayed,
    int? lowestRating,
    UserPerfGame? lowestRatingGame,
    int? highestRating,
    UserPerfGame? highestRatingGame,
    UserStreak? curWinStreak,
    UserStreak? maxWinStreak,
    UserStreak? curLossStreak,
    UserStreak? maxLossStreak,
    UserStreak? curPlayStreak,
    UserStreak? maxPlayStreak,
    UserStreak? curTimeStreak,
    UserStreak? maxTimeStreak,
    IList<UserPerfGame>? worstLosses,
    IList<UserPerfGame>? bestWins,
  }) = _UserPerfStats;
}

@freezed
sealed class UserStreak with _$UserStreak {
  const factory gameStreak({
    required int gamesPlayed,
    required bool isValueEmpty,
    required UserPerfGame? startGame,
    required UserPerfGame? endGame,
  }) = UserGameStreak;

  const factory timeStreak({
    required Duration timePlayed,
    required bool isValueEmpty,
    required UserPerfGame? startGame,
    required UserPerfGame? endGame,
  }) = UserTimeStreak;
}

@freezed
sealed class const UserPerfGame._() with _$UserPerfGame {
  const factory({
    required DateTime finishedAt,
    required GameId gameId,
    int? opponentRating,
    String? opponentId,
    String? opponentName,
    String? opponentTitle,
  }) = _UserPerfGame;

  LightUser? get opponent => opponentId != null && opponentName != null
      ? LightUser(id: UserId(opponentId!), name: opponentName!, title: opponentTitle)
      : null;
}

@immutable
class const UserRatingHistoryPerf({
  required final Perf perf,
  required final IList<UserRatingHistoryPoint> points,
});

@immutable
class const UserRatingHistoryPoint({required final DateTime date, required final int elo});

@freezed
sealed class CrosstableMatchup with _$CrosstableMatchup {
  const factory({required IMap<UserId, double> users, required int nbGames}) = _CrosstableMatchup;

  factory fromJson(Map<String, dynamic> json) {
    return CrosstableMatchup.fromPick(pick(json).required());
  }

  factory fromPick(RequiredPick pick) => CrosstableMatchup(
    nbGames: pick('nbGames').asIntOrThrow(),
    users: pick('users')
        .asMapOrThrow<String, num>()
        .map((key, value) => MapEntry(UserId(key), value.toDouble()))
        .toIMap(),
  );
}

@freezed
sealed class Crosstable with _$Crosstable {
  const factory({
    required IMap<UserId, double> users,
    required int nbGames,
    CrosstableMatchup? matchup,
  }) = _Crosstable;

  factory fromJson(Map<String, dynamic> json) {
    return Crosstable.fromPick(pick(json).required());
  }

  factory fromPick(RequiredPick pick) => Crosstable(
    nbGames: pick('nbGames').asIntOrThrow(),
    users: pick('users')
        .asMapOrThrow<String, num>()
        .map((key, value) => MapEntry(UserId(key), value.toDouble()))
        .toIMap(),
    matchup: pick('matchup').letOrNull((matchupPick) {
      return CrosstableMatchup.fromPick(matchupPick.required());
    }),
  );
}

/// Perfs with enough rated games, sorted by game count descending.
///
/// This runs in every row of every scrolling user lists (leaderboards, search,
/// teams), so the filter + sort is memoized per map instance. [IMap] is
/// immutable, so instance identity implies value identity and the cached list
/// stays valid as long as the map is alive.
///
/// Expando uses a weak reference, ensuring that the cache is garbage collected
/// once the perf map is destroyed
final _sortedPerfsCache = Expando<List<Perf>>('sortedUserPerfs');

extension PerfsHelpers on IMap<Perf, UserPerf> {
  List<Perf> get sortedUserPerfs => _sortedPerfsCache[this] ??=
      Perf.values
          .where((element) {
            final p = this[element];
            return p != null && p.numberOfGamesOrRuns > 0 && p.ratingDeviation < kClueLessDeviation;
          })
          .toList(growable: false)
        ..sort((p1, p2) => this[p2]!.numberOfGamesOrRuns.compareTo(this[p1]!.numberOfGamesOrRuns));

  int? get displayRating => sortedUserPerfs.isEmpty ? null : this[sortedUserPerfs.first]?.rating;
  IconData? get displayIcon => sortedUserPerfs.isEmpty ? null : sortedUserPerfs.first.icon;
}
