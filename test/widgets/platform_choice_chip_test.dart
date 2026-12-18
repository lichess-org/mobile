import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/widgets/platform_choice_chip.dart';
import 'package:material_ui/material_ui.dart';

import '../test_provider_scope.dart';

void main() {
  const iOS = TargetPlatformVariant({TargetPlatform.iOS});

  Future<void> pumpChip(WidgetTester tester, {required bool multiple}) async {
    await tester.pumpWidget(
      await makeTestProviderScopeApp(
        tester,
        home: Scaffold(
          body: Center(
            child: PlatformChoiceChip(
              label: const Text('Chip'),
              selected: true,
              multiple: multiple,
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('an iOS choice chip reads as a checked option of a set', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpChip(tester, multiple: false);

    expect(
      tester.getSemantics(find.text('Chip')),
      isSemantics(
        label: 'Chip',
        isInMutuallyExclusiveGroup: true,
        hasCheckedState: true,
        isChecked: true,
      ),
    );
    semantics.dispose();
  }, variant: iOS);

  testWidgets('an iOS filter chip reads as toggled', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpChip(tester, multiple: true);

    expect(
      tester.getSemantics(find.text('Chip')),
      isSemantics(label: 'Chip', hasToggledState: true, isToggled: true),
    );
    semantics.dispose();
  }, variant: iOS);
}
