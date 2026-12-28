import 'dart:convert';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/external_engine.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/service/weights_service.dart';
import 'package:lichess_mobile/src/view/analysis/engine_settings_widget.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../model/engine/fake_external_engines.dart';
import '../../model/engine/fake_stockfish_nnue_service.dart';
import '../../test_provider_scope.dart';

Future<void> _pumpWidget(
  WidgetTester tester, {
  IList<ExternalEngine> engines = const IListConst([]),
  ChessEnginePref enginePref = ChessEnginePref.sfLight,
  String? externalEngineId,
}) async {
  final app = await makeTestProviderScopeApp(
    tester,
    defaultPreferences: {
      PrefCategory.engineEvaluation.storageKey: jsonEncode(
        EngineEvaluationPrefState.defaults
            .copyWith(enginePref: enginePref, externalEngineId: externalEngineId)
            .toJson(),
      ),
    },
    overrides: {
      stockfishNnueServiceProvider: stockfishNnueServiceProvider.overrideWithValue(
        FakeStockfishNnueServiceUnavailable(),
      ),
      httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
        (ref) => externalEnginesClientFactory(engines),
      ),
    },
    authUser: fakeAuthUser,
    home: Scaffold(
      body: ListView(
        children: [EngineSettingsWidget(onSetEngineSearchTime: (_) {}, onSetEngineCores: (_) {})],
      ),
    ),
  );

  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Hides this device threads and hash size while an external engine is chosen', (
    tester,
  ) async {
    await _pumpWidget(
      tester,
      engines: const IListConst([testExternalEngine]),
      externalEngineId: testExternalEngine.id,
    );

    expect(find.text('Threads'), findsNothing);
    expect(find.text('Hash size'), findsNothing);
  });

  testWidgets('Shows NNUE download option when sfLatest is selected and missing', (tester) async {
    await _pumpWidget(tester, enginePref: ChessEnginePref.sfLatest);

    expect(find.text('Download NNUE file'), findsOne);
    expect(find.text('Show multiple arrows'), findsOne);
  });
}
