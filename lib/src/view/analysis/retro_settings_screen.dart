import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/analysis/retro_controller.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/analysis/engine_settings_widget.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:material_ui/material_ui.dart';

class const RetroSettingsScreen(final RetroOptions options) extends ConsumerWidget {
  static Route<dynamic> buildRoute({required RetroOptions options}) {
    return buildScreenRoute(screen: RetroSettingsScreen(options));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrlProvider = retroControllerProvider(options);

    return PlatformScaffold(
      appBar: PlatformAppBar(title: Text(context.l10n.settingsSettings)),
      body: ListView(
        children: [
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
          ),
        ],
      ),
    );
  }
}
