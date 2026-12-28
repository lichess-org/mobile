import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:meta/meta.dart';

/// How the move evaluations for a cached game digest were obtained.
enum TutorEvalSource() {
  none,
  server,
  local;

  static TutorEvalSource fromName(String? value) => switch (value) {
    'server' => .server,
    'local' => .local,
    _ => .none,
  };
}

/// Game phase bucket used across phase, clock, and Explore matrix stats.
enum TutorGamePhase() {
  opening,
  middlegame,
  endgame;

  String get label => switch (this) {
    .opening => 'Opening',
    .middlegame => 'Middlegame',
    .endgame => 'Endgame',
  };

  static TutorGamePhase fromName(String? value) => switch (value) {
    'middlegame' => .middlegame,
    'endgame' => .endgame,
    _ => .opening,
  };
}

/// Outcome of a game from the profiled user's perspective.
enum TutorGameOutcome() {
  win,
  draw,
  loss;

  String get label => switch (this) {
    .win => 'Win',
    .draw => 'Draw',
    .loss => 'Loss',
  };

  double get score => switch (this) {
    .win => 1.0,
    .draw => 0.5,
    .loss => 0.0,
  };

  static TutorGameOutcome fromName(String? value) => switch (value) {
    'win' => .win,
    'loss' => .loss,
    _ => .draw,
  };
}

/// Castling choice of the profiled user in a game.
enum TutorCastlingSide() {
  none,
  kingside,
  queenside;

  String get label => switch (this) {
    .none => 'Not castled',
    .kingside => 'Kingside (O-O)',
    .queenside => 'Queenside (O-O-O)',
  };

  static TutorCastlingSide fromName(String? value) => switch (value) {
    'kingside' => .kingside,
    'queenside' => .queenside,
    _ => .none,
  };
}

/// Piece roles tracked in the piece-usage stats and heatmaps.
enum TutorPieceType(final String label, final String shortLabel) {
  pawn('Pawn', 'P'),
  knight('Knight', 'N'),
  bishop('Bishop', 'B'),
  rook('Rook', 'R'),
  queen('Queen', 'Q'),
  king('King', 'K');

  Role get role => switch (this) {
    .pawn => Role.pawn,
    .knight => Role.knight,
    .bishop => Role.bishop,
    .rook => Role.rook,
    .queen => Role.queen,
    .king => Role.king,
  };

  static TutorPieceType fromRole(Role role) => switch (role) {
    Role.pawn => .pawn,
    Role.knight => .knight,
    Role.bishop => .bishop,
    Role.rook => .rook,
    Role.queen => .queen,
    Role.king => .king,
  };

  static TutorPieceType fromName(String? value) => switch (value) {
    'knight' => .knight,
    'bishop' => .bishop,
    'rook' => .rook,
    'queen' => .queen,
    'king' => .king,
    _ => .pawn,
  };
}

/// Time-of-day bucket derived from the game start timestamp (local time).
enum TutorTimeOfDay(final String label) {
  night('Night (0–6)'),
  morning('Morning (6–12)'),
  afternoon('Afternoon (12–18)'),
  evening('Evening (18–24)');

  static TutorTimeOfDay fromHour(int hour) {
    if (hour < 6) return .night;
    if (hour < 12) return .morning;
    if (hour < 18) return .afternoon;
    return .evening;
  }
}

/// Date-range preset for global filters or fetch configuration.
enum TutorDateRange(final String label) {
  all('All time'),
  last7Days('7 days'),
  last30Days('30 days'),
  last90Days('90 days'),
  lastYear('1 year');

  DateTime? cutoffFrom(DateTime now) => switch (this) {
    .all => null,
    .last7Days => now.subtract(const Duration(days: 7)),
    .last30Days => now.subtract(const Duration(days: 30)),
    .last90Days => now.subtract(const Duration(days: 90)),
    .lastYear => now.subtract(const Duration(days: 365)),
  };

  static TutorDateRange fromName(String? value) => switch (value) {
    'last7Days' => .last7Days,
    'last30Days' => .last30Days,
    'last90Days' => .last90Days,
    'lastYear' => .lastYear,
    _ => .all,
  };
}

/// Default standard speeds selected for Tutor fetch presets and the global filter bar.
const ISet<Perf> kDefaultTutorPerfs = ISetConst({
  Perf.ultraBullet,
  Perf.bullet,
  Perf.blitz,
  Perf.rapid,
  Perf.classical,
  Perf.correspondence,
});

