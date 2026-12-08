import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/service/shared_pgn_service.dart';
import 'package:logging/logging.dart';

void main() {
  testWidgets('does not use the share channels on an unsupported platform', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    const shareChannel = MethodChannel('mobile.lichess.org/share');
    final methodCalls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(shareChannel, (call) async {
      methodCalls.add(call);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(shareChannel, null),
    );

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(sharedPgnServiceProvider).start();
    // addPostFrameCallback does not schedule a frame: the app has one at startup, the test does not.
    WidgetsBinding.instance.scheduleFrame();
    await tester.pump();

    expect(methodCalls, isEmpty);
  });

  testWidgets('ignores a missing share implementation on a supported platform', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    // Answer the event channel so that only the method channel is unimplemented.
    const eventsChannel = MethodChannel('mobile.lichess.org/share/events');
    final eventCalls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(eventsChannel, (call) async {
      eventCalls.add(call);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(eventsChannel, null),
    );

    final severeLogs = <LogRecord>[];
    final logSubscription = Logger.root.onRecord
        .where((record) => record.level >= Level.SEVERE)
        .listen(severeLogs.add);
    addTearDown(logSubscription.cancel);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(sharedPgnServiceProvider).start();
    WidgetsBinding.instance.scheduleFrame();
    await tester.pump();

    expect(eventCalls.map((call) => call.method), ['listen']);
    expect(severeLogs, isEmpty);
  });
}
