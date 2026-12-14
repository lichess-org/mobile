import 'package:collection/collection.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/external_engine.dart';
import 'package:lichess_mobile/src/model/engine/external_engine_repository.dart';
import 'package:lichess_mobile/src/model/engine/oex_engine.dart';
import 'package:lichess_mobile/src/model/engine/oex_engine_repository.dart';
import 'package:lichess_mobile/src/service/weights_service.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/utils/navigation.dart';
import 'package:lichess_mobile/src/view/analysis/engine_settings_widget.dart';
import 'package:lichess_mobile/src/widgets/adaptive_choice_picker.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/platform.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:lichess_mobile/src/widgets/shimmer.dart';
import 'package:material_ui/material_ui.dart';

class const EngineSettingsScreen({super.key}) extends ConsumerStatefulWidget {
  static Route<dynamic> buildRoute() {
    return buildScreenRoute(screen: const EngineSettingsScreen());
  }

  @override
  ConsumerState<EngineSettingsScreen> createState() => _EngineSettingsScreenState();
}

class _EngineSettingsScreenState() extends ConsumerState<EngineSettingsScreen> {
  /// null = loading, true = has the file with checked integrity, false = doesn't have it
  bool? _hasVerifiedNNUEFile;

  /// Whether there are NNUE files on disk the engine cannot use: the network of a previous
  /// Stockfish version, or one that did not survive its download.
  bool _hasUnusableNNUEFiles = false;

  Future<bool>? _downloadNNUEFileFuture;

  late final ValueListenable<double> _downloadProgress;

  @override
  void initState() {
    _checkFiles();

    _downloadProgress = ref.read(stockfishNnueServiceProvider).nnueDownloadProgress;

    super.initState();
  }

  Future<void> _checkFiles() async {
    final nnueService = ref.read(stockfishNnueServiceProvider);
    // Deletes the file itself if it is corrupted, so whatever is left over afterwards is
    // either usable or from another Stockfish version.
    final good = await nnueService.checkNNUEFile();
    final leftOver = !good && await nnueService.hasNNUEFilesOnDisk();
    if (!mounted) return;
    setState(() {
      _hasVerifiedNNUEFile = good;
      _hasUnusableNNUEFiles = leftOver;
    });
  }