/// Configuration for fetching games from Lichess.
@immutable
class const TutorRunConfig({
  final int maxGames = 200,
  final ISet<Perf> perfs = kDefaultTutorPerfs,
  final Side? side,
  final bool ratedOnly = true,
  final TutorDateRange dateRange = .last90Days,
}) {
  TutorRunConfig copyWith({
    int? maxGames,
    ISet<Perf>? perfs,
    Side? Function()? side,
    bool? ratedOnly,
    TutorDateRange? dateRange,
  }) => TutorRunConfig(
    maxGames: maxGames ?? this.maxGames,
    perfs: perfs ?? this.perfs,
    side: side != null ? side() : this.side,
    ratedOnly: ratedOnly ?? this.ratedOnly,
    dateRange: dateRange ?? this.dateRange,
  );

  Map<String, dynamic> toJson() => {
    'maxGames': maxGames,
    'perfs': perfs.map((p) => p.name).toList(),
    'side': side?.name,
    'ratedOnly': ratedOnly,
    'dateRange': dateRange.name,
  };

  factory fromJson(Map<String, dynamic> json) => TutorRunConfig(
    maxGames: (json['maxGames'] as num?)?.toInt() ?? 200,
    perfs: json.containsKey('perfs') && json['perfs'] is List<dynamic>
        ? (json['perfs'] as List<dynamic>)
              .map((e) => Perf.values.where((p) => p.name == e).firstOrNull)
              .nonNulls
              .toISet()
        : kDefaultTutorPerfs,
    side: switch (json['side'] as String?) {
      'white' => Side.white,
      'black' => Side.black,
      _ => null,
    },
    ratedOnly: json['ratedOnly'] as bool? ?? true,
    dateRange: json['dateRange'] is String
        ? TutorDateRange.fromName(json['dateRange'] as String)
        : .last90Days,
  );
}

/// Global in-memory filters applied across all 7 tabs instantaneously.
@immutable
class const TutorFilterState({
  final Side? side,
  final ISet<Perf> perfs = const ISetConst({}),
  final bool? rated,
  final TutorDateRange dateRange = .all,
  final String? openingFamily,
}) {
  static const empty = TutorFilterState();

  static const defaultFilter = TutorFilterState(
    perfs: kDefaultTutorPerfs,
    rated: true,
    dateRange: .last90Days,
  );

  factory fromConfig(TutorRunConfig config) => TutorFilterState(
    side: config.side,
    perfs: config.perfs,
    rated: config.ratedOnly ? true : null,
    dateRange: config.dateRange,
  );

  bool get isEmpty =>
      side == null && perfs.isEmpty && rated == null && dateRange == .all && openingFamily == null;

  bool get isDefault => this == defaultFilter;

  int get activeCount =>
      (side != null ? 1 : 0) +
      (perfs.isNotEmpty ? 1 : 0) +
      (rated != null ? 1 : 0) +
      (dateRange != .all ? 1 : 0) +
      (openingFamily != null ? 1 : 0);

  TutorFilterState copyWith({
    Side? Function()? side,
    ISet<Perf>? perfs,
    bool? Function()? rated,
    TutorDateRange? dateRange,
    String? Function()? openingFamily,
  }) => TutorFilterState(
    side: side != null ? side() : this.side,
    perfs: perfs ?? this.perfs,
    rated: rated != null ? rated() : this.rated,
    dateRange: dateRange ?? this.dateRange,
    openingFamily: openingFamily != null ? openingFamily() : this.openingFamily,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TutorFilterState &&
          other.side == side &&
          other.perfs == perfs &&
          other.rated == rated &&
          other.dateRange == dateRange &&
          other.openingFamily == openingFamily);

  @override
  int get hashCode => Object.hash(side, perfs, rated, dateRange, openingFamily);
}

/// Compact per-piece statistics stored inside each [TutorGameDigest].
@immutable
class const TutorPieceDigest({
  final int moves = 0,
  final int captures = 0,
  final int lost = 0,
  final int survived = 0,
  final int goodMoves = 0,
  final int inaccuracies = 0,
  final int mistakes = 0,
  final int blunders = 0,
  final IMap<int, int> destSquares = const IMapConst({}),
  final IMap<int, int> blunderFromSquares = const IMapConst({}),
  final IMap<int, int> blunderToSquares = const IMapConst({}),
}) {
  Map<String, dynamic> toJson() => {
    'm': moves,
    'c': captures,
    'l': lost,
    's': survived,
    'g': goodMoves,
    'i': inaccuracies,
    'k': mistakes,
    'b': blunders,
    if (destSquares.isNotEmpty) 'ds': destSquares.unlock.map((k, v) => MapEntry('$k', v)),
    if (blunderFromSquares.isNotEmpty)
      'bf': blunderFromSquares.unlock.map((k, v) => MapEntry('$k', v)),
    if (blunderToSquares.isNotEmpty) 'bt': blunderToSquares.unlock.map((k, v) => MapEntry('$k', v)),
  };

  factory fromJson(Map<String, dynamic> json) => TutorPieceDigest(
    moves: (json['m'] as num?)?.toInt() ?? 0,
    captures: (json['c'] as num?)?.toInt() ?? 0,
    lost: (json['l'] as num?)?.toInt() ?? 0,
    survived: (json['s'] as num?)?.toInt() ?? 0,
    goodMoves: (json['g'] as num?)?.toInt() ?? 0,
    inaccuracies: (json['i'] as num?)?.toInt() ?? 0,
    mistakes: (json['k'] as num?)?.toInt() ?? 0,
    blunders: (json['b'] as num?)?.toInt() ?? 0,
    destSquares: _intMapFromJson(json['ds']),
    blunderFromSquares: _intMapFromJson(json['bf']),
    blunderToSquares: _intMapFromJson(json['bt']),
  );
}

