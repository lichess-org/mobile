import 'package:dartchess/dartchess.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_layout.dart';
import 'package:lichess_mobile/src/view/analysis/analysis_screen.dart';

import '../network/fake_http_client_factory.dart';
import '../test_helpers.dart';
import '../test_provider_scope.dart';

const _gameId = GameId('abcdefgh');

/// Sam Loyd's 10 move stalemate.
const _stalemate = 'e3 a5 Qh5 Ra6 Qxa5 h5 h4 Rah6 Qxc7 f6 Qxd7+ Kf7 Qxb7 Qd3 Qxb8 Qh7 Qxc8 Kg6 Qe6';

/// Opens the computer analysis tab of an archived game.
///
/// [analysis] is the `analysis` array of the game export: one entry per move, `{}` for a move which
/// has no eval. It can be shorter than the move list.
Future<void> _showAnalysisChart(
  WidgetTester tester, {
  required String moves,
  required List<String> analysis,
}) async {
  final mockClient = MockClient((request) {
    if (request.url.path == '/game/export/$_gameId') {
      return mockResponse('''
{
  "id": "${_gameId.value}",
  "rated": true,
  "source": "lobby",
  "variant": "standard",
  "speed": "bullet",
  "perf": "bullet",
  "createdAt": 1706185945680,
  "lastMoveAt": 1706186170504,
  "status": "resign",
  "players": {
    "white": {
      "analysis": {"inaccuracy": 0, "mistake": 0, "blunder": 0, "acpl": 10},
      "user": {"name": "veloce", "id": "veloce"},
      "rating": 1789
    },
    "black": {
      "analysis": {"inaccuracy": 0, "mistake": 0, "blunder": 0, "acpl": 10},
      "user": {"name": "chabrot", "id": "chabrot"},
      "rating": 1810
    }
  },
  "winner": "white",
  "moves": "$moves",
  "analysis": [${analysis.join(',')}],
  "clock": {"initial": 120, "increment": 1, "totalTime": 160}
}
''', 200);
    }
    return mockResponse('', 404);
  });

  final app = await makeTestProviderScopeApp(
    tester,
    home: const AnalysisScreen(
      options: AnalysisOptions.archivedGame(orientation: Side.white, gameId: _gameId),
    ),
    overrides: {
      httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
        return FakeHttpClientFactory(() => mockClient);
      }),
    },
  );
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();

  await tester.tap(find.byIcon(AnalysisTab.summary.icon));
  await tester.pumpAndSettle();
}

LineChartData _chartData(WidgetTester tester) =>
    tester.widget<LineChart>(find.byType(LineChart)).data;

void main() {
  testWidgets('leaves a gap for the moves which are not analysed', (tester) async {
    await _showAnalysisChart(
      tester,
      moves: 'e4 e5 Nf3 Nc6',
      analysis: ['{}', '{"eval": 20}', '{"eval": 30}'],
    );

    final data = _chartData(tester);
    final spots = data.lineBarsData.single.spots;

    expect(spots.map((spot) => spot.isNull()), [true, false, false, true]);
    // The x axis still spans the whole game, so the gaps keep their width.
    expect(data.minX, 0);
    expect(data.maxX, 3);

    // Tapping in a gap still jumps to the move.
    final chart = tester.getRect(find.byType(LineChart));
    await tester.tapAt(chart.centerRight - const Offset(1, 0));
    await tester.pumpAndSettle();

    // First of the vertical lines is the current move indicator.
    expect(_chartData(tester).extraLinesData.verticalLines.first.x, 3);
  });

  testWidgets('plots a final checkmate, which has no eval, as the max eval', (tester) async {
    await _showAnalysisChart(
      tester,
      moves: 'f3 e5 g4 Qh4#',
      analysis: ['{"eval": -50}', '{"eval": -50}', '{"mate": -1}'],
    );

    final last = _chartData(tester).lineBarsData.single.spots.last;

    expect(last.isNull(), isFalse);
    expect(last.y, lessThan(-0.9));
  });

  testWidgets('plots a final stalemate, which has no eval, as an equal position', (tester) async {
    await _showAnalysisChart(tester, moves: _stalemate, analysis: List.filled(18, '{"eval": 900}'));

    expect(_chartData(tester).lineBarsData.single.spots.last, const FlSpot(18, 0));
  });
}
