import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('SliderSettingsTile follows a value changed from outside', (tester) async {
    Future<void> pumpWithValue(double value) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SliderSettingsTile(
            value: value,
            values: const [0, 1, 2],
            onChangeEnd: (_) {},
            labelBuilder: (value) => 'value $value',
          ),
        ),
      ),
    );

    await pumpWithValue(2);
    expect(tester.widget<Slider>(find.byType(Slider)).value, 2);

    await pumpWithValue(1);
    expect(tester.widget<Slider>(find.byType(Slider)).value, 1);
    expect(find.text('value 1.0'), findsOneWidget);
  });
}
