import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/app.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/init.dart';
import 'package:lichess_mobile/src/intl.dart';
import 'package:lichess_mobile/src/service/app_log_service.dart';
import 'package:lichess_mobile/src/service/notification_service/notification_service.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';
import 'package:lichess_mobile/src/utils/riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' show LiquidGlassWidgets;
import 'package:material_ui/material_ui.dart';

Future<void> bootstrapApp({
  required LichessBindingBase Function() initializeBinding,
  required NotificationService Function(Ref) notificationServiceFactory,
  Widget app = const AppInitializationScreen(),
  List<String> args = const [],
}) async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  final lichessBinding = initializeBinding();

  // Show splash screen until app is ready
  // See src/app.dart for splash screen removal
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await Future.wait([
    lichessBinding.preloadSharedPreferences(),
    if (defaultTargetPlatform != TargetPlatform.linux) lichessBinding.initializeFirebase(),
    // Liquid glass is only used on iOS: pre-warm its shaders there.
    if (defaultTargetPlatform == TargetPlatform.iOS) LiquidGlassWidgets.initialize(),
  ]);

  // Must run before [initializePreferences], which uses the system colors to pick the default board
  // theme on first run.
  //
  // Skip display initialization when the app is started in the background by Unified Push to
  // avoid a crash.
  //
  // Ideally, we should also skip runApp to avoid running the full app when receiving a
  // notification.
  if (defaultTargetPlatform == TargetPlatform.android && !args.contains('--unifiedpush-bg')) {
    await androidDisplayInitialization(widgetsBinding);
  }

  // Must complete before the app reads the preferences.
  final isFirstRun = await initializePreferences();

  final locale = setupIntl(widgetsBinding);

  // Background initialization tasks (non-blocking for first frame)
  unawaited(preloadPieceImages());
  unawaited(initializeApp(isFirstRun: isFirstRun));
  unawaited(SoundService.initialize());
  unawaited(initializeLocalNotifications(locale));

  runApp(
    LiquidGlassWidgets.wrap(
      theme: const .ios27(),
      brightnessResolver: Theme.maybeBrightnessOf,
      child: ProviderScope(
        observers: [ProviderLogger()],
        retry: lichessProviderRetry,
        overrides: [
          notificationServiceFactoryProvider.overrideWithValue(notificationServiceFactory),
        ],
        child: app,
      ),
    ),
  );
}
