import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lichess_mobile/src/model/settings/preferences_storage.dart';
import 'package:lichess_mobile/src/model/user/user.dart';

part 'game_history_preferences.freezed.dart';
part 'game_history_preferences.g.dart';

final gameHistoryPreferencesProvider =
    NotifierProvider<GameHistoryPreferencesNotifier, GameHistoryPrefs>(
      GameHistoryPreferencesNotifier.new,
      name: 'GameHistoryPreferencesProvider',
    );

class GameHistoryPreferencesNotifier()
    extends Notifier<GameHistoryPrefs>
    with SessionPreferencesStorage<GameHistoryPrefs> {
  @override
  @protected
  final prefCategory = PrefCategory.gameHistory;

  @override
  @protected
  bool get fallsBackToSharedValue => true;

  @override
  @protected
  GameHistoryPrefs defaults({LightUser? user}) => GameHistoryPrefs.defaults;

  @override
  GameHistoryPrefs fromJson(Map<String, dynamic> json) {
    return GameHistoryPrefs.fromJson(json);
  }

  @override
  GameHistoryPrefs build() {
    return fetch();
  }

  Future<void> setDisplayMode(GameHistoryDisplayMode displayMode) {
    return save(state.copyWith(displayMode: displayMode));
  }
}

enum GameHistoryDisplayMode() {
  compact,
  detail,
}

@Freezed(fromJson: true, toJson: true)
sealed class const GameHistoryPrefs._() with _$GameHistoryPrefs implements Serializable {
  const factory({
    @JsonKey(defaultValue: GameHistoryDisplayMode.detail)
    required GameHistoryDisplayMode displayMode,
  }) = _GameHistoryPrefs;

  static const defaults = GameHistoryPrefs(displayMode: GameHistoryDisplayMode.detail);

  factory fromJson(Map<String, dynamic> json) {
    return _$GameHistoryPrefsFromJson(json);
  }
}