/// Compact per-phase metrics stored inside each [TutorGameDigest].
@immutable
class const TutorPhaseDigest({
  final int moves = 0,
  final int evalMoves = 0,
  final double acplSum = 0,
  final double accuracySum = 0,
  final int accuracyCount = 0,
  final int timeMsSum = 0,
  final int timeMoves = 0,
  final int blunders = 0,
  final int mistakes = 0,
  final int inaccuracies = 0,
  final int goodMoves = 0,
}) {
  Map<String, dynamic> toJson() => {
    'm': moves,
    'em': evalMoves,
    'cs': acplSum,
    'as': accuracySum,
    'ac': accuracyCount,
    'ts': timeMsSum,
    'tm': timeMoves,
    'b': blunders,
    'k': mistakes,
    'i': inaccuracies,
    'g': goodMoves,
  };

  factory fromJson(Map<String, dynamic> json) => TutorPhaseDigest(
    moves: (json['m'] as num?)?.toInt() ?? 0,
    evalMoves: (json['em'] as num?)?.toInt() ?? 0,
    acplSum: (json['cs'] as num?)?.toDouble() ?? 0,
    accuracySum: (json['as'] as num?)?.toDouble() ?? 0,
    accuracyCount: (json['ac'] as num?)?.toInt() ?? 0,
    timeMsSum: (json['ts'] as num?)?.toInt() ?? 0,
    timeMoves: (json['tm'] as num?)?.toInt() ?? 0,
    blunders: (json['b'] as num?)?.toInt() ?? 0,
    mistakes: (json['k'] as num?)?.toInt() ?? 0,
    inaccuracies: (json['i'] as num?)?.toInt() ?? 0,
    goodMoves: (json['g'] as num?)?.toInt() ?? 0,
  );
}

/// A notable mistake or blunder extracted from a game for the Tutor's Mistake Bank & Drill Queue.
@immutable
class const TutorMistakeItem({
  required final String id,
  required final String gameId,
  required final int ply,
  required final Side side,
  required final String fen,
  required final String playedUci,
  required final String playedSan,
  required final String? bestUci,
  required final String? bestSan,
  required final double winChanceDrop,
  required final int? cpLoss,
  required final String severity,
  required final TutorPieceType pieceMoved,
  required final TutorGamePhase phase,
  required final String? openingName,
  required final String? openingEco,
  final bool isTimeTrouble = false,
  final String? opponentName,
  final int gameCreatedAtMs = 0,
}) {
  Map<String, dynamic> toJson() => {
    'id': id,
    'g': gameId,
    'p': ply,
    's': side.name,
    'f': fen,
    'pu': playedUci,
    'ps': playedSan,
    'bu': bestUci,
    'bs': bestSan,
    'wd': winChanceDrop,
    'cl': cpLoss,
    'sv': severity,
    'pc': pieceMoved.name,
    'ph': phase.name,
    'on': openingName,
    'oe': openingEco,
    'tt': isTimeTrouble,
    'op': opponentName,
    'ca': gameCreatedAtMs,
  };

  factory fromJson(Map<String, dynamic> json) => TutorMistakeItem(
    id: json['id'] as String,
    gameId: json['g'] as String,
    ply: (json['p'] as num).toInt(),
    side: json['s'] == 'black' ? Side.black : Side.white,
    fen: json['f'] as String,
    playedUci: json['pu'] as String,
    playedSan: json['ps'] as String,
    bestUci: json['bu'] as String?,
    bestSan: json['bs'] as String?,
    winChanceDrop: (json['wd'] as num?)?.toDouble() ?? 0,
    cpLoss: (json['cl'] as num?)?.toInt(),
    severity: (json['sv'] as String?) ?? 'mistake',
    pieceMoved: TutorPieceType.fromName(json['pc'] as String?),
    phase: TutorGamePhase.fromName(json['ph'] as String?),
    openingName: json['on'] as String?,
    openingEco: json['oe'] as String?,
    isTimeTrouble: json['tt'] as bool? ?? false,
    opponentName: json['op'] as String?,
    gameCreatedAtMs: (json['ca'] as num?)?.toInt() ?? 0,
  );
}

/// Persisted progress for a drilled mistake position.
@immutable
class const TutorMistakeProgress({
  required final String mistakeId,
  final bool mastered = false,
  final int attempts = 0,
  final int? lastDrilledMs,
});

