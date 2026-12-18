import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:material_ui/material_ui.dart';

import '../test_provider_scope.dart';

void main() {
  group('MaterialScreenRoute predictive back', () {
    final firstTabKey = GlobalKey<NavigatorState>();
    final secondTabKey = GlobalKey<NavigatorState>();

    /// Pumps two tab navigators laid out like the tabs of the main tab scaffold: the inactive tab
    /// is offstage, under a disabled [TickerMode]. A screen is pushed in each tab while it is
    /// active, then the first tab is made active.
    Future<void> pumpTabs(WidgetTester tester) async {
      final currentTab = ValueNotifier(1);
      addTearDown(currentTab.dispose);
      final app = await makeTestProviderScopeApp(
        tester,
        home: ValueListenableBuilder(
          valueListenable: currentTab,
          builder: (context, current, _) => Stack(
            fit: StackFit.expand,
            children: [
              for (final (index, key) in [(0, firstTabKey), (1, secondTabKey)])
                Offstage(
                  offstage: index != current,
                  child: TickerMode(
                    enabled: index == current,
                    child: Navigator(
                      key: key,
                      onGenerateRoute: (settings) => buildScreenRoute<void>(
                        screen: Text('tab $index root'),
                        settings: settings,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
      await tester.pumpWidget(app);

      secondTabKey.currentState!.push(buildScreenRoute<void>(screen: const Text('screen 1')));
      await tester.pumpAndSettle();
      currentTab.value = 0;
      await tester.pump();
      firstTabKey.currentState!.push(buildScreenRoute<void>(screen: const Text('screen 0')));
      await tester.pumpAndSettle();
    }

    Future<void> sendBackGestureMessage(
      WidgetTester tester,
      String method, [
      Map<String, Object?>? arguments,
    ]) {
      return tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        SystemChannels.backGesture.name,
        SystemChannels.backGesture.codec.encodeMethodCall(MethodCall(method, arguments)),
        (_) {},
      );
    }

    /// Simulates a complete Android predictive back gesture, from the left edge.
    Future<void> predictiveBack(WidgetTester tester) async {
      await sendBackGestureMessage(tester, 'startBackGesture', {
        'touchOffset': [5.0, 300.0],
        'progress': 0.0,
        'swipeEdge': 0,
      });
      await sendBackGestureMessage(tester, 'updateBackGestureProgress', {
        'touchOffset': [100.0, 300.0],
        'progress': 0.5,
        'swipeEdge': 0,
      });
      await tester.pump();
      await sendBackGestureMessage(tester, 'commitBackGesture');
      await tester.pumpAndSettle();
    }

    testWidgets('pops the screen of the active tab only', (tester) async {
      await pumpTabs(tester);
      expect(find.text('screen 0'), findsOneWidget);
      expect(find.text('screen 1', skipOffstage: false), findsOneWidget);

      await predictiveBack(tester);

      expect(find.text('screen 0'), findsNothing);
      expect(find.text('tab 0 root'), findsOneWidget);
      // The exit animation of a route popped in the inactive tab would not run (its ticker is
      // disabled), leaving its screen in the tree: check the stack of the navigator instead.
      expect(secondTabKey.currentState!.canPop(), isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('pops a dialog on the root navigator, not the screen of the tab under it', (
      tester,
    ) async {
      await pumpTabs(tester);

      showDialog<void>(
        context: tester.element(find.text('screen 0')),
        builder: (_) => const Text('dialog'),
      );
      await tester.pumpAndSettle();
      expect(find.text('dialog'), findsOneWidget);

      await predictiveBack(tester);

      expect(find.text('dialog'), findsNothing);
      expect(find.text('screen 0'), findsOneWidget);
      expect(firstTabKey.currentState!.canPop(), isTrue);
      expect(secondTabKey.currentState!.canPop(), isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });
}
