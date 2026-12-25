import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/app.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/tab_navigation.dart';
import 'package:lichess_mobile/src/tab_scaffold.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/home/home_tab_screen.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

import 'model/auth/fake_auth_storage.dart';
import 'network/fake_http_client_factory.dart';
import 'test_helpers.dart';
import 'test_provider_scope.dart';

void main() {
  testWidgets('Opening the app refreshes the Android broadcast widget', (tester) async {
    final calls = <MethodCall>[];
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannel('home_widget');
    messenger.setMockMethodCallHandler(channel, (methodCall) async {
      calls.add(methodCall);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final app = await makeTestProviderScope(tester, child: const Application());

    await tester.pumpWidget(app);
    await tester.pump(const Duration(milliseconds: 100));

    // The widget reads the host from the widget storage, so it must be saved before the refresh.
    final saveHost = calls.indexWhere(
      (call) =>
          call.method == 'saveWidgetData' &&
          (call.arguments as Map<Object?, Object?>)['id'] == 'lichessHost',
    );
    final refresh = calls.indexWhere(
      (call) =>
          call.method == 'updateWidget' &&
          (call.arguments as Map<Object?, Object?>)['qualifiedAndroidName'] ==
              'org.lichess.mobileV2.widgets.BroadcastWidgetProvider',
    );

    expect(saveHost, isNot(-1));
    if (defaultTargetPlatform == .android) {
      expect(refresh, greaterThan(saveHost));
    } else {
      expect(refresh, -1);
    }
  }, variant: kPlatformVariant);

  testWidgets('App loads', (tester) async {
    final app = await makeTestProviderScope(tester, child: const Application());

    await tester.pumpWidget(app);

    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(HomeTabScreen), findsOneWidget);
  }, variant: kPlatformVariant);

  testWidgets('App loads with system theme, which defaults to light', (tester) async {
    final app = await makeTestProviderScope(tester, child: const Application());

    await tester.pumpWidget(app);

    expect(Theme.of(tester.element(find.byType(MaterialApp))).brightness, Brightness.light);
  }, variant: kPlatformVariant);

  testWidgets('Screens of a tab are told when a root route covers them', (tester) async {
    final app = await makeTestProviderScope(tester, child: const Application());
    await tester.pumpWidget(app);
    await tester.pump(const Duration(milliseconds: 100));

    final context = tester.element(find.byType(HomeTabScreen));
    expect(NavigatorCoverage.isCoveredOf(context), isFalse);

    final rootNavigator = Navigator.of(context, rootNavigator: true);
    rootNavigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(NavigatorCoverage.isCoveredOf(context), isTrue);

    rootNavigator.pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(NavigatorCoverage.isCoveredOf(context), isFalse);
  });

  testWidgets('App will delete a stored authUser on startup if one request return 401', (
    tester,
  ) async {
    int tokenTestRequests = 0;
    final mockClient = MockClient((request) {
      if (request.url.path == '/api/token/test') {
        tokenTestRequests++;
        return mockResponse('''
{
  "${fakeAuthUser.token}": null
}
        ''', 200);
      } else if (request.url.path == '/api/account') {
        return mockResponse('{"error": "Unauthorized"}', 401);
      }
      return mockResponse('', 404);
    });

    final app = await makeTestProviderScope(
      tester,
      child: const Application(),
      authUser: fakeAuthUser,
      overrides: {
        httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
          (ref) => FakeHttpClientFactory(() => mockClient),
        ),
      },
    );

    await tester.pumpWidget(app);

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(HomeTabScreen), findsOneWidget);

    // wait for the startup requests and animations to complete
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    // should see welcome message
    expect(
      find.text(
        'Lichess is a free (really), libre, no-ads, open source chess server.',
        findRichText: true,
      ),
      findsOneWidget,
    );

    // should have made a request to test the token
    expect(tokenTestRequests, 1);

    // authUser is not active anymore
    expect(find.text('Sign in'), findsOneWidget);
  }, variant: kPlatformVariant);

  testWidgets('Bottom navigation', variant: kPlatformVariant, (tester) async {
    final app = await makeTestProviderScope(tester, child: const Application());

    await tester.pumpWidget(app);

    expect(find.byType(MainTabScaffold), findsOneWidget);

    // The iOS glass tab bar draws the labels a second time, inside its selection indicator.
    final labelMatcher = debugDefaultTargetPlatformOverride == TargetPlatform.iOS
        ? findsWidgets
        : findsOneWidget;
    expect(find.text('Home'), labelMatcher);
    expect(find.text('Puzzles'), labelMatcher);
    expect(find.text('Learn'), labelMatcher);
    expect(find.text('Watch'), labelMatcher);
  });

  testWidgets(
    'the history menu of the back button names the root of a tab after the tab',
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
    (tester) async {
      final app = await makeTestProviderScope(tester, child: const Application());
      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 100));

      Navigator.of(tester.element(find.byType(HomeTabScreen))).push(
        MaterialPageRoute<void>(
          builder: (_) => const PlatformScaffold(
            appBar: PlatformAppBar(title: Text('Pushed')),
            body: SizedBox.shrink(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The tab bar labels.
      final labels = find.text('Home').hitTestable().evaluate().length;

      // The shell opens the menu after a 600 ms press, longer than [WidgetTester.longPress].
      final press = await tester.startGesture(
        tester.getCenter(find.byIcon(CupertinoIcons.back).hitTestable()),
      );
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      expect(find.text('Home').hitTestable(), findsNWidgets(labels + 1));
      await press.up();
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'hiding and showing the tab bar keeps the screens of the tab in place',
    variant: kPlatformVariant,
    (tester) async {
      final app = await makeTestProviderScope(tester, child: const Application());
      await tester.pumpWidget(app);
      await tester.pump(const Duration(milliseconds: 100));

      final tabNavigator = Navigator.of(tester.element(find.byType(HomeTabScreen)));
      var deactivations = 0;
      tabNavigator.push(
        MaterialPageRoute<void>(
          builder: (_) => _DeactivationCounter(onDeactivate: () => deactivations++),
        ),
      );
      await tester.pumpAndSettle();

      tabNavigator.pushHidingTabBar(
        MaterialPageRoute<void>(builder: (_) => const Text('Hiding the tab bar')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hiding the tab bar'), findsOneWidget);

      tabNavigator.pop();
      await tester.pumpAndSettle();

      // The navigator of the tab was not moved in the tree, which would deactivate its screens.
      expect(deactivations, 0);
    },
  );

  testWidgets('language support', (tester) async {
    for (final locale in AppLocalizations.supportedLocales) {
      final app = await makeTestProviderScope(
        tester,
        child: const Application(),
        defaultPreferences: {
          PrefCategory.general.storageKey: jsonEncode(
            GeneralPrefs.defaults.copyWith(locale: locale).toJson(),
          ),
        },
        key: ValueKey('locale_$locale'),
      );

      await tester.pumpWidget(app);

      expect(find.byType(MaterialApp), findsOneWidget, reason: 'app loads with locale: $locale');

      // TODO find the reason why home does not load with eo
      // expect(find.byType(HomeTabScreen), findsOneWidget, reason: 'Home loads with locale: $locale');
    }
  }, variant: kPlatformVariant);
}

class const _DeactivationCounter({required final VoidCallback onDeactivate})
    extends StatefulWidget {
  @override
  State<_DeactivationCounter> createState() => _DeactivationCounterState();
}

class _DeactivationCounterState() extends State<_DeactivationCounter> {
  @override
  void deactivate() {
    widget.onDeactivate();
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
