import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/constants.dart';
import 'package:lichess_mobile/src/db/secure_storage.dart';
import 'package:lichess_mobile/src/model/notifications/notifications.dart';
import 'package:lichess_mobile/src/model/settings/board_preferences.dart';
import 'package:lichess_mobile/src/model/settings/device_preferences.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/service/notification_service.dart';
import 'package:lichess_mobile/src/utils/color_palette.dart';
import 'package:lichess_mobile/src/utils/screen.dart';
import 'package:lichess_mobile/src/utils/string.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pub_semver/pub_semver.dart';

final _logger = Logger('Init');

/// The first released version that dims the boards in dark mode.
final _kBoardDimmingVersion = Version(0, 31, 2);

/// Write the preferences that depend on the first app launch, and return whether this is the first
/// launch.
///
/// This must complete before the app reads any preferences: the preference providers read the
/// stored values once when they are built, so a later write would not be picked up.
///
/// On android, this must run after [loadSystemColors], which it uses to pick the default board
/// theme.
Future<bool> initializePreferences() async {
  final prefs = LichessBinding.instance.sharedPreferences;
  final isFirstRun = prefs.getBool('first_run') ?? true;

  await _migrateDevicePreferences();

  try {
    if (isFirstRun) {
      // on android 12+ set board theme to system colors
      if (getSystemCorePalettes() != null) {
        final boardPrefs = BoardPrefs.defaults.copyWith(boardTheme: BoardTheme.system);
        await prefs.setString(PrefCategory.board.storageKey, jsonEncode(boardPrefs.toJson()));
      }
    } else if (prefs.getString(PrefCategory.board.storageKey) == null &&
        _predatesBoardDimming(prefs.getString('installed_version'))) {
      // Dimming is on by default for new installs only: keep the boards of the older ones as they
      // were.
      final boardPrefs = BoardPrefs.defaults.copyWith(dimInDarkMode: false);
      await prefs.setString(PrefCategory.board.storageKey, jsonEncode(boardPrefs.toJson()));
    }
  } catch (e, st) {
    _logger.severe('Error during preferences initialization:', e, st);
    LichessBinding.instance.firebaseCrashlytics.recordError(
      e,
      st,
      reason: 'Error during preferences initialization',
    );
  }

  return isFirstRun;
}

/// Copies the device preferences from the general ones, which older app versions stored them with.
///
/// This must complete before the general preferences are saved again, since they are then stored
/// without them.
Future<void> _migrateDevicePreferences() async {
  final prefs = LichessBinding.instance.sharedPreferences;
  if (prefs.getString(PrefCategory.device.storageKey) != null) return;
  final general = prefs.getString(PrefCategory.general.storageKey);
  if (general == null) return;
  try {
    final devicePrefs = DevicePrefs.fromJson(jsonDecode(general) as Map<String, dynamic>);
    await prefs.setString(PrefCategory.device.storageKey, jsonEncode(devicePrefs.toJson()));
  } catch (e, st) {
    _logger.warning('Could not migrate the device preferences:', e, st);
  }
}

/// Whether [installedVersion], the version that ran last, is older than the board dimming.
bool _predatesBoardDimming(String? installedVersion) =>
    installedVersion == null || Version.parse(installedVersion) < _kBoardDimmingVersion;

/// Run initialization tasks only once on first app launch or after an update.
///
/// [isFirstRun] is the value returned by [initializePreferences].
Future<void> initializeApp({required bool isFirstRun}) async {
  final prefs = LichessBinding.instance.sharedPreferences;

  try {
    final pInfo = await PackageInfo.fromPlatform();
    final appVersion = Version.parse(pInfo.version);
    final installedVersion = prefs.getString('installed_version');

    if (isFirstRun) {
      // Clear secure storage on first run because it is not deleted on app uninstall
      _logger.info('First run, clearing secure storage.');
      await SecureStorage.instance.deleteAll();

      // Generate a socket random identifier and store it for the app lifetime
      final sri = genRandomString(12);
      _logger.info('Generated new SRI: $sri');
      await SecureStorage.instance.write(key: kSRIStorageKey, value: sri);

      _logger.info('First run initialization completed.');
    }

    if (installedVersion == null || Version.parse(installedVersion) != appVersion) {
      prefs.setString('installed_version', appVersion.canonicalizedVersion);
    }
  } catch (e, st) {
    _logger.severe('Error during app initialization:', e, st);
    LichessBinding.instance.firebaseCrashlytics.recordError(
      e,
      st,
      reason: 'Error during app initialization',
    );
  } finally {
    await prefs.setBool('first_run', false);
  }
}

Future<void> initializeLocalNotifications(Locale locale) async {
  final l10n = await AppLocalizations.delegate.load(locale);
  final plugin = FlutterLocalNotificationsPlugin();
  await plugin.initialize(
    settings: InitializationSettings(
      android: const AndroidInitializationSettings('logo_black'),
      iOS: DarwinInitializationSettings(
        requestBadgePermission: false,
        notificationCategories: <DarwinNotificationCategory>[
          ChallengeNotification.darwinPlayableVariantCategory(l10n),
          ChallengeNotification.darwinUnplayableVariantCategory(l10n),
          AnnounceNotification.darwinCategory(l10n),
        ],
      ),
      linux: const LinuxInitializationSettings(defaultActionName: 'Action'),
    ),
    onDidReceiveNotificationResponse: NotificationService.onDidReceiveNotificationResponse,
    // onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
  );

  // Creating a channel that already exists only updates its name, so it is localized again if the
  // locale has changed.
  final android = plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  if (android != null) {
    for (final channel in NotificationChannel.values) {
      await android.createNotificationChannel(channel.androidChannel(l10n));
    }
  }
}

/// Display setup on Android.
///
/// This is meant to be called once during app initialization.
Future<void> androidDisplayInitialization(WidgetsBinding widgetsBinding) async {
  // On android 12+ set dynamic color schemes
  try {
    await loadSystemColors();
  } catch (e, st) {
    _logger.fine('Device does not support dynamic colors:', e, st);
  }

  // lock orientation to portrait on android phones
  final view = widgetsBinding.platformDispatcher.views.first;
  final data = MediaQueryData.fromView(view);
  if (data.size.shortestSide < FormFactor.tablet) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  // Sets edge-to-edge system UI mode on Android 12+
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarContrastEnforced: true,
    ),
  );
}