/// Compact, self-contained parsed digest of a single game for offline aggregation & filtering.
@immutable
class const TutorGameDigest({
  required final String gameId,
  required final int createdAtMs,
  required final bool rated,
  required final String speed,
  required final Perf perf,
  required final Variant variant,
  required final String status,
  required final Side pov,
  required final TutorGameOutcome outcome,
  required final int? userRating,
  required final int? ratingDiff,
  required final int? opponentRating,
  required final String? opponentName,
  required final String? opponentId,
  required final String? openingEco,
  required final String? openingName,
  required final int plyCount,
  required final int userMoves,
  required final String? initialFen,
  required final String? movesSan,
  required final IList<String> openingUciPrefix,
  required final double? accuracy,
  required final double? acpl,
  required final double? oppAccuracy,
  required final double? oppAcpl,
  required final TutorEvalSource evalSource,
  required final int goodMoves,
  required final int inaccuracies,
  required final int mistakes,
  required final int blunders,
  required final TutorCastlingSide castlingSide,
  required final int? castlingMoveNumber,
  required final String? mateMotif,
  required final bool hadAdvantage,
  required final bool convertedAdvantage,
  required final bool wasBehind,
  required final bool cameBack,
  required final bool berserk,
  required final int? initialClockMs,
  required final int? clockIncrementMs,
  required final int timeTroubleMoves,
  required final int timeTroubleBlunders,
  required final double? avgClockAdvantageSec,
  required final IMap<TutorGamePhase, TutorPhaseDigest> phases,
  required final IMap<TutorPieceType, TutorPieceDigest> pieces,
  required final IList<TutorMistakeItem> topMistakes,
  required final int weekday,
  required final int hour,
}) {
  bool get hasEvals => evalSource != .none;

  String get openingFamily {
    final name = openingName?.trim();
    if (name == null || name.isEmpty) return 'Unknown / Non-standard';
    final idx = name.indexOf(':');
    return idx == -1 ? name : name.substring(0, idx).trim();
  }

  String get timeControlLabel {
    if (initialClockMs == null) return speed;
    final mins = initialClockMs! ~/ 60000;
    final secs = (initialClockMs! % 60000) ~/ 1000;
    final inc = (clockIncrementMs ?? 0) ~/ 1000;
    if (mins == 0 && secs > 0) return '0:${secs.toString().padLeft(2, '0')}+$inc';
    if (secs > 0) return '$mins:${secs.toString().padLeft(2, '0')}+$inc';
    return '$mins+$inc';
  }

  String get opponentBracket {
    final opp = opponentRating;
    if (opp == null) return 'Unknown';
    final base = (opp ~/ 200) * 200;
    return '$base–${base + 199}';
  }

  bool get isUpsetWin =>
      outcome == .win &&
      userRating != null &&
      opponentRating != null &&
      opponentRating! - userRating! >= 100;

  bool get isVariantWithFullAnalysis => variant == Variant.standard || variant == Variant.chess960;

  /// Replaces eval-dependent fields after a local Stockfish scan finishes.
  TutorGameDigest withLocalEvals({
    required double? accuracy,
    required double? acpl,
    required double? oppAccuracy,
    required double? oppAcpl,
    required int goodMoves,
    required int inaccuracies,
    required int mistakes,
    required int blunders,
    required bool hadAdvantage,
    required bool convertedAdvantage,
    required bool wasBehind,
    required bool cameBack,
    required int timeTroubleBlunders,
    required IMap<TutorGamePhase, TutorPhaseDigest> phases,
    required IMap<TutorPieceType, TutorPieceDigest> pieces,
    required IList<TutorMistakeItem> topMistakes,
  }) => TutorGameDigest(
    gameId: gameId,
    createdAtMs: createdAtMs,
    rated: rated,
    speed: speed,
    perf: perf,
    variant: variant,
    status: status,
    pov: pov,
    outcome: outcome,
    userRating: userRating,
    ratingDiff: ratingDiff,
    opponentRating: opponentRating,
    opponentName: opponentName,
    opponentId: opponentId,
    openingEco: openingEco,
    openingName: openingName,
    plyCount: plyCount,
    userMoves: userMoves,
    initialFen: initialFen,
    movesSan: movesSan,
    openingUciPrefix: openingUciPrefix,
    accuracy: accuracy,
    acpl: acpl,
    oppAccuracy: oppAccuracy,
    oppAcpl: oppAcpl,
    evalSource: .local,
    goodMoves: goodMoves,
    inaccuracies: inaccuracies,
    mistakes: mistakes,
    blunders: blunders,
    castlingSide: castlingSide,
    castlingMoveNumber: castlingMoveNumber,
    mateMotif: mateMotif,
    hadAdvantage: hadAdvantage,
    convertedAdvantage: convertedAdvantage,
    wasBehind: wasBehind,
    cameBack: cameBack,
    berserk: berserk,
    initialClockMs: initialClockMs,
    clockIncrementMs: clockIncrementMs,
    timeTroubleMoves: timeTroubleMoves,
    timeTroubleBlunders: timeTroubleBlunders,
    avgClockAdvantageSec: avgClockAdvantageSec,
    phases: phases,
    pieces: pieces,
    topMistakes: topMistakes,
    weekday: weekday,
    hour: hour,
  );

  Map<String, dynamic> toJson() => {
    'id': gameId,
    'ca': createdAtMs,
    'r': rated,
    'sp': speed,
    'pf': perf.name,
    'v': variant.name,
    'st': status,
    'pv': pov.name,
    'o': outcome.name,
    'ur': userRating,
    'rd': ratingDiff,
    'or': opponentRating,
    'on': opponentName,
    'oi': opponentId,
    'oe': openingEco,
    'opn': openingName,
    'pl': plyCount,
    'um': userMoves,
    'if': initialFen,
    'ms': movesSan,
    'ou': openingUciPrefix.toList(),
    'ac': accuracy,
    'ap': acpl,
    'oa': oppAccuracy,
    'op': oppAcpl,
    'es': evalSource.name,
    'gm': goodMoves,
    'in': inaccuracies,
    'mk': mistakes,
    'bl': blunders,
    'cs': castlingSide.name,
    'cm': castlingMoveNumber,
    'mm': mateMotif,
    'ha': hadAdvantage,
    'cv': convertedAdvantage,
    'wb': wasBehind,
    'cb': cameBack,
    'bk': berserk,
    'ic': initialClockMs,
    'ci': clockIncrementMs,
    'tt': timeTroubleMoves,
    'tb': timeTroubleBlunders,
    'caS': avgClockAdvantageSec,
    'ph': phases.unlock.map((k, v) => MapEntry(k.name, v.toJson())),
    'pc': pieces.unlock.map((k, v) => MapEntry(k.name, v.toJson())),
    'tm': topMistakes.map((m) => m.toJson()).toList(),
    'wd': weekday,
    'hr': hour,
  };

  factory fromJson(Map<String, dynamic> json) => TutorGameDigest(
    gameId: json['id'] as String,
    createdAtMs: (json['ca'] as num).toInt(),
    rated: json['r'] as bool? ?? false,
    speed: (json['sp'] as String?) ?? 'blitz',
    perf: Perf.values.where((p) => p.name == json['pf']).firstOrNull ?? Perf.blitz,
    variant: Variant.values.where((v) => v.name == json['v']).firstOrNull ?? Variant.standard,
    status: (json['st'] as String?) ?? 'unknown',
    pov: json['pv'] == 'black' ? Side.black : Side.white,
    outcome: TutorGameOutcome.fromName(json['o'] as String?),
    userRating: (json['ur'] as num?)?.toInt(),
    ratingDiff: (json['rd'] as num?)?.toInt(),
    opponentRating: (json['or'] as num?)?.toInt(),
    opponentName: json['on'] as String?,
    opponentId: json['oi'] as String?,
    openingEco: json['oe'] as String?,
    openingName: json['opn'] as String?,
    plyCount: (json['pl'] as num?)?.toInt() ?? 0,
    userMoves: (json['um'] as num?)?.toInt() ?? 0,
    initialFen: json['if'] as String?,
    movesSan: json['ms'] as String?,
    openingUciPrefix: ((json['ou'] as List<dynamic>?) ?? const []).cast<String>().toIList(),
    accuracy: (json['ac'] as num?)?.toDouble(),
    acpl: (json['ap'] as num?)?.toDouble(),
    oppAccuracy: (json['oa'] as num?)?.toDouble(),
    oppAcpl: (json['op'] as num?)?.toDouble(),
    evalSource: TutorEvalSource.fromName(json['es'] as String?),
    goodMoves: (json['gm'] as num?)?.toInt() ?? 0,
    inaccuracies: (json['in'] as num?)?.toInt() ?? 0,
    mistakes: (json['mk'] as num?)?.toInt() ?? 0,
    blunders: (json['bl'] as num?)?.toInt() ?? 0,
    castlingSide: TutorCastlingSide.fromName(json['cs'] as String?),
    castlingMoveNumber: (json['cm'] as num?)?.toInt(),
    mateMotif: json['mm'] as String?,
    hadAdvantage: json['ha'] as bool? ?? false,
    convertedAdvantage: json['cv'] as bool? ?? false,
    wasBehind: json['wb'] as bool? ?? false,
    cameBack: json['cb'] as bool? ?? false,
    berserk: json['bk'] as bool? ?? false,
    initialClockMs: (json['ic'] as num?)?.toInt(),
    clockIncrementMs: (json['ci'] as num?)?.toInt(),
    timeTroubleMoves: (json['tt'] as num?)?.toInt() ?? 0,
    timeTroubleBlunders: (json['tb'] as num?)?.toInt() ?? 0,
    avgClockAdvantageSec: (json['caS'] as num?)?.toDouble(),
    phases: ((json['ph'] as Map<String, dynamic>?) ?? const {})
        .map(
          (k, v) => MapEntry(
            TutorGamePhase.fromName(k),
            TutorPhaseDigest.fromJson(v as Map<String, dynamic>),
          ),
        )
        .lock,
    pieces: ((json['pc'] as Map<String, dynamic>?) ?? const {})
        .map(
          (k, v) => MapEntry(
            TutorPieceType.fromName(k),
            TutorPieceDigest.fromJson(v as Map<String, dynamic>),
          ),
        )
        .lock,
    topMistakes: ((json['tm'] as List<dynamic>?) ?? const [])
        .map((e) => TutorMistakeItem.fromJson(e as Map<String, dynamic>))
        .toIList(),
    weekday: (json['wd'] as num?)?.toInt() ?? 1,
    hour: (json['hr'] as num?)?.toInt() ?? 12,
  );
}

