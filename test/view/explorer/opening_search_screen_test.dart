import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/service/opening_service.dart';
import 'package:lichess_mobile/src/view/explorer/opening_search_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../service/fake_opening_service.dart';
import '../../test_provider_scope.dart';

const _familyOpening = FullOpening(
  eco: 'C20',
  name: "King's Pawn Game",
  fen: 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -',
  pgnMoves: '1. e4',
  uciMoves: 'e2e4',
);

const _declinedOpening = FullOpening(
  eco: 'B20',
  name: "King's Pawn Game: Sicilian Defense",
  fen: 'rnbqkbnr/pp1ppppp/8/2p5/4P3/8/PPPP1PPP/RNBQKBNR w KQkq -',
  pgnMoves: '1. e4 c5',
  uciMoves: 'e2e4 c7c5',
);

const _sicilianOpening = FullOpening(
  eco: 'B20',
  name: 'Sicilian Defense',
  fen: 'rnbqkbnr/pp1ppppp/8/2p5/4P3/8/PPPP1PPP/RNBQKBNR w KQkq -',
  pgnMoves: '1. e4 c5',
  uciMoves: 'e2e4 c7c5',
);

const _analysisOptions = AnalysisOptions.pgn(
  id: StringId('opening-search-test'),
  orientation: Side.white,
  pgn: '',
  isComputerAnalysisAllowed: false,
  variant: Variant.standard,
);

void main() {
  group('OpeningSearchScreen', () {
    testWidgets('search displays matching openings and clearing returns to the tree', (
      WidgetTester tester,
    ) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const OpeningSearchScreen(analysisOptions: _analysisOptions),
        overrides: {
          openingServiceProvider: openingServiceProvider.overrideWithValue(
            const FakeOpeningService(
              openings: {'family': _familyOpening, 'declined': _declinedOpening},
              searchResults: {
                'Sicil': IListConst([_sicilianOpening]),
              },
            ),
          ),
        },
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(find.text("King's Pawn Game"), findsOneWidget);

      await tester.enterText(find.byType(SearchBar), 'Sicil');
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(find.text('Sicilian Defense'), findsOneWidget);
      expect(find.text('ECO: B20'), findsOneWidget);
      expect(find.text("King's Pawn Game"), findsNothing);

      await tester.tap(find.byTooltip('Clear'));
      await tester.pumpAndSettle();

      expect(find.text("King's Pawn Game"), findsOneWidget);
      expect(find.text('Sicilian Defense'), findsNothing);
    });

    testWidgets('shows an empty state when a search has no matches', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const OpeningSearchScreen(analysisOptions: _analysisOptions),
        overrides: {
          openingServiceProvider: openingServiceProvider.overrideWithValue(
            const FakeOpeningService(),
          ),
        },
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(SearchBar), 'NoSuchOpening');
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();

      expect(find.text('No results'), findsOneWidget);
    });

    testWidgets('tree entries expand and collapse', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const OpeningSearchScreen(analysisOptions: _analysisOptions),
        overrides: {
          openingServiceProvider: openingServiceProvider.overrideWithValue(
            const FakeOpeningService(
              openings: {'family': _familyOpening, 'declined': _declinedOpening},
            ),
          ),
        },
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('Sicilian Defense'), findsNothing);
      await tester.tap(find.byTooltip('Expand'));
      await tester.pumpAndSettle();
      expect(find.text('Sicilian Defense'), findsOneWidget);

      await tester.tap(find.byTooltip('Collapse'));
      await tester.pumpAndSettle();
      expect(find.text('Sicilian Defense'), findsNothing);
    });

    testWidgets('selecting a tree opening presents analysis options', (WidgetTester tester) async {
      final app = await makeTestProviderScopeApp(
        tester,
        home: const OpeningSearchScreen(analysisOptions: _analysisOptions),
        overrides: {
          openingServiceProvider: openingServiceProvider.overrideWithValue(
            const FakeOpeningService(
              openings: {'family': _familyOpening, 'declined': _declinedOpening},
            ),
          ),
        },
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      await tester.tap(find.text("King's Pawn Game").first);
      await tester.pumpAndSettle();

      expect(find.text('Open in new analysis'), findsOneWidget);
      expect(find.text('Replace current analysis'), findsOneWidget);
    });
  });
}
