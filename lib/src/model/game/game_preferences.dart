import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

part 'game_preferences.freezed.dart';
part 'game_preferences.g.dart';

/// Provider for [GamePreferences].
final gamePreferencesProvider = NotifierProvider<GamePreferences, GamePrefs>(
  GamePreferences.new,
  name: 'GamePreferencesProvider',
);

/// Local game preferences, defined client-side only.
class GamePreferences() extends Notifier<GamePrefs> with SessionPreferencesStorage<GamePrefs> {
  @override
  @protected
  final prefCategory = PrefCategory.game;

  @override
  @protected
  bool get fallsBackToSharedValue => true;

  @override
  @protected
  GamePrefs defaults({LightUser? user}) => GamePrefs.defaults;

  @override
  GamePrefs fromJson(Map<String, dynamic> json) => GamePrefs.fromJson(json);

  @override
  GamePrefs build() {
    return fetch();
  }

  Future<void> toggleChat() {
    final newState = state.copyWith(enableChat: !(state.enableChat ?? false));
    return save(newState);
  }

  Future<void> toggleBlindfoldMode() {
    return save(state.copyWith(blindfoldMode: !(state.blindfoldMode ?? false)));
  }
}

@Freezed(fromJson: true, toJson: true)
sealed class GamePrefs with _$GamePrefs implements Serializable {
  const factory({bool? enableChat, bool? blindfoldMode}) = _GamePrefs;

  static const defaults = GamePrefs(enableChat: true);

  factory fromJson(Map<String, dynamic> json) => _$GamePrefsFromJson(json);
}
