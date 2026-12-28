import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/auth/auth_storage.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:logging/logging.dart';

final _logger = Logger('PreferencesStorage');

abstract class Serializable() {
  Map<String, dynamic> toJson();
}

/// A preference category with its storage key
enum PrefCategory(
  final String storageKey, {

  /// Whether the accounts share this [SessionPreferencesStorage] category until one of them changes
  /// it while the user is signed in to several accounts.
  ///
  /// The shared value is stored under the bare [storageKey]. It is the one of the signed out user,
  /// and of the accounts that have not stored their own.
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
/// The [PrefCategory.sharedByDefault] categories are only stored per authUser once they are changed
/// while the user is signed in to several accounts. An account then keeps its own preferences, even
/// if it becomes the only one.
mixin SessionPreferencesStorage<T extends Serializable> on Notifier<T> {
  T fromJson(Map<String, dynamic> json);
  T defaults({LightUser? user});

  PrefCategory get prefCategory;

  Future<void> save(T value) async {
    final authUser = ref.read(authControllerProvider);
    final storageKey = await _isSharedFor(authUser)
        ? prefCategory.storageKey
        : key(prefCategory.storageKey, authUser);
    await LichessBinding.instance.sharedPreferences.setString(
      storageKey,
      jsonEncode(value.toJson()),
    );

    if (!ref.mounted) return;

    state = value;
  }

  T fetch() {
    final authUser = ref.watch(authControllerProvider);
    final prefs = LichessBinding.instance.sharedPreferences;
    final PrefCategory(:storageKey, :sharedByDefault) = prefCategory;
    final stored = sharedByDefault
        ? (authUser != null ? prefs.getString(key(storageKey, authUser)) : null) ??
              prefs.getString(storageKey)
        : prefs.getString(key(storageKey, authUser));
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

  /// Whether the preferences changed by [authUser] must be stored as the shared ones.
  Future<bool> _isSharedFor(AuthUser? authUser) async {
    if (!prefCategory.sharedByDefault) return false;
    if (authUser == null) return true;
    final prefs = LichessBinding.instance.sharedPreferences;
    if (prefs.getString(key(prefCategory.storageKey, authUser)) != null) return false;
    try {
      return (await ref.read(authStorageProvider).readOthers()).isEmpty;
    } catch (e, st) {
      // The preferences must still be saved when the secure storage fails.
      _logger.warning('Could not read the other accounts, sharing $prefCategory:', e, st);
      return true;
    }
  }

  static String key(String key, AuthUser? authUser) => '$key.${authUser?.user.id ?? '**anon**'}';
}
