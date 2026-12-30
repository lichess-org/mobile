import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/view/user/user_stat_cards.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpRow(WidgetTester tester, IconStatRow row, {double textScale = 1.0}) =>
    tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: Material(
            child: Center(
              child: SizedBox(width: 600.0, child: SingleChildScrollView(child: row)),
            ),
          ),
        ),
      ),
    );

void main() {
  group('IconStatRow', () {
    const label = 'Time spent playing';
    const value = '123 days, 14 hours';

    int lineCount(WidgetTester tester, String text) => tester
        .renderObject<RenderParagraph>(find.text(text))
        .getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: text.length))
        .length;

    testWidgets('shows the value at the end of the line of the label', (tester) async {
      await _pumpRow(tester, const IconStatRow(icon: Icons.schedule, label: label, value: '1 day'));

      final valueRect = tester.getRect(find.text('1 day'));
      expect(valueRect.center.dy, tester.getCenter(find.text(label)).dy);
      expect(valueRect.right, tester.getRect(find.byType(IconStatRow)).right);
    });

    testWidgets('shows the value below the label when both do not fit on one line', (tester) async {
      await _pumpRow(
        tester,
        const IconStatRow(icon: Icons.schedule, label: label, value: value),
        textScale: 1.5,
      );

      expect(lineCount(tester, label), 1);
      expect(lineCount(tester, value), 1);
      expect(
        tester.getRect(find.text(value)).top,
        greaterThanOrEqualTo(tester.getRect(find.text(label)).bottom),
      );
    });
  });
}