/// Compact summary persisted per snapshot slot (`current` / `previous`) for diffing & preview.
@immutable
class const TutorSnapshotSummary({
  required final int updatedAtMs,
  required final int gameCount,
  required final int analyzedGameCount,
  required final int wins,
  required final int draws,
  required final int losses,
  required final double? avgAccuracy,
  required final double? avgAcpl,
  required final double blunderRatePerGame,
  required final double mistakeRatePerGame,
  required final IMap<String, double> openingWinRates,
  required final IMap<String, double> openingAccuracies,
  required final IMap<String, double> phaseAccuracies,
  required final String archetypeName,
}) {
  double get winRate => gameCount == 0 ? 0 : wins / gameCount;

  Map<String, dynamic> toJson() => {
    'ua': updatedAtMs,
    'gc': gameCount,
    'ac': analyzedGameCount,
    'w': wins,
    'd': draws,
    'l': losses,
    'aa': avgAccuracy,
    'ap': avgAcpl,
    'br': blunderRatePerGame,
    'mr': mistakeRatePerGame,
    'ow': openingWinRates.unlock,
    'oa': openingAccuracies.unlock,
    'pa': phaseAccuracies.unlock,
    'an': archetypeName,
  };

  factory fromJson(Map<String, dynamic> json) => TutorSnapshotSummary(
    updatedAtMs: (json['ua'] as num?)?.toInt() ?? 0,
    gameCount: (json['gc'] as num?)?.toInt() ?? 0,
    analyzedGameCount: (json['ac'] as num?)?.toInt() ?? 0,
    wins: (json['w'] as num?)?.toInt() ?? 0,
    draws: (json['d'] as num?)?.toInt() ?? 0,
    losses: (json['l'] as num?)?.toInt() ?? 0,
    avgAccuracy: (json['aa'] as num?)?.toDouble(),
    avgAcpl: (json['ap'] as num?)?.toDouble(),
    blunderRatePerGame: (json['br'] as num?)?.toDouble() ?? 0,
    mistakeRatePerGame: (json['mr'] as num?)?.toDouble() ?? 0,
    openingWinRates: _doubleMapFromJson(json['ow']),
    openingAccuracies: _doubleMapFromJson(json['oa']),
    phaseAccuracies: _doubleMapFromJson(json['pa']),
    archetypeName: (json['an'] as String?) ?? 'Balanced Player',
  );
}