  void _startDownload() {
    final future = ref.read(stockfishNnueServiceProvider).downloadNNUEFile(inBackground: false);
    future.then((downloaded) {
      if (mounted && downloaded) {
        setState(() {
          _hasVerifiedNNUEFile = true;
          _hasUnusableNNUEFiles = false;
        });
      }
    });
    setState(() {
      _downloadNNUEFileFuture = future;
    });
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(engineEvaluationPreferencesProvider);
    final engines =
        ref.watch(externalEnginesProvider).value ?? const IListConst<ExternalEngine>([]);
    final externalEngine = engines.firstWhereOrNull(
      (engine) => engine.id == prefs.externalEngineId,
    );
    final oexEngines = ref.watch(oexEnginesProvider).value ?? const IListConst<OexEngine>([]);
    final oexEngine = oexEngines.firstWhereOrNull((engine) => engine.id == prefs.oexEngineId);
    final hasCustomEngine = externalEngine != null || oexEngine != null;

    return PlatformScaffold(
      appBar: PlatformAppBar(title: Text(context.l10n.mobileChessEngine)),
      body: ListView(
        children: [
          if (_hasVerifiedNNUEFile == null)
            Shimmer(
              child: ShimmerLoading(isLoading: true, child: ListSection.loading(itemsNumber: 2)),
            )
          else
            ListSection(
              children: [
                SettingsListTile(
                  settingsLabel: Text(context.l10n.mobileChessEngine),
                  // The check tells apart the net that is on disk from the one still to download:
                  // it only means something for the latest engine, the light one ships with the app.
                  settingsValue: switch ((externalEngine, oexEngine)) {
                    (final engine?, _) => engine.name,
                    (_, final engine?) => engine.name,
                    (null, null)
                        when prefs.enginePref == .sfLatest && _hasVerifiedNNUEFile == true =>
                      '${prefs.enginePref.label} \u2713',
                    (null, null) => prefs.enginePref.label,
                  },
                  onTap: () {
                    showChoicePicker<
                      ({ChessEnginePref local, ExternalEngine? external, OexEngine? oex})
                    >(
                      context,
                      choices: [
                        for (final local in ChessEnginePref.values)
                          (local: local, external: null, oex: null),
                        for (final engine in oexEngines)
                          (local: prefs.enginePref, external: null, oex: engine),
                        for (final engine in engines)
                          (local: prefs.enginePref, external: engine, oex: null),
                      ],
                      selectedItem: (
                        local: prefs.enginePref,
                        external: externalEngine,
                        oex: oexEngine,
                      ),
                      labelBuilder: (choice) => Text(
                        choice.external?.name ?? choice.oex?.name ?? choice.local.label,
                      ),
                      onSelectedItemChanged: (choice) async {
                        final notifier = ref.read(engineEvaluationPreferencesProvider.notifier);
                        await notifier.setExternalEngine(choice.external?.id);
                        await notifier.setOexEngine(choice.oex?.id);
                        if (choice.external != null || choice.oex != null) return;
                        await notifier.setEvaluationFunction(choice.local);
                        if (choice.local == .sfLatest && _hasVerifiedNNUEFile == false) {
                          _startDownload();
                        }
                      },
                    );
                  },
                ),
                if (!hasCustomEngine &&
                    prefs.enginePref == ChessEnginePref.sfLatest &&
                    _hasVerifiedNNUEFile == false)
                  LoadingButtonBuilder(
                    initialFuture: _downloadNNUEFileFuture,
                    fetchData: () => ref
                        .read(stockfishNnueServiceProvider)
                        .downloadNNUEFile(inBackground: false),
                    builder: (context, isLoading, fetchData) {
                      return ListTile(
                        trailing: isLoading
                            ? AnimatedBuilder(
                                animation: _downloadProgress,
                                builder: (_, _) {
                                  final progress = _downloadProgress.value;
                                  return CircularProgressIndicator(
                                    value: progress > 0.0 ? progress : null,
                                  );
                                },
                              )
                            : const Icon(Icons.download),
                        title: Text(isLoading ? 'Downloading NNUE file' : 'Download NNUE file'),
                        subtitle: const Text(nnueDownloadSizeMB),
                        enabled: !isLoading,
                        onTap: () async {
                          final downloaded = await fetchData();
                          if (context.mounted && downloaded) {
                            setState(() {
                              _hasVerifiedNNUEFile = true;
                              _hasUnusableNNUEFiles = false;
                            });
                          }
                        },
                      );
                    },
                  ),
                if (!hasCustomEngine &&
                    _hasVerifiedNNUEFile == false &&
                    _hasUnusableNNUEFiles)
                  ListTile(
                    trailing: const Icon(Icons.delete),
                    title: const Text('Delete unusable NNUE files'),
                    subtitle: const Text(
                      'Some NNUE files on this device cannot be used by the engine. Deleting them '
                      'frees up space and lets you download them again.',
                    ),
                    onTap: () async {
                      await ref.read(stockfishNnueServiceProvider).deleteNNUEFiles();
                      if (!mounted) return;
                      setState(() {
                        _hasUnusableNNUEFiles = false;
                      });
                    },
                  ),
              ],
            ),
          EngineSettingsWidget(
            onSetEngineSearchTime: (value) {
              ref.read(engineEvaluationPreferencesProvider.notifier).setEngineSearchTime(value);
            },
            onSetEngineCores: (value) {
              ref.read(engineEvaluationPreferencesProvider.notifier).setEngineCores(value);
            },
            onSetNumEvalLines: (value) {
              ref.read(engineEvaluationPreferencesProvider.notifier).setNumEvalLines(value);
            },
          ),
        ],
      ),
    );
  }
}
