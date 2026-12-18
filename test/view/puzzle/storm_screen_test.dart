import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_providers.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_repository.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_history_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/storm_screen.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

final client = MockClient((request) {
  if (request.url.path == '/storm') {
    return mockResponse('', 200);
  }
  return mockResponse('', 404);
});

void main() {
  group('StormScreen', () {
    // iOS skipped: the liquid glass app bar wraps each `GlassBarItem.custom` in an unlabelled
    // button (https://github.com/sdegenaar/liquid_glass_widgets/issues/432). Run it on iOS again
    // once that is fixed.
    testWidgets('meets accessibility guidelines', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);

      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    }, variant: const TargetPlatformVariant({TargetPlatform.android}));

    testWidgets('Load puzzle and play white pieces', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);

      expect(find.byType(Chessboard), findsOneWidget);
      expect(find.text('You play the white pieces in all puzzles'), findsWidgets);
    }, variant: kPlatformVariant);

    testWidgets('Play one puzzle', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);

      // before the first move is played, puzzle is not interactable
      expect(boardHasPiece(tester, Square.h5, Piece.whiteRook), isTrue);
      await tester.tapAt(squareOffset(Square.h5, tester.getRect(find.byType(Chessboard))));
      await tester.pump();
      expect(getBoardSelectedSquare(tester), isNull);

      // wait for first move to be played
      await tester.pump(const Duration(seconds: 1));

      expect(boardHasPiece(tester, Square.g8, Piece.blackKing), isTrue);

      await playMove(tester, 'h5', 'h7', orientation: Side.white);

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(boardHasPiece(tester, Square.h7, Piece.whiteRook), isTrue);
      expect(boardHasPiece(tester, Square.d1, Piece.blackQueen), isTrue);

      await playMove(tester, 'e3', 'g1', orientation: Side.white);

      await tester.pump(const Duration(milliseconds: 500));

      // should have loaded next puzzle
      expect(boardHasPiece(tester, Square.h6, Piece.blackKing), isTrue);
    }, variant: kPlatformVariant);

    testWidgets('plays a premove once the opponent has replied', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);

      // wait for first move to be played
      await tester.pump(const Duration(seconds: 1));

      await playMove(tester, 'h5', 'h7', orientation: Side.white);

      // premove the last solution move while waiting for the opponent's reply
      await playMove(tester, 'e3', 'g1', orientation: Side.white);
      expect(boardHasPremove(tester, const NormalMove(from: Square.e3, to: Square.g1)), isTrue);

      // the opponent replies Qd1+, the premove Bg1 is played and solves the puzzle, so the next
      // one is loaded
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(boardHasPiece(tester, Square.h6, Piece.blackKing), isTrue);
    }, variant: kPlatformVariant);

    for (final showRatings in [...ShowRatings.values, null]) {
      testWidgets('shows end run result (${showRatings ?? 'loading/error'})', (tester) async {
        final preference = Completer<ShowRatings>();
        final app = await makeTestProviderScopeApp(
          tester,
          home: const StormScreen(),
          overrides: {
            stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
            lichessClientProvider: lichessClientProvider.overrideWith(
              (ref) => LichessClient(client, ref),
            ),
            showRatingsPrefProvider: showRatingsPrefProvider.overrideWith((ref) {
              if (showRatings != null) return showRatings;
              return preference.future;
            }),
          },
        );

        await tester.pumpWidget(app);

        // wait for first move to be played
        await tester.pump(const Duration(seconds: 1));

        await playMove(tester, 'h5', 'h7', orientation: Side.white);

        await tester.pump(const Duration(milliseconds: 500));
        await playMove(tester, 'e3', 'g1', orientation: Side.white);

        await tester.pump(const Duration(milliseconds: 500));
        // should have loaded next puzzle
        expect(boardHasPiece(tester, Square.h6, Piece.blackKing), isTrue);

        await tester.tap(find.text('End run'));
        // the result screen is pushed 200ms after the run ends
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        expect(find.text('1 puzzles solved'), findsOneWidget);
        expect(find.byType(PuzzleHistoryPreview), findsOneWidget);
        final rating = find.descendant(
          of: find.byType(PuzzleHistoryPreview),
          matching: find.text('900'),
        );
        if (showRatings == null) {
          expect(rating, findsNothing);
          preference.completeError(StateError('Could not load rating preference'));
          await tester.pumpAndSettle();
          expect(rating, findsNothing);
        } else {
          expect(rating, showRatings == .no ? findsNothing : findsOneWidget);
        }
      }, variant: kPlatformVariant);
    }

    testWidgets('play wrong move', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);

      await tester.pump(const Duration(seconds: 1));

      await playMove(tester, 'h5', 'h6');

      await tester.pump(const Duration(milliseconds: 500));
      expect(boardHasPiece(tester, Square.h6, Piece.blackKing), isTrue);
    });

    testWidgets('new run resets the clock', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);

      // wait 1 second for first move to be played
      await tester.pump(const Duration(seconds: 1));

      await playMove(tester, 'h5', 'h7', orientation: Side.white);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('02:57'), findsOneWidget);

      await tester.tap(find.text('New run'));
      await tester.pumpAndSettle();

      expect(find.text('03:00'), findsOneWidget);
    }, variant: kPlatformVariant);

    testWidgets('play again starts new run', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const StormScreen(),
        overrides: {
          stormProvider: stormProvider.overrideWith((ref) => mockStromRun),
          lichessClientProvider: lichessClientProvider.overrideWith(
            (ref) => LichessClient(client, ref),
          ),
        },
      );

      await tester.pumpWidget(app);
      await tester.pump(const Duration(seconds: 1));

      await playMove(tester, 'h5', 'h7', orientation: Side.white);
      await tester.pump(const Duration(milliseconds: 500));
      await playMove(tester, 'e3', 'g1', orientation: Side.white);
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('End run'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Play again'));
      await tester.pumpAndSettle();

      expect(find.byType(Chessboard), findsOneWidget);
      expect(find.textContaining('You play the'), findsWidgets);
    });
  });
}

PuzzleStormResponse get mockStromRun => PuzzleStormResponse(
  puzzles: IList([
    LitePuzzle(
      id: const PuzzleId('5ech9'),
      fen: 'r6k/ppp2p1p/3q1pr1/4p2R/7Q/4B3/PPP3PP/7K b - - 2 28',
      solution: IList(const ['h8g8', 'h5h7', 'd6d1', 'e3g1']),
      rating: 900,
    ),
    LitePuzzle(
      id: const PuzzleId('H73YL'),
      fen: '8/1R4pp/7k/2rppB2/b5PP/8/5P2/6K1 b - - 0 34',
      solution: IList(const ['g7g6', 'g4g5', 'h6h5', 'b7h7']),
      rating: 920,
    ),
    LitePuzzle(
      id: const PuzzleId('qADto'),
      fen: 'r1b3k1/ppq2pp1/1n1p1n1p/3p4/3P4/2PBR3/PP1Q1PPP/4R1K1 b - - 5 15',
      solution: IList(const ['b6c4', 'e3e8', 'f6e8', 'e1e8']),
      rating: 920,
    ),
  ]),
  key: null,
  highscore: null,
  timestamp: DateTime.now(),
);
