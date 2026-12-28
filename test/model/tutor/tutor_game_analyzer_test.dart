import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_game_analyzer.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';

void main() {
  group('analyzeRawGameJson', () {
    test('parses standard game with evals, clocks, opening, castling, and mistakes', () {
      final json = <String, dynamic>{
        'id': 'abc12345',
        'rated': true,
        'variant': 'standard',
        'speed': 'blitz',
        'perf': 'blitz',
        'createdAt': DateTime.utc(2026, 6, 10, 14, 30).millisecondsSinceEpoch,
        'status': 'mate',
        'winner': 'black',
        'players': {
          'white': {
            'user': {'id': 'alice', 'name': 'Alice'},
            'rating': 1600,
            'ratingDiff': -8,
            'analysis': {'inaccuracy': 1, 'mistake': 0, 'blunder': 1, 'acpl': 95, 'accuracy': 64},
          },
          'black': {
            'user': {'id': 'bob', 'name': 'Bob'},
            'rating': 1620,
            'ratingDiff': 8,
            'analysis': {'inaccuracy': 0, 'mistake': 0, 'blunder': 0, 'acpl': 12, 'accuracy': 96},
          },
        },
        'opening': {'eco': 'C20', 'name': "King's Pawn Game: Wayward Queen"},
        'clock': {'initial': 180, 'increment': 0},
        'moves': 'e4 e5 Nf3 Nc6 Bc4 Bc5 O-O d6 d3 Bg4 h3',
        'clocks': [17900, 17850, 17600, 17500, 17200, 17100, 16900, 16700, 16000, 15800, 1000],
        'analysis': [
          {'eval': 25},
          {'eval': 20},
          {'eval': 30},
          {'eval': 25},
          {'eval': 15},
          {'eval': 20},
          {'eval': 10},
          {'eval': 15},
          {
            'eval': -350,
            'best': 'c2c3',
            'judgment': {'name': 'Blunder'},
          },
          {'eval': -340},
          {
            'eval': -420,
            'best': 'h2h3',
            'judgment': {'name': 'Inaccuracy'},
          },
        ],
      };

      final digest = analyzeRawGameJson(json: json, userId: 'alice');
      expect(digest, isNotNull);
      expect(digest!.gameId, 'abc12345');
      expect(digest.pov, Side.white);
      expect(digest.outcome, TutorGameOutcome.loss);
      expect(digest.perf, Perf.blitz);
      expect(digest.evalSource, TutorEvalSource.server);
      expect(digest.accuracy, 64);
      expect(digest.acpl, 95);
      expect(digest.castlingSide, TutorCastlingSide.kingside);
      expect(digest.castlingMoveNumber, 4);
      expect(digest.pieces[TutorPieceType.knight]?.moves, 1);
      expect(digest.pieces[TutorPieceType.pawn]?.moves, 3);
      expect(digest.openingUciPrefix.length, 11);
      expect(digest.timeTroubleMoves, 1);
      expect(digest.topMistakes, isNotEmpty);
      expect(digest.topMistakes.first.severity, 'blunder');

      // JSON round-trip preserves all stats.
      final roundTrip = TutorGameDigest.fromJson(digest.toJson());
      expect(roundTrip.gameId, digest.gameId);
      expect(roundTrip.castlingSide, digest.castlingSide);
      expect(roundTrip.topMistakes.length, digest.topMistakes.length);
      expect(roundTrip.pieces[TutorPieceType.pawn]?.moves, 3);
    });

    test('returns null for aborted games', () {
      final digest = analyzeRawGameJson(
        json: {
          'id': 'aborted1',
          'status': 'aborted',
          'players': {'white': <String, dynamic>{}, 'black': <String, dynamic>{}},
        },
        userId: 'alice',
      );
      expect(digest, isNull);
    });

    test('keeps variant summary stats without piece parsing for crazyhouse', () {
      final digest = analyzeRawGameJson(
        json: {
          'id': 'zh123456',
          'rated': false,
          'variant': 'crazyhouse',
          'speed': 'bullet',
          'perf': 'crazyhouse',
          'createdAt': DateTime.utc(2026, 6, 10).millisecondsSinceEpoch,
          'status': 'resign',
          'winner': 'white',
          'players': {
            'white': {
              'user': {'id': 'alice', 'name': 'Alice'},
              'rating': 1500,
              'analysis': {'accuracy': 82, 'acpl': 40},
            },
            'black': {
              'user': {'id': 'bob', 'name': 'Bob'},
              'rating': 1480,
            },
          },
          'moves': 'e4 e5 Nf3 Nc6',
        },
        userId: 'alice',
      );
      expect(digest, isNotNull);
      expect(digest!.perf, Perf.crazyhouse);
      expect(digest.outcome, TutorGameOutcome.win);
      expect(digest.accuracy, 82);
      expect(digest.pieces, isEmpty);
      expect(digest.isVariantWithFullAnalysis, isFalse);
    });
  });

  group('tutorMoveAccuracy', () {
    test('returns ~100 for zero loss and decreases monotonically', () {
      expect(tutorMoveAccuracy(0), closeTo(100, 0.5));
      expect(tutorMoveAccuracy(10), lessThan(tutorMoveAccuracy(2)));
      expect(tutorMoveAccuracy(50), lessThan(tutorMoveAccuracy(10)));
      expect(tutorMoveAccuracy(100), greaterThanOrEqualTo(0));
    });
  });
}
