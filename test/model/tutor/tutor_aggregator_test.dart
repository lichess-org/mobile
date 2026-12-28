import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_aggregator.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';

TutorGameDigest _digest({
  required String id,
  required int createdAtMs,
  required Side pov,
  required TutorGameOutcome outcome,
  required Perf perf,
  required String openingName,
  double? accuracy,
  int blunders = 0,
  String? opponentId,
}) => TutorGameDigest(
  gameId: id,
  createdAtMs: createdAtMs,
  rated: true,
  speed: perf.name,
  perf: perf,
  variant: Variant.standard,
  status: 'resign',
  pov: pov,
  outcome: outcome,
  userRating: 1600,
  ratingDiff: outcome == .win ? 8 : -8,
  opponentRating: 1600,
  opponentName: 'Opp',
  opponentId: opponentId,
  openingEco: 'B20',
  openingName: openingName,
  plyCount: 40,
  userMoves: 20,
  initialFen: null,
  movesSan: 'e4 c5 Nf3 d6',
  openingUciPrefix: const IListConst(['e2e4', 'c7c5', 'g1f3', 'd7d6']),
  accuracy: accuracy,
  acpl: accuracy != null ? 100 - accuracy : null,
  oppAccuracy: 75,
  oppAcpl: 25,
  evalSource: accuracy != null ? .server : .none,
  goodMoves: 4,
  inaccuracies: 1,
  mistakes: 1,
  blunders: blunders,
  castlingSide: .kingside,
  castlingMoveNumber: 6,
  mateMotif: null,
  hadAdvantage: outcome == .win,
  convertedAdvantage: outcome == .win,
  wasBehind: outcome == .loss,
  cameBack: false,
  berserk: false,
  initialClockMs: 180000,
  clockIncrementMs: 0,
  timeTroubleMoves: 0,
  timeTroubleBlunders: 0,
  avgClockAdvantageSec: 5,
  phases: const IMapConst({
    TutorGamePhase.opening: TutorPhaseDigest(
      moves: 8,
      evalMoves: 8,
      acplSum: 160,
      accuracySum: 720,
      accuracyCount: 8,
    ),
    TutorGamePhase.endgame: TutorPhaseDigest(
      moves: 6,
      evalMoves: 6,
      acplSum: 240,
      accuracySum: 420,
      accuracyCount: 6,
      blunders: 1,
    ),
  }),
  pieces: const IMapConst({
    TutorPieceType.knight: TutorPieceDigest(moves: 6, captures: 1, blunders: 1, survived: 1),
    TutorPieceType.pawn: TutorPieceDigest(moves: 10, captures: 2, survived: 5),
  }),
  topMistakes: const IListConst([]),
  weekday: 1,
  hour: 19,
);