/// Diff between `current` and `previous` cached snapshots shown after Update / Full rerun.
@immutable
class const TutorSnapshotDiff({
  required final int gameDelta,
  required final double? accuracyDelta,
  required final double? acplDelta,
  required final double winRateDelta,
  required final double blunderRateDelta,
  required final IList<({String opening, double delta, double currentRate})> improvedOpenings,
  required final IList<({String opening, double delta, double currentRate})> slippedOpenings,
  required final int previousUpdatedAtMs,
});

/// Aggregated opening line / variation metrics.
@immutable
class const TutorOpeningStats({
  required final String name,
  required final String familyName,
  required final String? eco,
  required final int games,
  required final int wins,
  required final int draws,
  required final int losses,
  required final int whiteGames,
  required final int whiteWins,
  required final int blackGames,
  required final int blackWins,
  required final double? avgAccuracy,
  required final double? avgAcpl,
  required final int? perfRating,
  required final double blunderRatePerGame,
  required final int analyzedGames,
}) {
  double get scoreRate => games == 0 ? 0 : (wins + draws * 0.5) / games;
  double get winRate => games == 0 ? 0 : wins / games;
  double get drawRate => games == 0 ? 0 : draws / games;
  double get lossRate => games == 0 ? 0 : losses / games;
}

/// ECO opening family grouping its exact variations.
@immutable
class const TutorOpeningFamilyStats({
  required final TutorOpeningStats summary,
  required final IList<TutorOpeningStats> variations,
});

/// Node inside the interactive opening move-tree built from the user's games.
@immutable
class const TutorOpeningTreeNode({
  required final String uci,
  required final String san,
  required final int ply,
  required final int games,
  required final int wins,
  required final int draws,
  required final int losses,
  required final double? avgAccuracy,
  required final IList<TutorOpeningTreeNode> children,
}) {
  double get scoreRate => games == 0 ? 0 : (wins + draws * 0.5) / games;
}

/// Aggregated piece-type stats & square heatmaps.
@immutable
class const TutorPieceStats({
  required final TutorPieceType piece,
  required final int moves,
  required final double moveShare,
  required final int captures,
  required final int lost,
  required final int survived,
  required final int gamesCount,
  required final int goodMoves,
  required final int inaccuracies,
  required final int mistakes,
  required final int blunders,
  required final IMap<int, int> destSquares,
  required final IMap<int, int> blunderFromSquares,
  required final IMap<int, int> blunderToSquares,
}) {
  double get survivalRate => (survived + lost) == 0 ? 0 : survived / (survived + lost);
  double get blunderRate => moves == 0 ? 0 : blunders / moves;
  double get mistakeRate => moves == 0 ? 0 : mistakes / moves;
  double get inaccuracyRate => moves == 0 ? 0 : inaccuracies / moves;
  double get goodMoveRate => moves == 0 ? 0 : goodMoves / moves;
}

/// Aggregated stats for a variant/perf bucket.
@immutable
class const TutorVariantStats({
  required final Perf perf,
  required final int games,
  required final int wins,
  required final int draws,
  required final int losses,
  required final double? avgAccuracy,
  required final double? avgAcpl,
  required final int? latestRating,
  required final int ratingDelta,
  required final double avgPlies,
  required final int analyzedGames,
  required final IList<({int index, int rating})> ratingSeries,
}) {
  double get scoreRate => games == 0 ? 0 : (wins + draws * 0.5) / games;
}

