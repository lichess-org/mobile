import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/model/auth/auth_controller.dart';
import 'package:lichess_mobile/src/model/user/user.dart';
import 'package:logging/logging.dart';

final _logger = Logger('PreferencesStorage');

abstract class Serializable() {
  Map<String, dynamic> toJson();
}

/// A preference category with its storage key
enum PrefCategory(
  final String storageKey, {

  /// Whether an account that has not stored this category yet starts from settings that are not its
  /// own, rather than from the defaults. In order:
  ///
  /// 1. the ones set while signed out, which are copied to the account when the user signs in from
  ///    there (see [SessionPreferencesStorage.adoptAnonymousPreferences]);
  /// 2. the ones stored under the bare [storageKey], which app versions before the per account
  ///    storage shared between all accounts. They are only read, never written anymore.
  ///
  /// Only for the [SessionPreferencesStorage] categories. [gameSeeks] does not inherit, so that an
  /// account never gets the recent seeks of another one.
  final bool inheritsWhenUnset = false,
}) {
  device('preferences.device'),
  general('preferences.general', inheritsWhenUnset: true),
  home('preferences.home'),
  board('preferences.board', inheritsWhenUnset: true),
  analysis('preferences.analysis', inheritsWhenUnset: true),
  study('preferences.study', inheritsWhenUnset: true),
  overTheBoard('preferences.overTheBoard', inheritsWhenUnset: true),
  challenge('preferences.challenge'),
  gameSetup('preferences.gameSetup'),
  gameSeeks('preferences.gameSeeks'),
  game('preferences.game', inheritsWhenUnset: true),
  coordinateTraining('preferences.coordinateTraining', inheritsWhenUnset: true),
  openingExplorer('preferences.opening_explorer'),
  gameHistory('preferences.gameHistory', inheritsWhenUnset: true),
  puzzle('preferences.puzzle'),
  broadcast('preferences.broadcast', inheritsWhenUnset: true),
  engineEvaluation('preferences.engineEvaluation', inheritsWhenUnset: true),
  offlineComputerGame('preferences.offlineComputerGame', inheritsWhenUnset: true),
  account('preferences.account'),
  log('preferences.log'),
  clockTool('preferences.clockTool'),
  relation('preferences.relation', inheritsWhenUnset: true),
}

/// A [Notifier] mixin to provide a way to store and retrieve preferences shared by all accounts.
///
/// Only for what depends on the device or the network rather than on the user: anything else
/// belongs to an account, and must use [SessionPreferencesStorage].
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
mixin SessionPreferencesStorage<T extends Serializable> on Notifier<T> {
  T fromJson(Map<String, dynamic> json);
  T defaults({LightUser? user});

  PrefCategory get prefCategory;

  Future<void> save(T value) async {
    final authUser = ref.read(authControllerProvider);
    await LichessBinding.instance.sharedPreferences.setString(
      key(prefCategory.storageKey, authUser),
      jsonEncode(value.toJson()),
    );

    if (!ref.mounted) return;

    state = value;
  }

  T fetch() {
    final authUser = ref.watch(authControllerProvider);
    final prefs = LichessBinding.instance.sharedPreferences;
    final stored =
        prefs.getString(key(prefCategory.storageKey, authUser)) ??
        (prefCategory.inheritsWhenUnset ? prefs.getString(prefCategory.storageKey) : null);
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

  /// Copies the preferences set while signed out to [authUser], who signs in from there, so that
  /// the app does not go back to the defaults.
  ///
  /// Only the [PrefCategory.inheritsWhenUnset] categories that [authUser] has not stored yet are
  /// copied.
  static Future<void> adoptAnonymousPreferences(AuthUser authUser) async {
    final prefs = LichessBinding.instance.sharedPreferences;
    for (final category in PrefCategory.values.where((category) => category.inheritsWhenUnset)) {
      final accountKey = key(category.storageKey, authUser);
      final anonymous = prefs.getString(key(category.storageKey, null));
      if (anonymous != null && prefs.getString(accountKey) == null) {
        await prefs.setString(accountKey, anonymous);
      }
    }
  }

  static String key(String key, AuthUser? authUser) => '$key.${authUser?.user.id ?? '**anon**'}';
}
