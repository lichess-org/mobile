import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_aggregator.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_coach.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';

void main() {
  test('generates archetype, study plan, diff, markdown and json exports', () {
    final games = List.generate(
      6,
      (i) => TutorGameDigest(
        gameId: 'g$i',
        createdAtMs: (i + 1) * 10000,
        rated: true,
        speed: 'blitz',
        perf: Perf.blitz,
        variant: Variant.standard,
        status: 'resign',
        pov: i.isEven ? Side.white : Side.black,
        outcome: i < 2 ? .loss : .win,
        userRating: 1500 + i * 10,
        ratingDiff: 8,
        opponentRating: 1520,
        opponentName: 'Opp$i',
        opponentId: 'opp$i',
        openingEco: 'C50',
        openingName: 'Italian Game: Giuoco Piano',
        plyCount: 44,
        userMoves: 22,
        initialFen: null,
        movesSan: 'e4 e5 Nf3 Nc6 Bc4 Bc5',
        openingUciPrefix: const IListConst(['e2e4', 'e7e5']),
        accuracy: 78.0,
        acpl: 35.0,
        oppAccuracy: 72.0,
        oppAcpl: 55.0,
        evalSource: .server,
        goodMoves: 5,
        inaccuracies: 2,
        mistakes: 1,
        blunders: i == 0 ? 3 : 0,
        castlingSide: .kingside,
        castlingMoveNumber: 6,
        mateMotif: null,
        hadAdvantage: true,
        convertedAdvantage: i >= 2,
        wasBehind: i < 2,
        cameBack: false,
        berserk: false,
        initialClockMs: 180000,
        clockIncrementMs: 2000,
        timeTroubleMoves: 0,
        timeTroubleBlunders: 0,
        avgClockAdvantageSec: 4,
        phases: const IMapConst({
          TutorGamePhase.opening: TutorPhaseDigest(
            moves: 8,
            evalMoves: 8,
            acplSum: 120,
            accuracySum: 680,
            accuracyCount: 8,
          ),
          TutorGamePhase.endgame: TutorPhaseDigest(
            moves: 8,
            evalMoves: 8,
            acplSum: 260,
            accuracySum: 540,
            accuracyCount: 8,
          ),
        }),
        pieces: const IMapConst({
          TutorPieceType.knight: TutorPieceDigest(moves: 8, blunders: 1, survived: 1),
        }),
        topMistakes: const IListConst([]),
        weekday: 2,
        hour: 20,
      ),
    ).lock;

    final insights = aggregateTutorInsights(allDigests: games, filter: TutorFilterState.empty);
    final report = buildTutorCoachReport(username: 'tester', insights: insights, isMe: true);

    expect(report.archetype.name, isNotEmpty);
    expect(report.summaryProse, contains('You score'));
    expect(report.studyPlan, isNotEmpty);
    expect(report.qaItems, isNotEmpty);

    final prevSnap = buildSnapshotSummary(
      insights: insights,
      archetypeName: report.archetype.name,
      updatedAtMs: 1000,
    ).copyWith(avgAccuracy: 70.0);
    final currSnap = buildSnapshotSummary(
      insights: insights,
      archetypeName: report.archetype.name,
      updatedAtMs: 2000,
    );
    final diff = diffTutorSnapshots(current: currSnap, previous: prevSnap);
    expect(diff.accuracyDelta, closeTo(8.0, 0.1));

    final md = exportTutorMarkdownReport(username: 'tester', insights: insights, report: report);
    expect(md, contains('# tester — Lichess Tutor & Insights Report'));
    expect(md, contains('Italian Game'));

    final json = exportTutorJsonReport(username: 'tester', insights: insights, report: report);
    expect(json, contains('"username": "tester"'));
  });
}

extension on TutorSnapshotSummary {
  TutorSnapshotSummary copyWith({double? avgAccuracy}) => TutorSnapshotSummary(
    updatedAtMs: updatedAtMs,
    gameCount: gameCount,
    analyzedGameCount: analyzedGameCount,
    wins: wins,
    draws: draws,
    losses: losses,
    avgAccuracy: avgAccuracy ?? this.avgAccuracy,
    avgAcpl: avgAcpl,
    blunderRatePerGame: blunderRatePerGame,
    mistakeRatePerGame: mistakeRatePerGame,
    openingWinRates: openingWinRates,
    openingAccuracies: openingAccuracies,
    phaseAccuracies: phaseAccuracies,
    archetypeName: archetypeName,
  );
}
