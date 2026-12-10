import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:lichess_mobile/firebase_options.dart';
import 'package:lichess_mobile/firebase_options_dev.dart' as firebase_dev;
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/binding/crashlytics.dart';

/// Concrete implementation of [LichessBinding] for the Play Store.
class PlayLichessBinding() extends LichessBindingBase {
  factory ensureInitialized() {
    return LichessBinding.ensureInitialized(() => PlayLichessBinding());
  }

  @override
  Future<void> initializeFirebase() async {
    // Debug builds use the lichess-dev Firebase project, release and profile builds use prod. The
    // options must match the native config bundled for the build mode (GoogleService-Info.plist on
    // iOS, google-services.json on Android). Android debug builds stay on prod: lichess-dev has no
    // app for their package name (org.lichess.mobileV2.debug).
    final options = kDebugMode && defaultTargetPlatform == .iOS
        ? firebase_dev.DefaultFirebaseOptions.ios
        : DefaultFirebaseOptions.currentPlatform;
    await Firebase.initializeApp(options: options);

    if (kReleaseMode) {
      FlutterError.onError = firebaseCrashlytics.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        if (kDebugMode) {
          return false;
        } else {
          firebaseCrashlytics.recordError(error, stack);
          return true;
        }
      };
    }
  }

  @override
  Crashlytics get firebaseCrashlytics => PlayCrashlytics(FirebaseCrashlytics.instance);
}
