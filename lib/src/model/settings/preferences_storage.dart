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

  /// Whether app versions before the per account storage saved this category under the bare
  /// [storageKey], shared by all accounts.
  ///
  /// An account without a stored value gets that shared one, which is not written anymore.
  final bool wasShared = false,
}) {
  device('preferences.device'),
  general('preferences.general', wasShared: true),
  home('preferences.home'),
  board('preferences.board', wasShared: true),
  analysis('preferences.analysis', wasShared: true),
  study('preferences.study', wasShared: true),
  overTheBoard('preferences.overTheBoard', wasShared: true),
  challenge('preferences.challenge'),
  gameSetup('preferences.gameSetup'),
  gameSeeks('preferences.gameSeeks'),
  game('preferences.game', wasShared: true),
  coordinateTraining('preferences.coordinateTraining', wasShared: true),
  openingExplorer('preferences.opening_explorer'),
  gameHistory('preferences.gameHistory', wasShared: true),
  puzzle('preferences.puzzle'),
  broadcast('preferences.broadcast', wasShared: true),
  engineEvaluation('preferences.engineEvaluation', wasShared: true),
  offlineComputerGame('preferences.offlineComputerGame', wasShared: true),
  account('preferences.account'),
  log('preferences.log'),
  clockTool('preferences.clockTool'),
  relation('preferences.relation', wasShared: true),
}

/// A [Notifier] mixin to provide a way to store and retrieve preferences shared by all accounts.
///
/// Only for what depends on the device or the network rather than on the user: anything else belongs
/// to an account, and must use [SessionPreferencesStorage].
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
        (prefCategory.wasShared ? prefs.getString(prefCategory.storageKey) : null);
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

  /// Copies the preferences set while signed out to [authUser], who signs in from there, so that the
  /// app does not go back to the defaults.
  ///
  /// Only the categories that [authUser] has not stored yet are copied, among the ones that were
  /// shared by all accounts: the others were never kept when signing in.
  static Future<void> adoptAnonymousPreferences(AuthUser authUser) async {
    final prefs = LichessBinding.instance.sharedPreferences;
    for (final category in PrefCategory.values.where((category) => category.wasShared)) {
      final accountKey = key(category.storageKey, authUser);
      final anonymous = prefs.getString(key(category.storageKey, null));
      if (anonymous != null && prefs.getString(accountKey) == null) {
        await prefs.setString(accountKey, anonymous);
      }
    }
  }

  static String key(String key, AuthUser? authUser) => '$key.${authUser?.user.id ?? '**anon**'}';
}
