import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/user/report_reason.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/view/user/report_user_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../model/auth/fake_auth_storage.dart';
import '../../network/fake_http_client_factory.dart';
import '../../test_provider_scope.dart';

void main() {
  const user = LightUser(id: UserId('reported-player'), name: 'ReportedPlayer');
  final description = find.byType(TextFormField);
  final submit = find.byType(FilledButton);

  Future<void> openReport(
    WidgetTester tester, {
    GameId? gameId,
    FutureOr<http.Response> Function(http.Request)? onReport,
  }) async {
    await tester.pumpWidget(
      await makeTestProviderScopeApp(
        tester,
        authUser: fakeAuthUser,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  Navigator.of(context).push(ReportUserScreen.buildRoute(user, gameId: gameId)),
              child: const Text('Open report'),
            ),
          ),
        ),
        overrides: {
          httpClientFactoryProvider: httpClientFactoryProvider.overrideWith(
            (ref) => FakeHttpClientFactory(
              () => MockClient((request) async {
                if (request.url.path == '/report' && onReport != null) {
                  return await onReport(request);
                }
                if (request.url.path == '/api/token/test') {
                  return http.Response('{"second-token":{}}', 200);
                }
                return http.Response('{}', 404);
              }),
            ),
          ),
        },
      ),
    );
    await tester.tap(find.text('Open report'));
    await tester.pumpAndSettle();
  }

  Future<void> chooseReason(WidgetTester tester, String reason) async {
    final dropdown = find.byType(DropdownButtonFormField<ReportReason>);
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text(reason).last);
    await tester.pumpAndSettle();
  }

  testWidgets('updates submission eligibility for reason, length and game link edits', (
    tester,
  ) async {
    await openReport(tester);
    bool enabled() => tester.widget<FilledButton>(submit).onPressed != null;

    expect(enabled(), isFalse);
    await tester.enterText(description, '12345');
    await tester.pump();
    expect(enabled(), isFalse);
    await chooseReason(tester, 'Other');
    expect(enabled(), isTrue);
    for (final invalid in ['     ', ' 1234 ', 'x' * 3001]) {
      await tester.enterText(description, invalid);
      await tester.pump();
      expect(enabled(), isFalse);
    }
    await tester.enterText(description, 'x' * 3000);
    await tester.pump();
    expect(enabled(), isTrue);

    await tester.enterText(description, 'Please review this game.');
    await chooseReason(tester, 'Stalling / Leaving Games');
    expect(enabled(), isFalse);
    await chooseReason(tester, 'Sandbagging / Boosting / Match fixing');
    expect(enabled(), isTrue);
    await chooseReason(tester, 'Cheat');
    expect(enabled(), isFalse);
    final url = lichessGameUri(const GameId('qVChCOTc'));
    await tester.enterText(description, 'Please review $url.');
    await tester.pump();
    expect(enabled(), isTrue);
  });

  testWidgets('Back discards an untouched prefill and confirms before losing edits', (
    tester,
  ) async {
    await openReport(tester, gameId: const GameId('qVChCOTc'));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
    await navigator.maybePop();
    await tester.pumpAndSettle();
    expect(find.byType(ReportUserScreen), findsNothing);

    await tester.tap(find.text('Open report'));
    await tester.pumpAndSettle();
    await chooseReason(tester, 'Other');
    const draft = 'Here is what happened.';
    await tester.enterText(description, draft);
    await tester.pump();
    await navigator.maybePop();
    await tester.pumpAndSettle();
    expect(find.text('Discard report?'), findsOneWidget);
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextFormField>(description).controller!.text, draft);
    expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
    final cancel = find.widgetWithText(TextButton, 'Cancel');
    await tester.ensureVisible(cancel);
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(find.byType(ReportUserScreen), findsNothing);
  });

  testWidgets('keeps the draft disabled when a different account becomes active', (tester) async {
    await openReport(
      tester,
      onReport: (_) => throw StateError('The new account must not submit the draft'),
    );
    await chooseReason(tester, 'Other');
    const draft = 'Report written by the original account.';
    await tester.enterText(description, draft);
    await tester.pump();
    expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
    final container = ProviderScope.containerOf(tester.element(find.byType(ReportUserScreen)));
    await container
        .read(authControllerProvider.notifier)
        .switchAccount(
          fakeAuthUser.copyWith(
            token: 'second-token',
            user: const LightUser(id: UserId('second'), name: 'Second'),
          ),
        );
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    expect(tester.widget<TextFormField>(description).controller!.text, draft);
    expect(find.text('Reopen the report to submit it from your account.'), findsOneWidget);
  });

  testWidgets('preserves the draft on failure and submits again only on user request', (
    tester,
  ) async {
    var requests = 0;
    final delayedReport = Completer<http.Response>();
    await openReport(
      tester,
      onReport: (request) => switch (++requests) {
        1 => http.Response('{"error":"invalid details"}', 400, request: request),
        2 => http.Response('{"error":"forbidden"}', 403, request: request),
        3 => throw http.ClientException('Network disconnected'),
        4 => http.Response('{"ok":false}', 200, request: request),
        5 => delayedReport.future,
        _ => http.Response('{"ok":true}', 200, request: request),
      },
    );
    const draft = 'Please review this report.';
    await chooseReason(tester, 'Other');
    await tester.enterText(description, draft);
    await tester.pump();

    const unconfirmed =
        'Couldn’t confirm whether your report was sent. Sending again may submit a duplicate.';
    const errors = [
      'Lichess rejected this report. Check the details.',
      'Sign in again to submit a report.',
      unconfirmed,
      unconfirmed,
      unconfirmed,
    ];
    for (final (index, error) in errors.indexed) {
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      if (index == 4) {
        await tester.pump();
        expect(tester.widget<FilledButton>(submit).onPressed, isNull);
        await tester.pump(LichessClient.defaultRequestTimeout);
        delayedReport.complete(http.Response('{"ok":true}', 200));
      }
      await tester.pumpAndSettle();
      expect(find.text(error), findsOneWidget);
      expect(tester.widget<TextFormField>(description).controller!.text, draft);
      expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
      expect(requests, index + 1);
    }
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(requests, errors.length + 1);
    expect(find.byType(ReportUserScreen), findsNothing);
    expect(find.text('Thanks for the report'), findsOneWidget);
  });
}
