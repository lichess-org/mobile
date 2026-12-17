import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:lichess_mobile/src/network/socket.dart';
import 'package:lichess_mobile/src/view/message/contacts_screen.dart';
import 'package:lichess_mobile/src/view/message/conversation_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

import '../../network/fake_http_client_factory.dart';
import '../../network/fake_websocket_channel.dart';
import '../../test_helpers.dart';
import '../../test_provider_scope.dart';

const _inboxJson = '''
{
  "me": {"name": "veloce", "id": "veloce"},
  "contacts": [
    {"user": {"name": "chabrot", "id": "chabrot"}, "lastMsg": {"text": "Last message from chabrot", "user": "chabrot", "date": 1621533013388, "read": true}}
  ]
}
''';

const _conversationJson = '''
{
  "me": {"name": "veloce", "id": "veloce"},
  "bot": false,
  "convo": {
    "user": {"name": "chabrot", "id": "chabrot"},
    "msgs": [
      {"text": "Message in the conversation", "user": "chabrot", "date": 1621533013388}
    ],
    "postable": true
  }
}
''';

const _userJson = '{"id":"chabrot","username":"chabrot","blocking":false}';

void main() {
  group('ContactsScreen', () {
    testWidgets(
      'opens a conversation as a page of the navigation sheet it is in',
      variant: kPlatformVariant,
      (WidgetTester tester) async {
        final mockClient = MockClient((request) {
          if (request.url.path == '/inbox') {
            return mockResponse(_inboxJson, 200);
          }
          if (request.url.path == '/inbox/chabrot') {
            return mockResponse(_conversationJson, 200);
          }
          if (request.url.path == '/api/user/chabrot') {
            return mockResponse(_userJson, 200);
          }
          return mockResponse('', 404);
        });

        final app = await makeTestProviderScopeApp(
          tester,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => showAdaptiveNavigationSheet<void>(
                    context: context,
                    builder: (_) => const ContactsScreen(),
                  ),
                  child: const Text('Show'),
                ),
              ),
            ),
          ),
          overrides: {
            httpClientFactoryProvider: httpClientFactoryProvider.overrideWith((ref) {
              return FakeHttpClientFactory(() => mockClient);
            }),
            webSocketChannelFactoryProvider: webSocketChannelFactoryProvider.overrideWith((ref) {
              return FakeWebSocketChannelFactory((uri) => FakeWebSocketChannel(uri));
            }),
          },
        );

        await tester.pumpWidget(app);
        await tester.tap(find.text('Show'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Last message from chabrot'));
        await tester.pumpAndSettle();

        // The conversation is pushed in the sheet, which stays open.
        expect(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.textContaining('Message in the conversation', findRichText: true),
          ),
          findsOneWidget,
        );

        // Going back shows the contacts again, still in the sheet.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(ConversationScreen), findsNothing);
        expect(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.text('Last message from chabrot'),
          ),
          findsOneWidget,
        );
      },
    );
  });
}