void main() {
  final sample = IList([
    _digest(
      id: 'g1',
      createdAtMs: 1000,
      pov: Side.white,
      outcome: .win,
      perf: Perf.blitz,
      openingName: 'Sicilian Defense: Najdorf',
      accuracy: 88,
      opponentId: 'me',
    ),
    _digest(
      id: 'g2',
      createdAtMs: 2000,
      pov: Side.white,
      outcome: .win,
      perf: Perf.blitz,
      openingName: 'Sicilian Defense: Dragon',
      accuracy: 84,
      blunders: 1,
    ),
    _digest(
      id: 'g3',
      createdAtMs: 3000,
      pov: Side.black,
      outcome: .loss,
      perf: Perf.rapid,
      openingName: 'French Defense: Advance',
      accuracy: 62,
      blunders: 3,
      opponentId: 'me',
    ),
  ]);

  test('aggregates openings tree, variants, pieces, phases, and H2H', () {
    final ins = aggregateTutorInsights(
      allDigests: sample,
      filter: TutorFilterState.empty,
      viewerUserId: 'me',
    );
    expect(ins.totalGames, 3);
    expect(ins.wins, 2);
    expect(ins.losses, 1);
    expect(ins.h2hWins, 1);
    expect(ins.h2hLosses, 1);
    expect(ins.openingFamilies.length, 2);
    expect(ins.openingFamilies.first.summary.name, 'Sicilian Defense');
    expect(ins.openingFamilies.first.variations.length, 2);
    expect(ins.whiteTree.children.first.san, 'e4');
    expect(ins.variants.length, 2);
    expect(ins.pieces.firstWhere((p) => p.piece == .pawn).moves, 30);
    expect(ins.phases.length, 2);
  });

  test('applies global filters instantaneously', () {
    final ins = aggregateTutorInsights(
      allDigests: sample,
      filter: const TutorFilterState(perfs: ISetConst({Perf.rapid})),
    );
    expect(ins.totalGames, 1);
    expect(ins.losses, 1);
    expect(ins.avgAccuracy, closeTo(62, 0.1));
  });

  test('filters by multi-select perfs including default standard speeds', () {
    final withVariant = sample.add(
      _digest(
        id: 'g4',
        createdAtMs: 4000,
        pov: Side.white,
        outcome: .win,
        perf: Perf.chess960,
        openingName: 'Chess960',
      ),
    );
    final standardOnly = aggregateTutorInsights(
      allDigests: withVariant,
      filter: const TutorFilterState(perfs: kDefaultTutorPerfs),
    );
    expect(standardOnly.totalGames, 3);
    expect(standardOnly.availablePerfs.contains(Perf.chess960), isTrue);

    final emptyMeansAll = aggregateTutorInsights(
      allDigests: withVariant,
      filter: TutorFilterState.empty,
    );
    expect(emptyMeansAll.totalGames, 4);
  });

  test('uses 6 standard speeds, 90 days, and rated-only as defaults', () {
    const config = TutorRunConfig();
    expect(config.maxGames, 200);
    expect(config.perfs, kDefaultTutorPerfs);
    expect(config.ratedOnly, isTrue);
    expect(config.dateRange, TutorDateRange.last90Days);

    final fromEmptyJson = TutorRunConfig.fromJson(const {});
    expect(fromEmptyJson.perfs, kDefaultTutorPerfs);
    expect(fromEmptyJson.ratedOnly, isTrue);
    expect(fromEmptyJson.dateRange, TutorDateRange.last90Days);

    final fromExplicitLegacy = TutorRunConfig.fromJson(const {
      'maxGames': 500,
      'perfs': <String>[],
      'ratedOnly': false,
      'dateRange': 'all',
    });
    expect(fromExplicitLegacy.maxGames, 500);
    expect(fromExplicitLegacy.perfs, isEmpty);
    expect(fromExplicitLegacy.ratedOnly, isFalse);
    expect(fromExplicitLegacy.dateRange, TutorDateRange.all);

    final filterFromDefault = TutorFilterState.fromConfig(config);
    expect(filterFromDefault, TutorFilterState.defaultFilter);
    expect(filterFromDefault.isDefault, isTrue);
    expect(filterFromDefault.activeCount, 3);

    final filterFromCustom = TutorFilterState.fromConfig(fromExplicitLegacy);
    expect(filterFromCustom.isEmpty, isTrue);
    expect(filterFromCustom.isDefault, isFalse);
  });

  test('builds custom Explore matrix across openings and pieces', () {
    final byOpening = buildTutorMatrix(
      allDigests: sample,
      filter: TutorFilterState.empty,
      metric: .accuracy,
      dimension: .opening,
    );
    expect(byOpening.length, 2);
    expect(byOpening.first.label, 'Sicilian Defense');

    final byPiece = buildTutorMatrix(
      allDigests: sample,
      filter: TutorFilterState.empty,
      metric: .blunderRate,
      dimension: .pieceMoved,
    );
    expect(byPiece.first.label, 'Knight');
  });
}