/// Aggregated stats for one game phase.
@immutable
class const TutorPhaseStats({
  required final TutorGamePhase phase,
  required final int moves,
  required final int evalMoves,
  required final double? avgAcpl,
  required final double? avgAccuracy,
  required final double? avgMoveTimeSec,
  required final int blunders,
  required final int mistakes,
  required final int inaccuracies,
  required final int goodMoves,
}) {
  double get blunderRate => evalMoves == 0 ? 0 : blunders / evalMoves;
}

/// Stats bucket for castling side, termination, mate motif, or opponent bracket.
@immutable
class const TutorBucketStats({
  required final String label,
  required final int games,
  required final int wins,
  required final int draws,
  required final int losses,
  required final double? avgAccuracy,
  required final double? avgAcpl,
  required final double blunderRatePerGame,
}) {
  double get scoreRate => games == 0 ? 0 : (wins + draws * 0.5) / games;
}

/// Playstyle archetype card and 6-axis radar scores (`0.0–100.0`).
@immutable
class const TutorArchetype({
  required final String name,
  required final String tagline,
  required final String description,
  required final double tactical,
  required final double positional,
  required final double endgame,
  required final double timeManagement,
  required final double opening,
  required final double resilience,
});

/// Single coaching recommendation or weakness/strength card.
@immutable
class const TutorCoachItem({
  required final String title,
  required final String detail,
  required final String category,
  required final int priority,
  required final bool isStrength,
  final String? actionOpeningName,
  final String? actionOpeningEco,
  final bool openDrillQueue = false,
});

/// Natural-language rules-based Q&A insight pair.
@immutable
class const TutorQaItem({required final String question, required final String answer});

/// Opponent anti-repertoire preparation tip (when viewing another player).
@immutable
class const TutorPrepLine({
  required final Side opponentSide,
  required final String openingName,
  required final String? eco,
  required final int games,
  required final double opponentScoreRate,
  required final double? opponentAccuracy,
  required final double blunderRatePerGame,
  required final String recommendation,
});

/// Complete in-memory aggregated result for the current [TutorFilterState].
@immutable
class const TutorAggregatedInsights({
  required final int totalGames,
  required final int analyzedGames,
  required final int unanalyzedStandardGames,
  required final int wins,
  required final int draws,
  required final int losses,
  required final double? avgAccuracy,
  required final double? avgAcpl,
  required final int? perfRating,
  required final int ratingDelta,
  required final double avgPlies,
  required final int goodMoves,
  required final int inaccuracies,
  required final int mistakes,
  required final int blunders,
  required final int totalEvalMoves,
  required final double? avgMoveTimeSec,
  required final int timeTroubleMoves,
  required final int timeTroubleBlunders,
  required final int berserkGames,
  required final int berserkWins,
  required final double? clockAdvWinRate,
  required final double? clockDisadvWinRate,
  required final int advantageGames,
  required final int convertedGames,
  required final int behindGames,
  required final int comebackGames,
  required final int? avgOpponentRating,
  required final int upsetWins,
  required final int bestWinStreak,
  required final int worstLossStreak,
  required final int currentStreak,
  required final int h2hWins,
  required final int h2hDraws,
  required final int h2hLosses,
  required final IList<TutorOpeningFamilyStats> openingFamilies,
  required final TutorOpeningTreeNode whiteTree,
  required final TutorOpeningTreeNode blackTree,
  required final IList<TutorPieceStats> pieces,
  required final IList<TutorVariantStats> variants,
  required final IList<TutorPhaseStats> phases,
  required final IList<TutorBucketStats> castlingStats,
  required final IList<TutorBucketStats> terminationStats,
  required final IList<TutorBucketStats> mateMotifs,
  required final IList<TutorBucketStats> opponentBrackets,
  required final IMap<String, ({int games, double scoreRate})> scheduleHeatmap,
  required final IList<TutorMistakeItem> mistakeBank,
  required final IList<Perf> availablePerfs,
  required final IList<String> availableOpeningFamilies,
}) {
  double get winRate => totalGames == 0 ? 0 : wins / totalGames;
  double get drawRate => totalGames == 0 ? 0 : draws / totalGames;
  double get lossRate => totalGames == 0 ? 0 : losses / totalGames;
  double get scoreRate => totalGames == 0 ? 0 : (wins + draws * 0.5) / totalGames;
  double get blunderRatePerGame => analyzedGames == 0 ? 0 : blunders / analyzedGames;
  double get mistakeRatePerGame => analyzedGames == 0 ? 0 : mistakes / analyzedGames;
  double get inaccuracyRatePerGame => analyzedGames == 0 ? 0 : inaccuracies / analyzedGames;
  double get goodMoveRatePerGame => analyzedGames == 0 ? 0 : goodMoves / analyzedGames;
  double get conversionRate => advantageGames == 0 ? 0 : convertedGames / advantageGames;
  double get comebackRate => behindGames == 0 ? 0 : comebackGames / behindGames;
  double get berserkRate => totalGames == 0 ? 0 : berserkGames / totalGames;
  double get timeTroubleBlunderRate =>
      timeTroubleMoves == 0 ? 0 : timeTroubleBlunders / timeTroubleMoves;

  static const empty = TutorAggregatedInsights(
    totalGames: 0,
    analyzedGames: 0,
    unanalyzedStandardGames: 0,
    wins: 0,
    draws: 0,
    losses: 0,
    avgAccuracy: null,
    avgAcpl: null,
    perfRating: null,
    ratingDelta: 0,
    avgPlies: 0,
    goodMoves: 0,
    inaccuracies: 0,
    mistakes: 0,
    blunders: 0,
    totalEvalMoves: 0,
    avgMoveTimeSec: null,
    timeTroubleMoves: 0,
    timeTroubleBlunders: 0,
    berserkGames: 0,
    berserkWins: 0,
    clockAdvWinRate: null,
    clockDisadvWinRate: null,
    advantageGames: 0,
    convertedGames: 0,
    behindGames: 0,
    comebackGames: 0,
    avgOpponentRating: null,
    upsetWins: 0,
    bestWinStreak: 0,
    worstLossStreak: 0,
    currentStreak: 0,
    h2hWins: 0,
    h2hDraws: 0,
    h2hLosses: 0,
    openingFamilies: IListConst([]),
    whiteTree: TutorOpeningTreeNode(
      uci: '',
      san: 'Start',
      ply: 0,
      games: 0,
      wins: 0,
      draws: 0,
      losses: 0,
      avgAccuracy: null,
      children: IListConst([]),
    ),
    blackTree: TutorOpeningTreeNode(
      uci: '',
      san: 'Start',
      ply: 0,
      games: 0,
      wins: 0,
      draws: 0,
      losses: 0,
      avgAccuracy: null,
      children: IListConst([]),
    ),
    pieces: IListConst([]),
    variants: IListConst([]),
    phases: IListConst([]),
    castlingStats: IListConst([]),
    terminationStats: IListConst([]),
    mateMotifs: IListConst([]),
    opponentBrackets: IListConst([]),
    scheduleHeatmap: IMapConst({}),
    mistakeBank: IListConst([]),
    availablePerfs: IListConst([]),
    availableOpeningFamilies: IListConst([]),
  );
}

