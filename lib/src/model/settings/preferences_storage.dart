import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/settings/device_preferences.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:logging/logging.dart';

final _logger = Logger('PreferencesStorage');

abstract class Serializable() {
  Map<String, dynamic> toJson();
}

/// A preference category with its storage key
enum PrefCategory(
  final String storageKey, {

  /// Whether all accounts share this [SessionPreferencesStorage] category, as long as the user has
  /// not turned on [DevicePrefs.separateAccountSettings].
  ///
  /// The shared value is stored under the bare [storageKey]. With separate settings, it is the one
  /// of the accounts that have not stored their own yet.
  final bool sharedByDefault = false,
}) {
  device('preferences.device'),
  general('preferences.general', sharedByDefault: true),
  home('preferences.home'),
  board('preferences.board', sharedByDefault: true),
  analysis('preferences.analysis', sharedByDefault: true),
  study('preferences.study', sharedByDefault: true),
  overTheBoard('preferences.overTheBoard', sharedByDefault: true),
  challenge('preferences.challenge'),
  gameSetup('preferences.gameSetup'),
  gameSeeks('preferences.gameSeeks', sharedByDefault: true),
  game('preferences.game', sharedByDefault: true),
  coordinateTraining('preferences.coordinateTraining', sharedByDefault: true),
  openingExplorer('preferences.opening_explorer'),
  gameHistory('preferences.gameHistory', sharedByDefault: true),
  puzzle('preferences.puzzle'),
  broadcast('preferences.broadcast', sharedByDefault: true),
  engineEvaluation('preferences.engineEvaluation', sharedByDefault: true),
  offlineComputerGame('preferences.offlineComputerGame', sharedByDefault: true),
  account('preferences.account'),
  log('preferences.log'),
  clockTool('preferences.clockTool'),
  relation('preferences.relation', sharedByDefault: true),
}

/// A [Notifier] mixin to provide a way to store and retrieve preferences always shared by all
/// accounts.
///
/// Only for what depends on the device or the network rather than on the user: anything else must
/// use [SessionPreferencesStorage].
mixin PreferencesStorage<T extends Serializable> on Notifier<T> {
  T fromJson(Map<String, dynamic> json);
  T get defaults;

  PrefCategory get prefCategory;

  Future<void> save(T value) async {
    await LichessBinding.instance.sharedPreferences.setString(
      prefCategory.storageKey,
      jsonEncode(value.toJson()),
    );

    if (!ref.mounted) return;

    state = value;
  }

  T fetch() {
    final stored = LichessBinding.instance.sharedPreferences.getString(prefCategory.storageKey);
    if (stored == null) {
      return defaults;
    }
    try {
      return fromJson(jsonDecode(stored) as Map<String, dynamic>);
    } catch (e, st) {
      _logger.warning('Failed to decode $prefCategory preferences:', e, st);
      return defaults;
    }
  }
}

/// A [Notifier] mixin to provide a way to store and retrieve preferences per authUser.
///
/// The [PrefCategory.sharedByDefault] categories are only stored per authUser when the user turned
/// on [DevicePrefs.separateAccountSettings].
mixin SessionPreferencesStorage<T extends Serializable> on Notifier<T> {
  T fromJson(Map<String, dynamic> json);
  T defaults({LightUser? user});

  PrefCategory get prefCategory;

  Future<void> save(T value) async {
    final isShared =
        prefCategory.sharedByDefault &&
        !ref.read(devicePreferencesProvider).separateAccountSettings;
    await LichessBinding.instance.sharedPreferences.setString(
      isShared
          ? prefCategory.storageKey
          : key(prefCategory.storageKey, ref.read(authControllerProvider)),
      jsonEncode(value.toJson()),
    );

    if (!ref.mounted) return;

    state = value;
  }

  T fetch() {
    final isShared =
        prefCategory.sharedByDefault &&
        !ref.watch(devicePreferencesProvider.select((prefs) => prefs.separateAccountSettings));
    // Shared preferences do not depend on the account, so they must not be read again with it.
    final authUser = isShared ? null : ref.watch(authControllerProvider);
    final prefs = LichessBinding.instance.sharedPreferences;
    final stored =
        (isShared ? null : prefs.getString(key(prefCategory.storageKey, authUser))) ??
        (prefCategory.sharedByDefault ? prefs.getString(prefCategory.storageKey) : null);
    if (stored == null) {
      return defaults(user: authUser?.user);
    }
    try {
      return fromJson(jsonDecode(stored) as Map<String, dynamic>);
    } catch (e, st) {
      _logger.warning('Failed to decode $prefCategory preferences:', e, st);
      return defaults(user: authUser?.user);
    }
  }

  /// Copies the shared preferences to the ones of [authUser], replacing them.
  static Future<void> copySharedToAccount(AuthUser? authUser) async {
    final prefs = LichessBinding.instance.sharedPreferences;
    for (final PrefCategory(:storageKey) in _sharedByDefault) {
      if (prefs.getString(storageKey) case final shared?) {
        await prefs.setString(key(storageKey, authUser), shared);
      } else {
        await prefs.remove(key(storageKey, authUser));
      }
    }
  }

  /// Copies the preferences that [authUser] has stored to the shared ones, replacing them.
  static Future<void> copyAccountToShared(AuthUser? authUser) async {
    final prefs = LichessBinding.instance.sharedPreferences;
    for (final PrefCategory(:storageKey) in _sharedByDefault) {
      if (prefs.getString(key(storageKey, authUser)) case final stored?) {
        await prefs.setString(storageKey, stored);
      }
    }
  }

  static Iterable<PrefCategory> get _sharedByDefault =>
      PrefCategory.values.where((category) => category.sharedByDefault);

  static String key(String key, AuthUser? authUser) => '$key.${authUser?.user.id ?? '**anon**'}';
}
