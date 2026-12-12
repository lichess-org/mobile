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
    // Debug builds use the lichess-dev Firebase project, release and profile builds use prod.
    final options = kDebugMode
        ? firebase_dev.DefaultFirebaseOptions.currentPlatform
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
