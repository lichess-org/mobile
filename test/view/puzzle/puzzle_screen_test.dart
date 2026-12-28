import 'dart:convert';

import 'package:chessground/chessground.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_angle.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_batch_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_difficulty.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_preferences.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_providers.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_session.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_solve_limit.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_storage.dart';
import 'package:lichess_mobile/src/model/puzzle/puzzle_theme.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/ui_events.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/puzzle_service.dart';
import 'package:lichess_mobile/src/utils/string.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_screen.dart';
import 'package:lichess_mobile/src/view/puzzle/puzzle_session_widget.dart';
import 'package:lichess_mobile/src/widgets/bottom_bar.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';
import 'example_data.dart';

class MockPuzzleBatchStorage() extends Mock implements PuzzleBatchStorage;

class MockPuzzleStorage() extends Mock implements PuzzleStorage;

class MockPuzzlePreferences(final bool _rated) extends PuzzlePreferences with Mock {
  @override
  PuzzlePrefs build() {
    return PuzzlePrefs(
      id: fakeAuthUser.user.id,
      difficulty: PuzzleDifficulty.normal,
      autoNext: false,
      rated: _rated,
    );
  }
}

void main() {
  setUpAll(() {
    registerFallbackValue(PuzzleBatch(solved: IList(const []), unsolved: IList([puzzle])));
    registerFallbackValue(puzzle);
    registerFallbackValue(const PuzzleTheme(PuzzleThemeKey.mix));
  });

  final mockBatchStorage = MockPuzzleBatchStorage();
  final mockHistoryStorage = MockPuzzleStorage();

  group('PuzzleScreen', () {
    // iOS skipped: the liquid glass app bar wraps each `GlassBarItem.custom` in an unlabelled
    // button (https://github.com/sdegenaar/liquid_glass_widgets/issues/432). Run it on iOS again
    // once that is fixed.
    testWidgets(
      'meets accessibility guidelines',
      variant: const TargetPlatformVariant({TargetPlatform.android}),
      (WidgetTester tester) async {
        final SemanticsHandle handle = tester.ensureSemantics();

        final app = await makeTestProviderScopeApp(
          tester,
          home: PuzzleScreen(
            angle: const PuzzleTheme(PuzzleThemeKey.mix),
            puzzleId: puzzle.puzzle.id,
          ),
          overrides: {
            puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
              (ref) => mockBatchStorage,
            ),
            puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
          },
        );

        when(() => mockHistoryStorage.fetch(puzzleId: puzzle.puzzle.id))
            .thenAnswer((_) async => puzzle);

        await tester.pumpWidget(app);

        // wait for the puzzle to load
        await tester.pump(const Duration(milliseconds: 200));

        await meetsTapTargetGuideline(tester);

        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets('Loads puzzle directly by passing a puzzleId', variant: kPlatformVariant, (
      tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          puzzleId: puzzle.puzzle.id,
        ),
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle.puzzle.id))
          .thenAnswer((_) async => puzzle);

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Chessboard), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);
    });

    testWidgets('Moves the puzzle board to the preferred side in landscape', (tester) async {
      when(() => mockHistoryStorage.fetch(puzzleId: puzzle.puzzle.id))
          .thenAnswer((_) async => puzzle);
      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          puzzleId: puzzle.puzzle.id,
        ),
        surfaceSize: const Size(1280, 800),
        overrides: {
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));
      final board = find.byType(Chessboard);
      final feedback = find.text('Your turn');
      expect(tester.getRect(board).right, lessThan(tester.getRect(feedback).left));

      final container = ProviderScope.containerOf(tester.element(board));
      await container.read(boardPreferencesProvider.notifier).setLandscapeBoardPosition(.right);
      await tester.pump();
      expect(tester.getRect(board).left, greaterThan(tester.getRect(feedback).right));
    }, variant: kPlatformVariant);

    testWidgets('Warns the user when the server rate-limits solve submissions', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          puzzleId: puzzle.puzzle.id,
        ),
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
        authUser: fakeAuthUser,
      );

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle.puzzle.id))
          .thenAnswer((_) async => puzzle);

      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));

      // arm the solve back-off, as a 429 on a solve flush would; the screen
      // watches it and warns the user with the rejected count.
      final container = ProviderScope.containerOf(tester.element(find.byType(PuzzleScreen)));
      container.read(puzzleSolveLimiterProvider.notifier).markLimited(7);
      await tester.pump();

      expect(find.textContaining('You solved 7 puzzles'), findsOneWidget);
    });

    testWidgets(
      'Changing the offline puzzles setting updates the displayed value and fills the queue',
      variant: kPlatformVariant,
      (tester) async {
        // The offline-puzzles setting change triggers a one-time queue fill, so
        // the mocks must serve the fill's storage reads/writes and a batch
        // response for the deficit request.
        int nbSelectReq = 0;
        final mockClient = MockClient((request) {
          if (request.method == 'GET' && request.url.path == '/api/puzzle/batch/mix') {
            nbSelectReq++;
            return mockResponse(batchOf1, 200);
          }
          return mockResponse('', 404);
        });

        // Use fresh mocks local to this test so the fill's `any`-matcher stubs
        // don't leak into other tests sharing the module-level mocks.
        final batchStorage = MockPuzzleBatchStorage();
        final historyStorage = MockPuzzleStorage();

        final app = await makeTestProviderScopeApp(
          tester,
          home: PuzzleScreen(
            angle: const PuzzleTheme(PuzzleThemeKey.mix),
            puzzleId: puzzle.puzzle.id,
          ),
          overrides: {
            puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
              (ref) => batchStorage,
            ),
            puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => historyStorage),
            lichessClientProvider: lichessClientProvider.overrideWith(
              (ref) => LichessClient(mockClient, ref),
            ),
          },
          // The offline-puzzles setting is a logged-in-only feature, so the
          // tile is only rendered for an authenticated user.
          authUser: fakeAuthUser,
        );

        when(() => historyStorage.fetch(puzzleId: puzzle.puzzle.id))
            .thenAnswer((_) async => puzzle);
        // Queue starts full enough for the deficit fetch to append once.
        when(
          () => batchStorage.fetch(
            userId: any(named: 'userId'),
            angle: any(named: 'angle'),
          ),
        ).thenAnswer((_) async => PuzzleBatch(solved: IList(const []), unsolved: IList([puzzle])));
        when(
          () => batchStorage.save(
            userId: any(named: 'userId'),
            angle: any(named: 'angle'),
            data: any(named: 'data'),
          ),
        ).thenAnswer((_) async {});

        await tester.pumpWidget(app);

        // wait for the puzzle to load
        await tester.pump(const Duration(milliseconds: 200));

        // open settings
        // The pinned app bar buttons are drawn a frame later.
        await tester.pump();
        await tester.tap(find.byIcon(Icons.settings).hitTestable());
        await tester.pumpAndSettle();

        // the offline puzzles tile shows the default value
        final tileFinder = find.widgetWithText(SettingsListTile, 'Offline puzzles');
        expect(tileFinder, findsOneWidget);
        expect(tester.widget<SettingsListTile>(tileFinder).settingsValue, '100');

        // open the choice picker and select a larger value
        await tester.tap(tileFinder);
        await tester.pumpAndSettle();
        await tester.tap(find.text('200').last);
        await tester.pumpAndSettle();

        // the tile reflects the new value
        expect(tester.widget<SettingsListTile>(tileFinder).settingsValue, '200');

        // the change triggered the offline queue fill
        expect(nbSelectReq, greaterThan(0));
      },
    );

    testWidgets(
      'Offline puzzles setting is hidden for anonymous players',
      variant: kPlatformVariant,
      (tester) async {
        final batchStorage = MockPuzzleBatchStorage();
        final historyStorage = MockPuzzleStorage();

        final app = await makeTestProviderScopeApp(
          tester,
          home: PuzzleScreen(
            angle: const PuzzleTheme(PuzzleThemeKey.mix),
            puzzleId: puzzle.puzzle.id,
          ),
          overrides: {
            puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
              (ref) => batchStorage,
            ),
            puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => historyStorage),
          },
          // No authUser: an anonymous player must not see the setting, because
          // the larger offline queue is a logged-in-only feature.
        );

        when(() => historyStorage.fetch(puzzleId: puzzle.puzzle.id))
            .thenAnswer((_) async => puzzle);
        when(
          () => batchStorage.fetch(
            userId: any(named: 'userId'),
            angle: any(named: 'angle'),
          ),
        ).thenAnswer((_) async => PuzzleBatch(solved: IList(const []), unsolved: IList([puzzle])));

        await tester.pumpWidget(app);
        await tester.pump(const Duration(milliseconds: 200));

        // open settings
        // The pinned app bar buttons are drawn a frame later.
        await tester.pump();
        await tester.tap(find.byIcon(Icons.settings).hitTestable());
        await tester.pumpAndSettle();

        // the offline puzzles tile is not shown for an anonymous player
        expect(find.widgetWithText(SettingsListTile, 'Offline puzzles'), findsNothing);
      },
    );

    testWidgets('Offline puzzles setting is hidden for non-mix angles', variant: kPlatformVariant, (
      tester,
    ) async {
      // Enter through the puzzle-stream path (no puzzleId) so the loaded context
      // keeps the requested angle; loading a puzzle by id always tags the
      // context as mix. The configurable queue is limited to mix, so the tile
      // must not show for an opening angle, even for a logged-in user.
      final batchStorage = MockPuzzleBatchStorage();
      final historyStorage = MockPuzzleStorage();

      // stored queue already covers the non-mix cap, so nextPuzzle needs no fetch
      final fullQueue = PuzzleBatch(
        solved: IList(const []),
        unsolved: IList([for (var i = 0; i < kFixedOfflineQueueLength; i++) puzzle]),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleScreen(angle: PuzzleOpening('A00')),
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => batchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => historyStorage),
        },
        authUser: fakeAuthUser,
      );

      when(
        () => batchStorage.fetch(
          userId: any(named: 'userId'),
          angle: any(named: 'angle'),
        ),
      ).thenAnswer((_) async => fullQueue);

      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 200));

      // The pinned app bar buttons are drawn a frame later.
      await tester.pump();
      await tester.tap(find.byIcon(Icons.settings).hitTestable());
      await tester.pumpAndSettle();

      expect(find.widgetWithText(SettingsListTile, 'Offline puzzles'), findsNothing);
    });

    testWidgets('Loads next puzzle when no puzzleId is passed', (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleScreen(angle: PuzzleTheme(PuzzleThemeKey.mix)),
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      when(() => mockBatchStorage.fetch(userId: null, angle: const PuzzleTheme(PuzzleThemeKey.mix)))
          .thenAnswer((_) async => batch);

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      expect(find.byType(Chessboard), findsNothing);
      expect(find.text('Your turn'), findsNothing);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Chessboard), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);
    });

    testWidgets('solves a puzzle and loads the next one', variant: kPlatformVariant, (
      tester,
    ) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/puzzle/batch/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle2.puzzle.id))
          .thenAnswer((_) async => puzzle2);

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          puzzleId: puzzle2.puzzle.id,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith((ref) {
            return mockBatchStorage;
          }),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: null,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: null, angle: const PuzzleTheme(PuzzleThemeKey.mix)))
          .thenAnswer((_) async => batch);

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Chessboard), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);

      // before the first move is played, puzzle is not interactable
      expect(boardHasPiece(tester, Square.g4, Piece.blackRook), isTrue);
      final boardRect = tester.getRect(find.byType(Chessboard));
      await tester.tapAt(squareOffset(Square.g4, boardRect, orientation: Side.black));
      await tester.pump();
      expect(getBoardSelectedSquare(tester), isNull);

      const orientation = Side.black;

      // wait for first move to be played
      await tester.pump(const Duration(milliseconds: 1500));

      // in play mode we don't see the continue button
      expect(find.byIcon(CupertinoIcons.play_arrow_solid), findsNothing);
      // in play mode we see the solution button
      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);

      expect(boardHasPiece(tester, Square.g4, Piece.blackRook), isTrue);
      expect(boardHasPiece(tester, Square.h8, Piece.whiteQueen), isTrue);

      await playMove(tester, 'g4', 'h4', orientation: orientation);

      expect(boardHasPiece(tester, Square.h4, Piece.blackRook), isTrue);
      expect(find.text('Best move!'), findsOneWidget);

      // wait for line reply and move animation
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(boardHasPiece(tester, Square.h4, Piece.whiteQueen), isTrue);

      await playMove(tester, 'b4', 'h4', orientation: orientation);

      expect(boardHasPiece(tester, Square.h4, Piece.blackRook), isTrue);
      expect(find.text('Success!'), findsOneWidget);

      // wait for move animation
      await tester.pumpAndSettle();

      // called once to save solution and once after fetching a new puzzle
      verify(saveDBReq).called(2);

      expect(find.byIcon(CupertinoIcons.play_arrow_solid), findsOneWidget);
      expect(find.byIcon(Icons.flag_outlined), findsNothing);

      await tester.tap(find.byIcon(CupertinoIcons.play_arrow_solid));

      // await for new puzzle load
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Success!'), findsNothing);
      expect(find.text('Your turn'), findsOneWidget);
    });

    testWidgets('plays a premove once the opponent has replied', variant: kPlatformVariant, (
      tester,
    ) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/puzzle/batch/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle2.puzzle.id))
          .thenAnswer((_) async => puzzle2);

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          puzzleId: puzzle2.puzzle.id,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith((ref) {
            return mockBatchStorage;
          }),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: null,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: null, angle: const PuzzleTheme(PuzzleThemeKey.mix)))
          .thenAnswer((_) async => batch);
      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load and the first move to be played
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 1500));

      const orientation = Side.black;

      await playMove(tester, 'g4', 'h4', orientation: orientation);
      expect(boardHasPiece(tester, Square.h4, Piece.blackRook), isTrue);

      // premove the recapture while waiting for the opponent's reply
      await playMove(tester, 'b4', 'h4', orientation: orientation);
      expect(boardHasPremove(tester, const NormalMove(from: Square.b4, to: Square.h4)), isTrue);

      // the opponent replies Qxh4 and the premove is played right away
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(boardHasPremove(tester, const NormalMove(from: Square.b4, to: Square.h4)), isFalse);
      expect(boardHasPiece(tester, Square.h4, Piece.blackRook), isTrue);
      expect(boardHasPiece(tester, Square.b4, Piece.blackRook), isFalse);
      expect(find.text('Success!'), findsOneWidget);

      // called once to save solution and once after fetching a new puzzle
      verify(saveDBReq).called(2);
    });

    testWidgets('clears the premove when a wrong move is taken back', variant: kPlatformVariant, (
      tester,
    ) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/puzzle/batch/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle2.puzzle.id))
          .thenAnswer((_) async => puzzle2);

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          puzzleId: puzzle2.puzzle.id,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith((ref) {
            return mockBatchStorage;
          }),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: null,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: null, angle: const PuzzleTheme(PuzzleThemeKey.mix)))
          .thenAnswer((_) async => batch);
      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load and the first move to be played
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 1500));

      const orientation = Side.black;

      await playMove(tester, 'g4', 'f4', orientation: orientation);
      expect(find.text("That's not the move!"), findsOneWidget);

      expect(find.image(const AssetImage('assets/images/board-glyphs/fail.webp')), findsOneWidget);

      // premove before the wrong move is taken back
      await playMove(tester, 'f4', 'f1', orientation: orientation);
      expect(boardHasPremove(tester, const NormalMove(from: Square.f4, to: Square.f1)), isTrue);

      // the wrong move is taken back: the position is not a continuation, so the premove is
      // dropped instead of being played
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(boardHasPiece(tester, Square.g4, Piece.blackRook), isTrue);
      expect(boardHasPiece(tester, Square.f1, Piece.blackRook), isFalse);
      expect(tester.widget<Chessboard>(find.byType(Chessboard)).controller.premove, isNull);
      expect(find.image(const AssetImage('assets/images/board-glyphs/fail.webp')), findsNothing);

      // called once to save solution and once after fetching a new puzzle
      verify(saveDBReq).called(2);
    });

    for (final showRatings in ShowRatings.values) {
      testWidgets('fails a puzzle, (showRatings: $showRatings)', variant: kPlatformVariant, (
        tester,
      ) async {
        final mockClient = MockClient((request) {
          if (request.url.path == '/api/puzzle/batch/mix') {
            return mockResponse(batchOf1, 200);
          }
          return mockResponse('', 404);
        });

        when(() => mockHistoryStorage.fetch(puzzleId: puzzle2.puzzle.id))
            .thenAnswer((_) async => puzzle2);

        final app = await makeTestProviderScopeApp(
          tester,
          home: PuzzleScreen(
            angle: const PuzzleTheme(PuzzleThemeKey.mix),
            puzzleId: puzzle2.puzzle.id,
          ),
          overrides: {
            lichessClientProvider: lichessClientProvider.overrideWith((ref) {
              return LichessClient(mockClient, ref);
            }),
            puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith((ref) {
              return mockBatchStorage;
            }),
            puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
            showRatingsPrefProvider: showRatingsPrefProvider.overrideWith((ref) {
              return showRatings;
            }),
          },
        );

        when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

        Future<void> saveDBReq() => mockBatchStorage.save(
          userId: null,
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          data: any(named: 'data'),
        );
        when(saveDBReq).thenAnswer((_) async {});
        when(
          () => mockBatchStorage.fetch(userId: null, angle: const PuzzleTheme(PuzzleThemeKey.mix)),
        ).thenAnswer((_) async => batch);

        await tester.pumpWidget(app);

        // wait for the puzzle to load
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byType(Chessboard), findsOneWidget);
        expect(find.text('Your turn'), findsOneWidget);

        const orientation = Side.black;

        // await for first move to be played
        await tester.pump(const Duration(milliseconds: 1500));

        expect(boardHasPiece(tester, Square.g4, Piece.blackRook), isTrue);

        await playMove(tester, 'g4', 'f4', orientation: orientation);

        expect(find.text("That's not the move!"), findsOneWidget);

        // wait for move cancel and animation
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();

        // can still play the puzzle
        expect(boardHasPiece(tester, Square.g4, Piece.blackRook), isTrue);

        await playMove(tester, 'g4', 'h4', orientation: orientation);

        expect(boardHasPiece(tester, Square.h4, Piece.blackRook), isTrue);
        expect(find.text('Best move!'), findsOneWidget);

        // wait for line reply and move animation
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();

        await playMove(tester, 'b4', 'h4', orientation: orientation);

        expect(boardHasPiece(tester, Square.h4, Piece.blackRook), isTrue);
        expect(find.text('Puzzle complete!'), findsOneWidget);
        final expectedPlayedXTimes =
            'Played ${puzzle2.puzzle.plays.toString().localizeNumbers()} times.';
        expect(
          find.text(
            showRatings == ShowRatings.no
                ? expectedPlayedXTimes
                : 'Rating: ${puzzle2.puzzle.rating}. $expectedPlayedXTimes',
          ),
          findsOneWidget,
        );

        // wait for move animation
        await tester.pumpAndSettle();

        // called once to save solution and once after fetching a new puzzle
        verify(saveDBReq).called(2);
      });
    }

    testWidgets('view solution', variant: kPlatformVariant, (tester) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/puzzle/batch/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          puzzleId: puzzle2.puzzle.id,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith((ref) {
            return mockBatchStorage;
          }),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle2.puzzle.id))
          .thenAnswer((_) async => puzzle2);

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: null,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: null, angle: const PuzzleTheme(PuzzleThemeKey.mix)))
          .thenAnswer((_) async => batch);

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Chessboard), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);

      // await for first move to be played
      await tester.pump(const Duration(milliseconds: 1500));

      expect(boardHasPiece(tester, Square.g4, Piece.blackRook), isTrue);

      // Help button should still be disabled
      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
      expect(
        tester
            .firstWidget<BottomBarButton>(
              find.ancestor(
                of: find.byIcon(Icons.flag_outlined),
                matching: find.byType(BottomBarButton),
              ),
            )
            .enabled,
        isFalse,
      );

      // wait for the solution button to be enabled
      await tester.pump(const Duration(seconds: 4));

      await tester.tap(find.byIcon(Icons.flag_outlined));

      // wait for solution replay animation to finish
      await tester.pump(const Duration(seconds: 1));

      expect(boardHasPiece(tester, Square.h4, Piece.blackRook), isTrue);
      expect(boardHasPiece(tester, Square.h8, Piece.whiteQueen), isTrue);
      expect(find.text('Puzzle complete!'), findsOneWidget);
      expect(find.image(const AssetImage('assets/images/board-glyphs/good.webp')), findsOneWidget);

      final nextMoveBtnEnabled = find.byWidgetPredicate(
        (widget) =>
            widget is BottomBarButton &&
            widget.icon == CupertinoIcons.chevron_forward &&
            widget.enabled,
      );
      expect(nextMoveBtnEnabled, findsOneWidget);

      // advance to next move of solution
      await tester.tap(nextMoveBtnEnabled);
      await tester.pump();
      expect(find.image(const AssetImage('assets/images/board-glyphs/good.webp')), findsNothing);

      expect(find.byIcon(CupertinoIcons.play_arrow_solid), findsOneWidget);

      // called once to save solution and once after fetching a new puzzle
      verify(saveDBReq).called(2);
    });

    for (final isRatedPreference in [true, false]) {
      testWidgets(
        'puzzle rating is saved correctly, (isRatedPreference: $isRatedPreference)',
        variant: kPlatformVariant,
        (WidgetTester tester) async {
          final mockClient = MockClient((request) {
            if (request.url.path == '/api/puzzle/batch/mix') {
              return mockResponse(batchOf1, 200);
            }
            return mockResponse('', 404);
          });

          final app = await makeTestProviderScopeApp(
            tester,
            home: PuzzleScreen(
              angle: const PuzzleTheme(PuzzleThemeKey.mix),
              puzzleId: puzzle2.puzzle.id,
            ),
            overrides: {
              lichessClientProvider: lichessClientProvider.overrideWith((ref) {
                return LichessClient(mockClient, ref);
              }),
              puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
                (ref) => mockBatchStorage,
              ),
              puzzleStorageProvider: puzzleStorageProvider.overrideWith(
                (ref) => mockHistoryStorage,
              ),
              puzzlePreferencesProvider: puzzlePreferencesProvider.overrideWith(
                () => MockPuzzlePreferences(isRatedPreference),
              ),
            },
            authUser: fakeAuthUser,
          );

          Future<void> saveDBReq() => mockBatchStorage.save(
            userId: fakeAuthUser.user.id,
            angle: const PuzzleTheme(PuzzleThemeKey.mix),
            data: captureAny(named: 'data'),
          );
          when(saveDBReq).thenAnswer((_) async {});
          when(
            () => mockBatchStorage.fetch(
              userId: fakeAuthUser.user.id,
              angle: const PuzzleTheme(PuzzleThemeKey.mix),
            ),
          ).thenAnswer((_) async => batch);

          when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle')))
              .thenAnswer((_) async {});

          await tester.pumpWidget(app);

          // wait for the puzzle to load
          await tester.pump(const Duration(milliseconds: 200));

          // wait for first move to be played and view solution button to appear
          await tester.pump(const Duration(seconds: 5));

          // view solution
          expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
          await tester.tap(find.byIcon(Icons.flag_outlined));

          // wait for solution replay animation to finish
          await tester.pump(const Duration(seconds: 1));

          // check puzzle was saved as isRatedPreference
          final captured = verify(saveDBReq).captured.map((e) => e as PuzzleBatch).toList();
          expect(captured.length, 2);
          expect(captured[0].solved, [
            PuzzleSolution(id: puzzle2.puzzle.id, win: false, rated: isRatedPreference),
          ]);
          expect(captured[1].solved.length, 0);
        },
      );
    }

    testWidgets('a replayed puzzle shows its new result in the session, not the old rating diff', (
      tester,
    ) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/puzzle/batch/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle2.puzzle.id))
          .thenAnswer((_) async => puzzle2);

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          puzzleId: puzzle2.puzzle.id,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
          showRatingsPrefProvider: showRatingsPrefProvider.overrideWith((ref) => ShowRatings.yes),
        },
        authUser: fakeAuthUser,
        defaultPreferences: {
          // the puzzle was already solved in this session, as a rated attempt
          'puzzle_session.${fakeAuthUser.user.id}': jsonEncode(
            PuzzleSessionData(
              angle: const PuzzleTheme(PuzzleThemeKey.mix),
              attempts: IList([PuzzleAttempt(id: puzzle2.puzzle.id, win: true, ratingDiff: 8)]),
              lastUpdatedAt: DateTime.now(),
            ).toJson(),
          ),
        },
      );

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: fakeAuthUser.user.id,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(
        () => mockBatchStorage.fetch(
          userId: fakeAuthUser.user.id,
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
        ),
      ).thenAnswer((_) async => batch);
      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      final session = find.byType(PuzzleSessionWidget);
      expect(find.descendant(of: session, matching: find.text('+8')), findsOneWidget);

      // wait for first move to be played, then for the solution button to be enabled
      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pump(const Duration(seconds: 4));

      // give up on the replay
      await tester.tap(find.byIcon(Icons.flag_outlined));
      await tester.pump(const Duration(seconds: 1));

      expect(find.descendant(of: session, matching: find.text('+8')), findsNothing);
      expect(find.descendant(of: session, matching: find.byIcon(Icons.close)), findsOneWidget);

      // called once to save solution and once after fetching a new puzzle
      verify(saveDBReq).called(2);
    });

    testWidgets('puzzle rating is saved correctly when hint is used', variant: kPlatformVariant, (
      WidgetTester tester,
    ) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/puzzle/batch/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          puzzleId: puzzle2.puzzle.id,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
          puzzlePreferencesProvider: puzzlePreferencesProvider.overrideWith(
            () => MockPuzzlePreferences(true),
          ),
        },
        authUser: fakeAuthUser,
      );

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: fakeAuthUser.user.id,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        data: captureAny(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(
        () => mockBatchStorage.fetch(
          userId: fakeAuthUser.user.id,
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
        ),
      ).thenAnswer((_) async => batch);

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      // wait for first move to be played and hint/view solution buttons to appear
      await tester.pump(const Duration(seconds: 5));

      // check possible hint widgets before hint is set
      final customPaintWidgetsBefore = find.byType(CustomPaint).evaluate().toSet();

      // get hint and wait for it to show
      expect(find.byIcon(Icons.lightbulb_outline), findsOneWidget);
      await tester.tap(find.byIcon(Icons.lightbulb_outline));
      await tester.pump(const Duration(milliseconds: 100));

      // check hint is set
      final customPaintWidgetsAfter = find.byType(CustomPaint).evaluate();
      expect(customPaintWidgetsAfter.length, customPaintWidgetsBefore.length + 1);
      final diff = customPaintWidgetsAfter.toSet().difference(customPaintWidgetsBefore);
      expect(diff.length, 1);
      expect((diff.first.widget as CustomPaint).painter.runtimeType.toString(), '_CirclePainter');

      // view solution
      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.flag_outlined));

      // wait for solution replay animation to finish
      await tester.pump(const Duration(seconds: 1));

      // go to next puzzle
      expect(find.byIcon(CupertinoIcons.play_arrow_solid), findsOneWidget);
      await tester.tap(find.byIcon(CupertinoIcons.play_arrow_solid));

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      // wait for first move to be played and hint/view solution buttons to appear
      await tester.pump(const Duration(seconds: 5));

      // view solution
      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.flag_outlined));

      // wait for solution replay animation to finish
      await tester.pump(const Duration(seconds: 1));

      // check first puzzle was unrated due to hint
      // and following puzzles are still rated when not using the hint
      final captured = verify(saveDBReq).captured.map((e) => e as PuzzleBatch).toList();
      expect(captured.length, 4);
      expect(captured[0].solved, [PuzzleSolution(id: puzzle2.puzzle.id, win: false, rated: false)]);
      expect(captured[1].solved.length, 0);
      expect(captured[2].solved, [PuzzleSolution(id: puzzle.puzzle.id, win: false, rated: true)]);
      expect(captured[3].solved.length, 0);
    });
  });

  testWidgets('Open as casual to not send the result', variant: kPlatformVariant, (
    WidgetTester tester,
  ) async {
    final mockClient = MockClient((request) {
      if (request.url.path == '/api/puzzle/batch/mix') {
        return mockResponse(emptyBatch, 200);
      }
      return mockResponse('', 404);
    });

    final app = await makeTestProviderScopeApp(
      tester,
      home: PuzzleScreen(
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        puzzleId: puzzle2.puzzle.id,
        openCasual: true,
      ),
      overrides: {
        lichessClientProvider: lichessClientProvider.overrideWith((ref) {
          return LichessClient(mockClient, ref);
        }),
        puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
          (ref) => mockBatchStorage,
        ),
        puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
      },
      authUser: fakeAuthUser,
    );

    Future<void> saveDBReq() => mockBatchStorage.save(
      userId: fakeAuthUser.user.id,
      angle: const PuzzleTheme(PuzzleThemeKey.mix),
      data: captureAny(named: 'data'),
    );
    when(saveDBReq).thenAnswer((_) async {});
    when(
      () => mockBatchStorage.fetch(
        userId: fakeAuthUser.user.id,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
      ),
    ).thenAnswer((_) async => batch);

    when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

    await tester.pumpWidget(app);

    // wait for the puzzle to load
    await tester.pump(const Duration(milliseconds: 200));

    // open settings
    // The pinned app bar buttons are drawn a frame later.
    await tester.pump();
    await tester.tap(find.byIcon(Icons.settings).hitTestable());
    await tester.pumpAndSettle();

    // see the disabled rating switch
    expect(find.widgetWithText(SwitchSettingTile, 'Rated'), findsOneWidget);
    expect(
      tester.widget<SwitchSettingTile>(find.widgetWithText(SwitchSettingTile, 'Rated')).value,
      isFalse,
    );
    // the switch is disabled
    expect(
      tester.widget<SwitchSettingTile>(find.widgetWithText(SwitchSettingTile, 'Rated')).onChanged,
      null,
    );

    // close the settings sheet
    await tester.tap(
      find
          .byIcon(
            debugDefaultTargetPlatformOverride == TargetPlatform.iOS
                ? Icons.close_rounded
                : Icons.close,
          )
          .hitTestable(),
    );

    // wait for first move to be played and view solution button to appear
    await tester.pump(const Duration(seconds: 5));

    // view solution
    expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.flag_outlined));

    // wait for solution replay animation to finish
    await tester.pump(const Duration(seconds: 1));

    // check puzzle was not added to the solved list
    final captured = verify(saveDBReq).captured.map((e) => e as PuzzleBatch).toList();
    expect(captured.length, 1);
    expect(captured[0].solved.length, 0);
  });
  testWidgets(
    'can navigate backward and forward through history during play',
    variant: kPlatformVariant,
    (tester) async {
      final mockClient = MockClient((request) {
        if (request.url.path == '/api/puzzle/batch/mix') {
          return mockResponse(batchOf1, 200);
        }
        return mockResponse('', 404);
      });

      when(() => mockHistoryStorage.fetch(puzzleId: puzzle2.puzzle.id))
          .thenAnswer((_) async => puzzle2);

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          puzzleId: puzzle2.puzzle.id,
        ),
        overrides: {
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith((ref) {
            return mockBatchStorage;
          }),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: null,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: null, angle: const PuzzleTheme(PuzzleThemeKey.mix)))
          .thenAnswer((_) async => batch);

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      const orientation = Side.black;

      // wait for previous opponent's move to be played
      await tester.pump(const Duration(milliseconds: 1500));

      expect(boardHasPiece(tester, Square.g4, Piece.blackRook), isTrue);

      bool isPrevEnabled() {
        return tester
                .widget<BottomBarButton>(
                  find.widgetWithIcon(BottomBarButton, CupertinoIcons.chevron_back),
                )
                .onTap !=
            null;
      }

      bool isNextEnabled() {
        return tester
                .widget<BottomBarButton>(
                  find.widgetWithIcon(BottomBarButton, CupertinoIcons.chevron_forward),
                )
                .onTap !=
            null;
      }

      expect(isNextEnabled(), isFalse);

      await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
      await tester.pump();

      expect(isPrevEnabled(), isFalse);
      expect(isNextEnabled(), isTrue);
      await tester.tap(find.byIcon(CupertinoIcons.chevron_forward));
      await tester.pump();

      // user plays the first correct move
      await playMove(tester, 'g4', 'h4', orientation: orientation);

      // wait for computer reply and move animation
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      // computer replied by capturing our rook with its queen
      expect(boardHasPiece(tester, Square.h4, Piece.whiteQueen), isTrue);

      expect(isPrevEnabled(), isTrue);

      // tap "Previous" once to undo the computer's reply
      await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
      await tester.pump();

      // verify we see our original bold move (black rook on h4)
      expect(boardHasPiece(tester, Square.h4, Piece.blackRook), isTrue);

      // tap "Previous" again to undo our first move
      await tester.tap(find.byIcon(CupertinoIcons.chevron_back));
      await tester.pump();

      // verify we are back at the start (black rook on g4)
      expect(boardHasPiece(tester, Square.g4, Piece.blackRook), isTrue);

      // check that the user can not play a different move in the starting position
      await playMove(tester, 'g4', 'g5', orientation: orientation);
      // check that the rook stayed on g4
      expect(boardHasPiece(tester, Square.g4, Piece.blackRook), isTrue);

      // check that the "Next" button is now enabled
      expect(isNextEnabled(), isTrue);

      // tap "Next" twice to return to the active game node
      await tester.tap(find.byIcon(CupertinoIcons.chevron_forward));
      await tester.pump();
      await tester.tap(find.byIcon(CupertinoIcons.chevron_forward));
      await tester.pump();

      // verify we are back to the current state (computer's white queen on h4)
      expect(boardHasPiece(tester, Square.h4, Piece.whiteQueen), isTrue);
    },
  );

  testWidgets(
    'Regression test for false positive alternative castling notation (#2345)',
    variant: kPlatformVariant,
    (tester) async {
      final buggyPuzzle = Puzzle(
        puzzle: PuzzleData(
          id: const PuzzleId('G9zOq'),
          initialPly: 91,
          plays: 2380,
          rating: 1387,
          solution: IList(const [
            // There was a bug where e8a8 would be interpreted as alternative castling notation and thus normalized to e8c8,
            // fooling the logic into thinking it was the correct move.
            'e8c8', 'b6c7', 'c8c7', 'c6c7', 'b1b2',
          ]),
          themes: ISet(const ['advantage', 'long', 'middlegame']),
        ),
        game: const PuzzleGame(
          rated: true,
          id: GameId('5gVQo79W'),
          perf: Perf.rapid,
          pgn: 'e4 c6 Nf3 d5 e5 Bg4 Be2 Nd7 d4 e6 Nc3 c5 b3 cxd4 Nxd4 Bxe2 Qxe2 Bb4 Bb2 Qc7 Nb5 Qc6 Nd6+ Bxd6 exd6 Qxd6 O-O-O Ngf6 g4 O-O-O Nb5 Qb6 Bd4 Qa5 Nxa7+ Kb8 a4 Ne4 Qe3 f6 f3 Nec5 g5 Qxa7 gxf6 gxf6 b4 b6 bxc5 bxc5 Ba1 Rhe8 Kd2 Qxa4 Rb1+ Kc7 Bb2 Qa5+ c3 Rb8 f4 Qa2 Kc2 Qa4+ Kd2 Qa2 Kc2 c4 Qc1 Qb3+ Kd2 Nc5 Ke2 Qb6 Ba3 Nb3 Qc2 Ra8 Qxh7+ Kc6 Bb2 Ra2 Qg6 Rd8 Qxf6 Rd6 Qf7 Nc5 Qe8+ Nd7 Kf3 Rxb2',
          black: PuzzleGamePlayer(side: Side.black, name: 'Kostas123451'),
          white: PuzzleGamePlayer(side: Side.white, name: 'ash44'),
        ),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          puzzleId: buggyPuzzle.puzzle.id,
        ),
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      when(() => mockHistoryStorage.fetch(puzzleId: buggyPuzzle.puzzle.id))
          .thenAnswer((_) async => buggyPuzzle);

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: null,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: null, angle: const PuzzleTheme(PuzzleThemeKey.mix)))
          .thenAnswer((_) async => batch);

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Chessboard), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);

      // await for first move to be played
      await tester.pump(const Duration(milliseconds: 1500));

      expect(boardHasPiece(tester, Square.b2, Piece.blackRook), isTrue);

      await playMove(tester, 'e8', 'a8', orientation: Side.white);

      expect(find.text("That's not the move!"), findsOneWidget);

      // wait for move cancel and animation
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
    },
  );
  testWidgets(
    'Regression test for castling by moving and by show solution creating different move objects (#2876)',
    variant: kPlatformVariant,
    (tester) async {
      final buggyPuzzle = Puzzle(
        puzzle: PuzzleData(
          id: const PuzzleId('9gsMd'),
          initialPly: 21,
          plays: 128846,
          rating: 2193,
          solution: IList(const ['e1g1', 'd7d6', 'f4h6']),
          themes: ISet(const [
            'middlegame',
            'short',
            'castling',
            'discoveredCheck',
            'advantage',
            'discoveredAttack',
          ]),
        ),
        game: const PuzzleGame(
          rated: true,
          id: GameId('EyRPebr1'),
          perf: Perf.rapid,
          pgn: 'e4 e5 Nc3 Nc6 f4 exf4 Nf3 Bc5 d4 Bb4 Bxf4 Nf6 Bc4 Nxe4 Bxf7+ Kxf7 Ne5+ Nxe5 Qh5+ g6 Qxe5 Nxc3',
          black: PuzzleGamePlayer(side: Side.black, name: 'Towelie1356'),
          white: PuzzleGamePlayer(side: Side.white, name: 'Faustocoppi'),
        ),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: PuzzleScreen(
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          puzzleId: buggyPuzzle.puzzle.id,
        ),
        overrides: {
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
      );

      when(() => mockHistoryStorage.fetch(puzzleId: buggyPuzzle.puzzle.id))
          .thenAnswer((_) async => buggyPuzzle);

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: null,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(() => mockBatchStorage.fetch(userId: null, angle: const PuzzleTheme(PuzzleThemeKey.mix)))
          .thenAnswer((_) async => batch);

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Chessboard), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);

      // await for first move to be played (Nxc3)
      await tester.pump(const Duration(milliseconds: 1500));

      expect(boardHasPiece(tester, Square.e1, Piece.whiteKing), isTrue);

      // Play castling move (O-O) by moving king to g1
      await playMove(tester, 'e1', 'g1', orientation: Side.white);

      // wait for the "View the solution" button to become enabled
      await tester.pump(const Duration(seconds: 4));

      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.flag_outlined));

      // Wait for the move to be triggered
      await tester.pump(const Duration(seconds: 1));

      // Wait for the move animation to complete
      await tester.pumpAndSettle();

      expect(boardHasPiece(tester, Square.h6, Piece.whiteBishop), isTrue);
    },
  );

  group('Puzzle Replay', () {
    testWidgets('Loads a replay puzzle', variant: kPlatformVariant, (tester) async {
      final replayContext = PuzzleContext(
        puzzle: puzzle2,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        userId: fakeAuthUser.user.id,
        replayRemaining: IList(const [PuzzleId('6Sz3s')]),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleScreen(angle: PuzzleTheme(PuzzleThemeKey.mix), replayDays: 30),
        overrides: {
          puzzleReplayProvider: puzzleReplayProvider.overrideWith((ref, params) {
            return replayContext;
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
        authUser: fakeAuthUser,
      );

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Chessboard), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);
    });

    testWidgets('Shows error when no puzzles to replay', variant: kPlatformVariant, (tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleScreen(angle: PuzzleTheme(PuzzleThemeKey.mix), replayDays: 30),
        overrides: {
          puzzleReplayProvider: puzzleReplayProvider.overrideWith((ref, params) {
            return null;
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
        authUser: fakeAuthUser,
      );

      await tester.pumpWidget(app);

      // wait for the provider to resolve
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('No more puzzles to replay.'), findsOneWidget);
    });

    testWidgets('Solves replay puzzle and loads the next one', variant: kPlatformVariant, (
      tester,
    ) async {
      final replayContext = PuzzleContext(
        puzzle: puzzle2,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        userId: fakeAuthUser.user.id,
        replayRemaining: IList(const [PuzzleId('6Sz3s')]),
      );

      final mockClient = MockClient((request) {
        if (request.url.path == '/api/puzzle/6Sz3s') {
          return mockResponse(puzzle1Json, 200);
        }
        return mockResponse('', 404);
      });

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleScreen(angle: PuzzleTheme(PuzzleThemeKey.mix), replayDays: 30),
        overrides: {
          puzzleReplayProvider: puzzleReplayProvider.overrideWith((ref, params) {
            return replayContext;
          }),
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
        authUser: fakeAuthUser,
      );

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: fakeAuthUser.user.id,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(
        () => mockBatchStorage.fetch(
          userId: fakeAuthUser.user.id,
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
        ),
      ).thenAnswer((_) async => batch);

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(Chessboard), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);

      const orientation = Side.black;

      // wait for first move to be played
      await tester.pump(const Duration(milliseconds: 1500));

      expect(boardHasPiece(tester, Square.g4, Piece.blackRook), isTrue);

      await playMove(tester, 'g4', 'h4', orientation: orientation);

      expect(boardHasPiece(tester, Square.h4, Piece.blackRook), isTrue);
      expect(find.text('Best move!'), findsOneWidget);

      // wait for line reply and move animation
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(boardHasPiece(tester, Square.h4, Piece.whiteQueen), isTrue);

      await playMove(tester, 'b4', 'h4', orientation: orientation);

      expect(boardHasPiece(tester, Square.h4, Piece.blackRook), isTrue);
      expect(find.text('Success!'), findsOneWidget);

      // wait for move animation
      await tester.pumpAndSettle();

      // continue button should appear to load next replay puzzle
      expect(find.byIcon(CupertinoIcons.play_arrow_solid), findsOneWidget);

      await tester.tap(find.byIcon(CupertinoIcons.play_arrow_solid));

      // await for new puzzle load
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Success!'), findsNothing);
      expect(find.text('Your turn'), findsOneWidget);
    });

    testWidgets(
      'Continue reloads the replay list when it is exhausted',
      variant: kPlatformVariant,
      (tester) async {
        var replayRequests = 0;
        final mockClient = MockClient((request) {
          if (request.url.path == '/api/puzzle/replay/30/mix') {
            replayRequests++;
            return Future<void>.delayed(Duration(milliseconds: replayRequests > 1 ? 300 : 0))
                .then((_) => mockResponse('{"replay":{"remaining":["6Sz3s"]}}', 200));
          }
          if (request.url.path == '/api/puzzle/6Sz3s') {
            return mockResponse(puzzle1Json, 200);
          }
          return mockResponse('', 404);
        });

        final app = await makeTestProviderScopeApp(
          tester,
          home: const PuzzleScreen(angle: PuzzleTheme(PuzzleThemeKey.mix), replayDays: 30),
          overrides: {
            lichessClientProvider: lichessClientProvider.overrideWith((ref) {
              return LichessClient(mockClient, ref);
            }),
            puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
              (ref) => mockBatchStorage,
            ),
            puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
          },
          authUser: fakeAuthUser,
        );

        Future<void> saveDBReq() => mockBatchStorage.save(
          userId: fakeAuthUser.user.id,
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          data: any(named: 'data'),
        );
        when(saveDBReq).thenAnswer((_) async {});
        when(
          () => mockBatchStorage.fetch(
            userId: fakeAuthUser.user.id,
            angle: const PuzzleTheme(PuzzleThemeKey.mix),
          ),
        ).thenAnswer((_) async => batch);

        when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

        await tester.pumpWidget(app);

        // wait for the puzzle to load
        await tester.pump(const Duration(milliseconds: 200));

        const orientation = Side.black;

        // wait for first move to be played
        await tester.pump(const Duration(milliseconds: 1500));

        // solve the puzzle
        await playMove(tester, 'h4', 'h2', orientation: orientation);
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();
        await playMove(tester, 'e5', 'f3', orientation: orientation);
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();
        await playMove(tester, 'b4', 'h4', orientation: orientation);

        expect(find.text('Success!'), findsOneWidget);
        await tester.pumpAndSettle();

        expect(replayRequests, 1);

        await tester.tap(find.byIcon(CupertinoIcons.play_arrow_solid));
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Your turn'), findsNothing);

        // await for new puzzle load
        await tester.pump(const Duration(milliseconds: 500));

        expect(replayRequests, 2);
        expect(find.text('No more puzzles to replay.'), findsOneWidget);
      },
    );

    testWidgets(
      'Continue offers a replay puzzle again when it was failed again',
      variant: kPlatformVariant,
      (tester) async {
        var replayRequests = 0;
        final mockClient = MockClient((request) {
          if (request.url.path == '/api/puzzle/replay/30/mix') {
            replayRequests++;
            return mockResponse('{"replay":{"remaining":["6Sz3s"]}}', 200);
          }
          if (request.url.path == '/api/puzzle/6Sz3s') {
            return mockResponse(puzzle1Json, 200);
          }
          return mockResponse('', 404);
        });

        final app = await makeTestProviderScopeApp(
          tester,
          home: const PuzzleScreen(angle: PuzzleTheme(PuzzleThemeKey.mix), replayDays: 30),
          overrides: {
            lichessClientProvider: lichessClientProvider.overrideWith((ref) {
              return LichessClient(mockClient, ref);
            }),
            puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
              (ref) => mockBatchStorage,
            ),
            puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
          },
          authUser: fakeAuthUser,
        );

        Future<void> saveDBReq() => mockBatchStorage.save(
          userId: fakeAuthUser.user.id,
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          data: any(named: 'data'),
        );
        when(saveDBReq).thenAnswer((_) async {});
        when(
          () => mockBatchStorage.fetch(
            userId: fakeAuthUser.user.id,
            angle: const PuzzleTheme(PuzzleThemeKey.mix),
          ),
        ).thenAnswer((_) async => batch);

        when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

        await tester.pumpWidget(app);

        // wait for the puzzle to load
        await tester.pump(const Duration(milliseconds: 200));

        const orientation = Side.black;

        // wait for first move to be played
        await tester.pump(const Duration(milliseconds: 1500));

        // play a wrong move
        await playMove(tester, 'h4', 'h3', orientation: orientation);

        expect(find.text("That's not the move!"), findsOneWidget);

        // wait for move cancel and animation
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();

        // solve the puzzle
        await playMove(tester, 'h4', 'h2', orientation: orientation);
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();
        await playMove(tester, 'e5', 'f3', orientation: orientation);
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();
        await playMove(tester, 'b4', 'h4', orientation: orientation);

        expect(find.text('Puzzle complete!'), findsOneWidget);
        await tester.pumpAndSettle();

        expect(replayRequests, 1);

        await tester.tap(find.byIcon(CupertinoIcons.play_arrow_solid));

        // await for new puzzle load
        await tester.pump(const Duration(milliseconds: 500));

        expect(replayRequests, 2);
        expect(find.text('Puzzle complete!'), findsNothing);
        expect(find.text('Your turn'), findsOneWidget);
      },
    );

    testWidgets('Fails a replay puzzle and can continue', variant: kPlatformVariant, (
      tester,
    ) async {
      final replayContext = PuzzleContext(
        puzzle: puzzle2,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        userId: fakeAuthUser.user.id,
        replayRemaining: IList(const [PuzzleId('6Sz3s')]),
      );

      final mockClient = MockClient((request) {
        if (request.url.path == '/api/puzzle/6Sz3s') {
          return mockResponse(puzzle1Json, 200);
        }
        return mockResponse('', 404);
      });

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleScreen(angle: PuzzleTheme(PuzzleThemeKey.mix), replayDays: 30),
        overrides: {
          puzzleReplayProvider: puzzleReplayProvider.overrideWith((ref, params) {
            return replayContext;
          }),
          lichessClientProvider: lichessClientProvider.overrideWith((ref) {
            return LichessClient(mockClient, ref);
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
        authUser: fakeAuthUser,
      );

      Future<void> saveDBReq() => mockBatchStorage.save(
        userId: fakeAuthUser.user.id,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        data: any(named: 'data'),
      );
      when(saveDBReq).thenAnswer((_) async {});
      when(
        () => mockBatchStorage.fetch(
          userId: fakeAuthUser.user.id,
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
        ),
      ).thenAnswer((_) async => batch);

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      const orientation = Side.black;

      // wait for first move to be played
      await tester.pump(const Duration(milliseconds: 1500));

      // play a wrong move
      await playMove(tester, 'g4', 'f4', orientation: orientation);

      expect(find.text("That's not the move!"), findsOneWidget);

      // wait for move cancel and animation
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      // solve the puzzle correctly
      await playMove(tester, 'g4', 'h4', orientation: orientation);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      await playMove(tester, 'b4', 'h4', orientation: orientation);

      expect(find.text('Puzzle complete!'), findsOneWidget);
      await tester.pumpAndSettle();

      // continue button should be enabled to load next replay puzzle
      expect(find.byIcon(CupertinoIcons.play_arrow_solid), findsOneWidget);

      await tester.tap(find.byIcon(CupertinoIcons.play_arrow_solid));
      await tester.pump(const Duration(milliseconds: 500));

      // next puzzle loaded
      expect(find.text('Puzzle complete!'), findsNothing);
      expect(find.text('Your turn'), findsOneWidget);
    });

    testWidgets(
      'Can retry loading the next replay puzzle when it fails to load',
      variant: kPlatformVariant,
      (tester) async {
        final replayContext = PuzzleContext(
          puzzle: puzzle2,
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          userId: fakeAuthUser.user.id,
          replayRemaining: IList(const [PuzzleId('6Sz3s')]),
        );

        var nextPuzzleRequests = 0;
        final mockClient = MockClient((request) {
          if (request.url.path == '/api/puzzle/6Sz3s') {
            nextPuzzleRequests++;
            return nextPuzzleRequests < 3 ? mockResponse('', 500) : mockResponse(puzzle1Json, 200);
          }
          return mockResponse('', 404);
        });

        final app = await makeTestProviderScopeApp(
          tester,
          home: const PuzzleScreen(angle: PuzzleTheme(PuzzleThemeKey.mix), replayDays: 30),
          overrides: {
            puzzleReplayProvider: puzzleReplayProvider.overrideWith((ref, params) {
              return replayContext;
            }),
            lichessClientProvider: lichessClientProvider.overrideWith((ref) {
              return LichessClient(mockClient, ref);
            }),
            puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
              (ref) => mockBatchStorage,
            ),
            puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
          },
          authUser: fakeAuthUser,
        );

        Future<void> saveDBReq() => mockBatchStorage.save(
          userId: fakeAuthUser.user.id,
          angle: const PuzzleTheme(PuzzleThemeKey.mix),
          data: any(named: 'data'),
        );
        when(saveDBReq).thenAnswer((_) async {});
        when(
          () => mockBatchStorage.fetch(
            userId: fakeAuthUser.user.id,
            angle: const PuzzleTheme(PuzzleThemeKey.mix),
          ),
        ).thenAnswer((_) async => batch);

        when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

        await tester.pumpWidget(app);

        // wait for the puzzle to load
        await tester.pump(const Duration(milliseconds: 200));

        final container = ProviderScope.containerOf(tester.element(find.byType(PuzzleScreen)));
        final events = <UiEvent>[];
        final subscription = container.read(uiEventBusProvider).stream.listen(events.add);
        addTearDown(subscription.cancel);

        const orientation = Side.black;

        // wait for first move to be played
        await tester.pump(const Duration(milliseconds: 1500));

        // play a wrong move
        await playMove(tester, 'g4', 'f4', orientation: orientation);

        expect(find.text("That's not the move!"), findsOneWidget);

        // wait for move cancel and animation
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();

        // solve the puzzle correctly
        await playMove(tester, 'g4', 'h4', orientation: orientation);
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();
        await playMove(tester, 'b4', 'h4', orientation: orientation);

        expect(find.text('Puzzle complete!'), findsOneWidget);
        await tester.pumpAndSettle();

        // continue button should be enabled to load next replay puzzle
        final continueBtn = find.byWidgetPredicate(
          (widget) =>
              widget is BottomBarButton &&
              widget.icon == CupertinoIcons.play_arrow_solid &&
              widget.enabled,
        );
        expect(continueBtn, findsOneWidget);
        expect(nextPuzzleRequests, 1);
        expect(events.whereType<ShowErrorEvent>().map((event) => event.message), [
          'Error loading next puzzle',
        ]);

        await tester.tap(find.byIcon(CupertinoIcons.play_arrow_solid));
        await tester.pump(const Duration(milliseconds: 500));

        expect(continueBtn, findsOneWidget);
        expect(nextPuzzleRequests, 2);
        expect(events.whereType<ShowErrorEvent>(), hasLength(2));

        await tester.tap(find.byIcon(CupertinoIcons.play_arrow_solid));

        // await for new puzzle load
        await tester.pump(const Duration(milliseconds: 500));

        expect(nextPuzzleRequests, 3);
        expect(find.text('Puzzle complete!'), findsNothing);
        expect(find.text('Your turn'), findsOneWidget);
      },
    );

    testWidgets('Settings hide difficulty and rated in replay mode', variant: kPlatformVariant, (
      tester,
    ) async {
      final replayContext = PuzzleContext(
        puzzle: puzzle2,
        angle: const PuzzleTheme(PuzzleThemeKey.mix),
        userId: fakeAuthUser.user.id,
        replayRemaining: IList(const [PuzzleId('6Sz3s')]),
      );

      final app = await makeTestProviderScopeApp(
        tester,
        home: const PuzzleScreen(angle: PuzzleTheme(PuzzleThemeKey.mix), replayDays: 30),
        overrides: {
          puzzleReplayProvider: puzzleReplayProvider.overrideWith((ref, params) {
            return replayContext;
          }),
          puzzleBatchStorageProvider: puzzleBatchStorageProvider.overrideWith(
            (ref) => mockBatchStorage,
          ),
          puzzleStorageProvider: puzzleStorageProvider.overrideWith((ref) => mockHistoryStorage),
        },
        authUser: fakeAuthUser,
      );

      when(() => mockHistoryStorage.save(puzzle: any(named: 'puzzle'))).thenAnswer((_) async {});

      await tester.pumpWidget(app);

      // wait for the puzzle to load
      await tester.pump(const Duration(milliseconds: 200));

      // open settings
      // The pinned app bar buttons are drawn a frame later.
      await tester.pump();
      await tester.tap(find.byIcon(Icons.settings).hitTestable());
      await tester.pumpAndSettle();

      // the difficulty selector should not be visible in replay mode
      expect(find.text('Difficulty'), findsNothing);

      // the rated switch should not be visible in replay mode
      expect(find.widgetWithText(SwitchSettingTile, 'Rated'), findsNothing);
    });
  });
}

