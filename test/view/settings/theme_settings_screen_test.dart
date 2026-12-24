import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/view/settings/theme_settings_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_provider_scope.dart';

void main() {
  testWidgets('the color sliders follow the stored preferences', (tester) async {
    final app = await makeTestProviderScopeApp(tester, home: const ThemeSettingsScreen());
    await tester.pumpWidget(app);
    await tester.pump();

    await tester.scrollUntilVisible(
      find.byIcon(Icons.tune),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(find.byType(ThemeSettingsScreen)));
    await container.read(boardPreferencesProvider.notifier).adjustColors(contrast: 1.5, hue: 90);
    await tester.pump();

    final sliders = tester.widgetList<Slider>(find.byType(Slider, skipOffstage: false));
    expect(sliders.map((slider) => slider.value), containsAll([1.5, 90.0]));
  });
}
