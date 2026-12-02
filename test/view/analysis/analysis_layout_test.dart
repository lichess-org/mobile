import 'dart:convert';
import 'dart:math';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_layout.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

void main() {
  testWidgets('board background size should match board size on all surfaces', (
    WidgetTester tester,
  ) async {
    for (final surface in kTestSurfaces) {
      final app = await makeTestProviderScope(
        key: ValueKey(surface),
        tester,
        child: MaterialApp(
          home: DefaultTabController(
            length: 1,
            child: AnalysisLayout(
              pov: Side.white,
              sideToMove: Side.white,
              boardBuilder: (context, boardSize, boardRadius) {
                return StaticChessboard(
                  size: boardSize,
                  fen: 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR',
                  orientation: Side.white,
                );
              },
              bottomBar: const SizedBox(height: kBottomBarHeight),
              children: const [Center(child: Text('Analysis tab'))],
            ),
          ),
        ),
        surfaceSize: surface,
      );
      await tester.pumpWidget(app);

      final backgroundSize = tester.getSize(find.byType(SolidColorChessboardBackground));

      expect(
        backgroundSize.width,
        backgroundSize.height,
        reason: 'Board background size is square on $surface',
      );

      final boardSize = tester.getSize(find.byType(StaticChessboard));

      expect(boardSize.width, boardSize.height, reason: 'Board size is square on $surface');

      expect(
        boardSize,
        backgroundSize,
        reason: 'Board size should match background size on $surface',
      );
    }
  }, variant: kPlatformVariant);

  testWidgets('board size and table side size should be harmonious on all surfaces', (
    WidgetTester tester,
  ) async {
    for (final surface in kTestSurfaces) {
      final app = await makeTestProviderScope(
        key: ValueKey(surface),
        tester,
        child: MaterialApp(
          home: DefaultTabController(
            length: 1,
            child: AnalysisLayout(
              pov: Side.white,
              sideToMove: Side.white,
              boardBuilder: (context, boardSize, boardRadius) {
                return StaticChessboard(
                  size: boardSize,
                  fen: 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR',
                  orientation: Side.white,
                );
              },
              bottomBar: const SizedBox(height: kBottomBarHeight),
              children: const [Center(child: Text('Analysis tab'))],
            ),
          ),
        ),
        surfaceSize: surface,
      );
      await tester.pumpWidget(app);

      final isPortrait = surface.aspectRatio < 1.0;
      final isTablet = surface.shortestSide > 600;
      final boardSize = tester.getSize(find.byType(StaticChessboard));

      if (isPortrait) {
        final isShortScreen = isShortVerticalScreen(tester.element(find.byType(AnalysisLayout)));
        final expectedBoardSize = isTablet
            ? surface.width - kTabletBoardTableSidePadding * 2
            : surface.width -
                  (isShortScreen ? kShortScreenBoardSideMargin : kPhoneBoardSideMargin) * 2;
        expect(
          boardSize,
          Size(expectedBoardSize, expectedBoardSize),
          reason: 'Board size should match surface width on $surface',
        );
      } else {
        final tabBarViewSize = tester.getSize(find.byType(TabBarView));
        final goldenBoardSize = (surface.longestSide / kGoldenRatio) - 32.0;
        final defaultBoardSize = surface.shortestSide - kBottomBarHeight - 32.0;
        final minBoardSize = min(goldenBoardSize, defaultBoardSize);
        final maxBoardSize = max(goldenBoardSize, defaultBoardSize);
        // TabBarView is inside a Card so we need to account for its padding
        const cardPadding = 8.0;
        final minSideWidth = min(
          surface.longestSide - goldenBoardSize - 16.0 * 3 - cardPadding,
          250.0,
        );
        expect(
          boardSize.width,
          greaterThanOrEqualTo(minBoardSize),
          reason: 'Board size should be at least $minBoardSize on $surface',
        );
        expect(
          boardSize.width,
          lessThanOrEqualTo(maxBoardSize),
          reason: 'Board size should be at most $maxBoardSize on $surface',
        );
        expect(
          tabBarViewSize.width,
          greaterThanOrEqualTo(minSideWidth),
          reason: 'Tab bar view width should be at least $minSideWidth on $surface',
        );
      }
    }
  }, variant: kPlatformVariant);

  testWidgets('Landscape board position', (WidgetTester tester) async {
    for (final boardPosition in LandscapeBoardPosition.values) {
      const tabletSurface = Size(1280, 800);
      final app = await makeTestProviderScope(
        key: ValueKey(boardPosition),
        tester,
        child: MaterialApp(
          home: DefaultTabController(
            length: 1,
            child: AnalysisLayout(
              pov: Side.white,
              sideToMove: Side.white,
              boardBuilder: (context, boardSize, boardRadius) {
                return StaticChessboard(
                  size: boardSize,
                  fen: 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR',
                  orientation: Side.white,
                );
              },
              bottomBar: const SizedBox(height: kBottomBarHeight),
              children: const [Center(child: Text('Analysis tab'))],
            ),
          ),
        ),
        defaultPreferences: {
          PrefCategory.board.storageKey: jsonEncode(
            BoardPrefs.defaults.copyWith(landscapeBoardPosition: boardPosition).toJson(),
          ),
        },
        surfaceSize: tabletSurface,
      );
      await tester.pumpWidget(app);

      final boardTopLeft = tester.getTopLeft(find.byType(StaticChessboard));
      final tabBarTopLeft = tester.getTopLeft(find.byType(TabBarView));

      expect(
        tabBarTopLeft.dx,
        boardPosition == LandscapeBoardPosition.left
            ? greaterThan(boardTopLeft.dx)
            : lessThan(boardTopLeft.dx),
      );
    }
  }, variant: kPlatformVariant);

  testWidgets(
    'Landscape engine gauge is as tall as the board when the board is sized from the width',
    (WidgetTester tester) async {
      // Less than 250 wide beside a board as tall as the screen: the board is sized from the width,
      // and is shorter than the screen.
      const surface = Size(860, 700);
      const gaugeKey = Key('gauge');
      final app = await makeTestProviderScope(
        tester,
        child: MaterialApp(
          home: DefaultTabController(
            length: 1,
            child: AnalysisLayout(
              pov: Side.white,
              sideToMove: Side.white,
              boardBuilder: (context, boardSize, boardRadius) {
                return StaticChessboard(
                  size: boardSize,
                  fen: 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR',
                  orientation: Side.white,
                );
              },
              // Takes all the height it is given, like the engine gauge.
              engineGaugeBuilder: (context) =>
                  const SizedBox(key: gaugeKey, width: 20, height: double.infinity),
              bottomBar: const SizedBox(height: kBottomBarHeight),
              children: const [Center(child: Text('Analysis tab'))],
            ),
          ),
        ),
        surfaceSize: surface,
      );
      await tester.pumpWidget(app);

      final board = tester.getRect(find.byType(StaticChessboard));
      final gauge = tester.getRect(find.byKey(gaugeKey));
      expect(board.height, lessThan(surface.height - kBottomBarHeight - 32.0));
      expect(gauge.top, board.top);
      expect(gauge.bottom, board.bottom);
    },
    variant: kPlatformVariant,
  );
}