const batchOf1 = '''
{"puzzles":[{"game":{"id":"PrlkCqOv","perf":{"key":"rapid","name":"Rapid"},"rated":true,"players":[{"name":"silverjo", "rating":1777,"color":"white"},{"name":"Robyarchitetto", "rating":1742,"color":"black"}],"pgn":"e4 Nc6 Bc4 e6 a3 g6 Nf3 Bg7 c3 Nge7 d3 O-O Be3 Na5 Ba2 b6 Qd2 Bb7 Bh6 d5 e5 d4 Bxg7 Kxg7 Qf4 Bxf3 Qxf3 dxc3 Nxc3 Nac6 Qf6+ Kg8 Rd1 Nd4 O-O c5 Ne4 Nef5 Rd2 Qxf6 Nxf6+ Kg7 Re1 h5 h3 Rad8 b4 Nh4 Re3 Nhf5 Re1 a5 bxc5 bxc5 Bc4 Ra8 Rb1 Nh4 Rdb2 Nc6 Rb7 Nxe5 Bxe6 Kxf6 Bd5 Nf5 R7b6+ Kg7 Bxa8 Rxa8 R6b3 Nd4 Rb7 Nxd3 Rd1 Ne2+ Kh2 Ndf4 Rdd7 Rf8 Ra7 c4 Rxa5 c3 Rc5 Ne6 Rc4 Ra8 a4 Rb8 a5 Rb2 a6 c2","clock":"5+8"},"puzzle":{"id":"20yWT","rating":1859,"plays":551,"initialPly":93,"solution":["a6a7","b2a2","c4c2","a2a7","d7a7"],"themes":["endgame","long","advantage","advancedPawn"]}}]}
''';

const emptyBatch = '''
{"puzzles":[]}
''';

/// JSON response for puzzle with id '6Sz3s' (same as [puzzle] in example_data.dart)
const puzzle1Json = '''
{"game":{"id":"zgBwsXLr","perf":{"key":"blitz","name":"Blitz"},"rated":true,"players":[{"name":"arroyoM10","color":"white"},{"name":"CAMBIADOR","color":"black"}],"pgn":"e4 c5 Nf3 e6 c4 Nc6 d4 cxd4 Nxd4 Bc5 Nxc6 bxc6 Be2 Ne7 O-O Ng6 Nc3 Rb8 Kh1 Bb7 f4 d5 f5 Ne5 fxe6 fxe6 cxd5 cxd5 exd5 Bxd5 Qa4+ Bc6 Qf4 Bd6 Ne4 Bxe4 Qxe4 Rb4 Qe3 Qh4 Qxa7"},"puzzle":{"id":"6Sz3s","rating":1984,"plays":68176,"initialPly":40,"solution":["h4h2","h1h2","e5f3","h2h3","b4h4"],"themes":["middlegame","attraction","long","mateIn3","sacrifice","doubleCheck"]}}
''';
