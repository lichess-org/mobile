import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/account/account_preferences.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/game/game_controller.dart';
import 'package:lichess_mobile/src/model/game/game_preferences.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/view/settings/board_settings_screen.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

class const GameSettings({required final GameFullId id, super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gamePrefs = ref.watch(gamePreferencesProvider);
    final isSoundEnabled = ref.watch(
      generalPreferencesProvider.select((prefs) => prefs.isSoundEnabled),
    );
    final userPrefs = ref.watch(
      gameControllerProvider(id).select((s) {
        final gameState = s.value;
        if (gameState == null) return null;
        return (
          prefs: gameState.game.prefs,
          shouldConfirmMove: gameState.shouldConfirmMove,
          isZenModeEnabled: gameState.isZenModeEnabled,
          canAutoQueen: gameState.canAutoQueen,
        );
      }),
    );

    return BottomSheetScrollableContainer(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        ListSection(
          header: Text(context.l10n.settingsSettings),
          materialFilledCard: true,
          children: [
            SwitchSettingTile(
              title: Text(context.l10n.sound),
              value: isSoundEnabled,
              onChanged: (value) {
                ref.read(generalPreferencesProvider.notifier).toggleSoundEnabled();
              },
            ),
            if (userPrefs != null) ...[
              if (userPrefs.prefs?.submitMove == true)
                SwitchSettingTile(
                  title: Text(context.l10n.preferencesMoveConfirmation),
                  value: userPrefs.shouldConfirmMove,
                  onChanged: (value) {
                    ref.read(gameControllerProvider(id).notifier).toggleMoveConfirmation();
                  },
                ),
              if (userPrefs.prefs?.autoQueen == AutoQueen.always)
                SwitchSettingTile(
                  title: Text(context.l10n.preferencesPromoteToQueenAutomatically),
                  value: userPrefs.canAutoQueen,
                  onChanged: (value) {
                    ref.read(gameControllerProvider(id).notifier).toggleAutoQueen();
                  },
                ),
              SwitchSettingTile(
                title: Text(context.l10n.preferencesZenMode),
                value: userPrefs.isZenModeEnabled,
                onChanged: (value) {
                  ref.read(gameControllerProvider(id).notifier).toggleZenMode();
                },
              ),
            ],
            SwitchSettingTile(
              title: Text(context.l10n.toggleTheChat),
              value: gamePrefs.enableChat ?? false,
              onChanged: (value) {
                ref.read(gamePreferencesProvider.notifier).toggleChat();
                ref.read(gameControllerProvider(id).notifier).onToggleChat(value);
              },
            ),
            SwitchSettingTile(
              title: Text(context.l10n.preferencesBlindfold),
              value: gamePrefs.blindfoldMode ?? false,
              onChanged: (value) {
                ref.read(gamePreferencesProvider.notifier).toggleBlindfoldMode();
              },
            ),
            ListTile(
              title: Text(context.l10n.mobileBoardSettings),
              trailing: const CupertinoListTileChevron(),
              onTap: () {
                Navigator.of(context).push(BoardSettingsScreen.buildRoute());
              },
            ),
          ],
        ),
      ],
    );
  }
}
