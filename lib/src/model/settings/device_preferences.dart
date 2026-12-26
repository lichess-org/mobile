import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/utils/json.dart';
import 'package:logging/logging.dart';

part 'device_preferences.freezed.dart';
part 'device_preferences.g.dart';

final _logger = Logger('DevicePreferences');

final devicePreferencesProvider = NotifierProvider<DevicePreferencesNotifier, DevicePrefs>(
  DevicePreferencesNotifier.new,
  name: 'DevicePreferencesProvider',
);

/// Preferences that depend on the device or its network, so they are the same for all accounts.
class DevicePreferencesNotifier()
    extends Notifier<DevicePrefs>
    with PreferencesStorage<DevicePrefs> {
  @override
  @protected
  PrefCategory get prefCategory => PrefCategory.device;

  @override
  @protected
  DevicePrefs get defaults => DevicePrefs.defaults;

  @override
  DevicePrefs fromJson(Map<String, dynamic> json) => DevicePrefs.fromJson(json);

  @override
  DevicePrefs build() {
    return DevicePrefs.readStored();
  }

  Future<void> setLocale(Locale? locale) {
    return save(state.copyWith(locale: locale));
  }

  Future<void> setSocketRouting(SocketRouting socketRouting) {
    return save(state.copyWith(socketRouting: socketRouting));
  }

  /// Gives each account its own settings, or makes them all share the ones of the active account.
  ///
  /// The settings of the active account stay the same either way. The other accounts get back the
  /// ones they had if they were separate before.
  Future<void> setSeparateAccountSettings(bool separate) async {
    final authUser = ref.read(authControllerProvider);
    if (separate) {
      await SessionPreferencesStorage.copySharedToAccount(authUser);
    } else {
      await SessionPreferencesStorage.copyAccountToShared(authUser);
    }
    if (!ref.mounted) return;
    await save(state.copyWith(separateAccountSettings: separate));
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class const DevicePrefs._() with _$DevicePrefs implements Serializable {
  const factory({
    /// Locale to use in the app, use system locale if null
    @LocaleConverter() Locale? locale,

    /// How the app reaches the lichess websocket servers.
    @JsonKey(unknownEnumValue: SocketRouting.direct, defaultValue: SocketRouting.direct)
    required SocketRouting socketRouting,

    /// Whether each account has its own settings, for the people who share a device.
    ///
    /// See [PrefCategory.sharedByDefault] for the ones it applies to.
    @JsonKey(defaultValue: false) required bool separateAccountSettings,
  }) = _DevicePrefs;

  static const defaults = DevicePrefs(socketRouting: .direct, separateAccountSettings: false);

  factory fromJson(Map<String, dynamic> json) {
    return _$DevicePrefsFromJson(json);
  }

  /// Reads the stored preferences, which needs neither a provider nor the session, so it can be
  /// used before the app runs.
  ///
  /// Falls back to the general preferences, which older app versions stored these ones with: after
  /// an update, a push notification can be handled in the background before the first launch, which
  /// copies them.
  factory readStored() {
    final prefs = LichessBinding.instance.sharedPreferences;
    final stored =
        prefs.getString(PrefCategory.device.storageKey) ??
        prefs.getString(PrefCategory.general.storageKey);
    if (stored == null) return defaults;
    try {
      return DevicePrefs.fromJson(jsonDecode(stored) as Map<String, dynamic>);
    } catch (e, st) {
      _logger.warning('Failed to decode device preferences:', e, st);
      return defaults;
    }
  }
}

/// How the app reaches the lichess websocket servers: the website's "Network" preference.
enum SocketRouting() {
  /// Straight to the lichess servers.
  direct,

  /// Through the Content Delivery Network, for networks where the direct route is blocked or
  /// unreliable.
  cdn,
}