/// Metrics selectable in the classic Lichess Insights **Explore / Matrix** tab.
enum TutorMatrixMetric(final String label) {
  accuracy('Accuracy %'),
  acpl('ACPL'),
  winRate('Win %'),
  drawRate('Draw %'),
  lossRate('Loss %'),
  scoreRate('Score %'),
  blunderRate('Blunders / game'),
  mistakeRate('Mistakes / game'),
  avgMoveTime('Avg move time (s)'),
  games('Games'),
  gameLength('Avg moves / game'),
  perfRating('Perf rating');

  bool get higherIsBetter => switch (this) {
    .acpl || .lossRate || .blunderRate || .mistakeRate || .avgMoveTime => false,
    _ => true,
  };

  String format(double value) => switch (this) {
    .accuracy || .winRate || .drawRate || .lossRate || .scoreRate => '${value.toStringAsFixed(1)}%',
    .acpl || .gameLength || .perfRating => value.toStringAsFixed(1),
    .blunderRate || .mistakeRate => value.toStringAsFixed(2),
    .avgMoveTime => '${value.toStringAsFixed(1)}s',
    .games => value.toInt().toString(),
  };
}

/// Dimensions selectable in the classic Lichess Insights **Explore / Matrix** tab.
enum TutorMatrixDimension(final String label) {
  opening('Opening family'),
  pieceMoved('Piece moved'),
  color('Color'),
  variant('Variant / Perf'),
  timeControl('Time control'),
  phase('Game phase'),
  castlingSide('Castling side'),
  termination('Termination'),
  opponentBracket('Opponent bracket'),
  timeOfDay('Time of day'),
  dayOfWeek('Day of week'),
  timeTrouble('Time trouble'),
  rated('Rated / Casual'),
}

/// One row of a custom Explore matrix result.
@immutable
class const TutorMatrixRow({
  required final String label,
  required final int count,
  required final double value,
  required final int wins,
  required final int draws,
  required final int losses,
});

/// Bundle of coaching artifacts generated by `TutorCoach`.
@immutable
class const TutorCoachReport({
  required final TutorArchetype archetype,
  required final String summaryProse,
  required final IList<TutorCoachItem> studyPlan,
  required final IList<TutorQaItem> qaItems,
  required final IList<TutorPrepLine> prepLines,
});

IMap<int, int> _intMapFromJson(dynamic raw) {
  if (raw is! Map<String, dynamic>) return const IMapConst({});
  final out = <int, int>{};
  for (final entry in raw.entries) {
    final key = int.tryParse(entry.key);
    final value = (entry.value as num?)?.toInt();
    if (key != null && value != null) out[key] = value;
  }
  return out.lock;
}

IMap<String, double> _doubleMapFromJson(dynamic raw) {
  if (raw is! Map<String, dynamic>) return const IMapConst({});
  final out = <String, double>{};
  for (final entry in raw.entries) {
    final value = (entry.value as num?)?.toDouble();
    if (value != null) out[entry.key] = value;
  }
  return out.lock;
}
