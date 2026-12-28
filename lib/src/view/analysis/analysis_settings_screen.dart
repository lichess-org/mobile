import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_controller.dart';
import 'package:lichess_mobile/src/model/analysis/analysis_preferences.dart';
import 'package:lichess_mobile/src/model/settings/general_preferences.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/analysis/engine_settings_widget.dart';
import 'package:lichess_mobile/src/view/explorer/opening_explorer_settings.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:lichess_mobile/src/widgets/feedback.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:lichess_mobile/src/widgets/tactical_overlay_badge.dart';
import 'package:material_ui/material_ui.dart';

class const AnalysisSettingsScreen(final AnalysisOptions options) extends ConsumerWidget {
  static Route<dynamic> buildRoute({required AnalysisOptions options}) {
    return buildScreenRoute(screen: AnalysisSettingsScreen(options));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrlProvider = analysisControllerProvider(options);
    final prefs = ref.watch(analysisPreferencesProvider);
    final asyncState = ref.watch(ctrlProvider);
    final isSoundEnabled = ref.watch(generalPreferencesProvider).isSoundEnabled;

    if (asyncState case AsyncError(:final error)) {
      debugPrint('Error loading analysis: $error');
    }

    // The same tree in every state, so that the scaffold and its app bar are updated, not replaced,
    // once the analysis is loaded.
    return PlatformScaffold(
      appBar: PlatformAppBar(title: Text(context.l10n.settingsSettings)),
      body: switch (asyncState) {
        AsyncData(:final value) => ListView(
          children: [
            ListSection(
              children: [
                SwitchSettingTile(
                  title: Text(context.l10n.sound),
                  value: isSoundEnabled,
                  onChanged: (value) {
                    ref.read(generalPreferencesProvider.notifier).toggleSoundEnabled();
                  },
                ),
                SwitchSettingTile(
                  title: Text(context.l10n.inlineNotation),
                  value: prefs.inlineNotation,
                  onChanged: (value) =>
                      ref.read(analysisPreferencesProvider.notifier).toggleInlineNotation(),
                ),
                SwitchSettingTile(
                  title: Text(context.l10n.mobileShowEngineLines),
                  value: prefs.showEngineLines,
                  onChanged: (value) =>
                      ref.read(analysisPreferencesProvider.notifier).toggleShowEngineLines(),
                ),
                ListTile(
                  title: Text(context.l10n.openingExplorer),
                  onTap: () => showAdaptiveBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    builder: (_) => const OpeningExplorerSettings(),
                  ),
                ),
              ],
            ),
            if (value.isComputerAnalysisAllowed) ...[
              ListSection(
                header: SettingsSectionTitle(context.l10n.computerAnalysis),
                children: [
                  SwitchSettingTile(
                    title: Text(context.l10n.mobileServerAnalysis),
                    value: prefs.enableServerAnalysis,
                    onChanged: (_) {
                      ref.read(analysisPreferencesProvider.notifier).toggleServerAnalysis();
                    },
                  ),
                  SwitchSettingTile(
                    title: Text(context.l10n.mobileShowEvaluationGauge),
                    value: prefs.showEvaluationGauge,
                    onChanged: (value) =>
                        ref.read(analysisPreferencesProvider.notifier).toggleShowEvaluationGauge(),
                  ),
                  SwitchSettingTile(
                    title: Text(context.l10n.toggleGlyphAnnotations),
                    value: prefs.showAnnotations,
                    onChanged: (_) =>
                        ref.read(analysisPreferencesProvider.notifier).toggleAnnotations(),
                  ),
                  SwitchSettingTile(
                    title: Text(context.l10n.mobileShowComments),
                    value: prefs.showPgnComments,
                    onChanged: (_) =>
                        ref.read(analysisPreferencesProvider.notifier).togglePgnComments(),
                  ),
                  SwitchSettingTile(
                    title: Text(context.l10n.bestMoveArrow),
                    value: prefs.showBestMoveArrow,
                    onChanged: (value) =>
                        ref.read(analysisPreferencesProvider.notifier).toggleShowBestMoveArrow(),
                  ),
                ],
              ),
              ListSection(
                header: const SettingsSectionTitle('Tactical overlays'),
                children: [
                  SwitchSettingTile(
                    leading: const TacticalOverlayBadge(kind: .undefended, size: 24),
                    title: const Text('Undefended pieces'),
                    value: prefs.showUndefendedPieces,
                    onChanged: (_) =>
                        ref.read(analysisPreferencesProvider.notifier).toggleShowUndefendedPieces(),
                  ),
                  SwitchSettingTile(
                    leading: const TacticalOverlayBadge(kind: .pinned, size: 24),
                    title: const Text('Pinned pieces'),
                    value: prefs.showPinnedPieces,
                    onChanged: (_) =>
                        ref.read(analysisPreferencesProvider.notifier).toggleShowPinnedPieces(),
                  ),
                  SwitchSettingTile(
                    leading: const TacticalOverlayBadge(kind: .checkableKing, size: 24),
                    title: const Text('Checkable king'),
                    value: prefs.showCheckableKing,
                    onChanged: (_) =>
                        ref.read(analysisPreferencesProvider.notifier).toggleShowCheckableKing(),
                  ),
                  SwitchSettingTile(
                    leading: const TacticalOverlayBadge(kind: .trapped, size: 24),
                    title: const Text('Trapped pieces'),
                    value: prefs.showTrappedPieces,
                    onChanged: (_) =>
                        ref.read(analysisPreferencesProvider.notifier).toggleShowTrappedPieces(),
                  ),
                ],
              ),
              EngineSettingsWidget(
                onEngineChanged: () {
                  ref.read(ctrlProvider.notifier).requestEval();
                },
                onSetEngineSearchTime: (value) {
                  ref.read(ctrlProvider.notifier).setEngineSearchTime(value);
                },
                onSetEngineCores: (value) {
                  ref.read(ctrlProvider.notifier).setEngineCores(value);
                },
                onSetNumEvalLines: (value) {
                  ref.read(ctrlProvider.notifier).setNumEvalLines(value);
                },
              ),
            ],
          ],
        ),
        AsyncError() => const SizedBox.shrink(),
        _ => const CenterLoadingIndicator(),
      },
    );
  }
}
