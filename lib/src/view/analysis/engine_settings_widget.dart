import 'package:collection/collection.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/engine/external_engine.dart';
import 'package:lichess_mobile/src/model/engine/external_engine_repository.dart';
import 'package:lichess_mobile/src/service/weights_service.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:lichess_mobile/src/widgets/adaptive_choice_picker.dart';
import 'package:lichess_mobile/src/widgets/buttons.dart';
import 'package:lichess_mobile/src/widgets/list.dart';
import 'package:lichess_mobile/src/widgets/settings.dart';
import 'package:material_ui/material_ui.dart';

class const EngineSettingsWidget({
  final VoidCallback? onToggleLocalEvaluation,
  final VoidCallback? onEngineChanged,
  required final void Function(Duration) onSetEngineSearchTime,
  final void Function(int)? onSetNumEvalLines,
  required final void Function(int) onSetEngineCores,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<EngineSettingsWidget> createState() => _EngineSettingsWidgetState();
}

class _EngineSettingsWidgetState() extends ConsumerState<EngineSettingsWidget> {
  /// null = loading, true = has the file with checked integrity, false = doesn't have it.
  bool? _hasVerifiedNNUEFile;

  /// Whether there are NNUE files on disk the engine cannot use: the network of a previous
  /// Stockfish version, or one that did not survive its download.
  bool _hasUnusableNNUEFiles = false;

  Future<bool>? _downloadNNUEFileFuture;

  late final ValueListenable<double> _downloadProgress;

  @override
  void initState() {
    super.initState();
    _downloadProgress = ref.read(stockfishNnueServiceProvider).nnueDownloadProgress;
    _checkFiles();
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
        widget.onEngineChanged?.call();
      }
    });
    setState(() {
      _downloadNNUEFileFuture = future;
    });
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(engineEvaluationPreferencesProvider);
    final budget = ref.watch(engineBudgetProvider);

    final engines =
        ref.watch(externalEnginesProvider).value ?? const IListConst<ExternalEngine>([]);
    final chosen = engines.firstWhereOrNull((engine) => engine.id == prefs.externalEngineId);

    final availableHashSizes = budget.availableHashSizes;
    final effectiveHash = budget.hashSizeFor(prefs.hashSizeInMb);
    final selectedHash = availableHashSizes.lastWhere(
      (size) => size <= effectiveHash,
      orElse: () => availableHashSizes.first,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.onToggleLocalEvaluation != null)
          ListSection(
            children: [
              SwitchSettingTile(
                title: Text(context.l10n.toggleLocalEvaluation),
                value: prefs.isEnabled,
                onChanged: (_) {
                  widget.onToggleLocalEvaluation!.call();
                },
              ),
            ],
          ),
        ListSection(
          children: [
            SettingsListTile(
              settingsLabel: Text(context.l10n.mobileChessEngine),
              // The check tells apart the net that is on disk from the one still to download:
              // it only means something for the latest engine, the light one ships with the app.
              settingsValue: switch (chosen) {
                final engine? => engine.name,
                null when prefs.enginePref == .sfLatest && _hasVerifiedNNUEFile == true =>
                  '${prefs.enginePref.label} \u2713',
                null => prefs.enginePref.label,
              },
              onTap: () {
                showChoicePicker<({ChessEnginePref local, ExternalEngine? external})>(
                  context,
                  choices: [
                    for (final local in ChessEnginePref.values) (local: local, external: null),
                    for (final engine in engines) (local: prefs.enginePref, external: engine),
                  ],
                  selectedItem: (local: prefs.enginePref, external: chosen),
                  labelBuilder: (choice) => Text(choice.external?.name ?? choice.local.label),
                  onSelectedItemChanged: (choice) async {
                    final notifier = ref.read(engineEvaluationPreferencesProvider.notifier);
                    await notifier.setExternalEngine(choice.external?.id);
                    if (choice.external != null) {
                      widget.onEngineChanged?.call();
                      return;
                    }
                    await notifier.setEvaluationFunction(choice.local);
                    if (choice.local == .sfLatest && _hasVerifiedNNUEFile == false) {
                      _startDownload();
                    }
                    widget.onEngineChanged?.call();
                  },
                );
              },
            ),
            if (chosen == null &&
                prefs.enginePref == ChessEnginePref.sfLatest &&
                _hasVerifiedNNUEFile == false)
              LoadingButtonBuilder(
                initialFuture: _downloadNNUEFileFuture,
                fetchData: () =>
                    ref.read(stockfishNnueServiceProvider).downloadNNUEFile(inBackground: false),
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
                        widget.onEngineChanged?.call();
                      }
                    },
                  );
                },
              ),
            if (chosen == null && _hasVerifiedNNUEFile == false && _hasUnusableNNUEFiles)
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
        ListSection(
          header: SettingsSectionTitle(context.l10n.engineSettings),
          children: [
            SliderSettingsTile(
              title: Text(context.l10n.searchTime),
              explanation: context.l10n.searchTimeDescription,
              value: prefs.engineSearchTime.inSeconds.toDouble(),
              values: kAvailableEngineSearchTimes.map((e) => e.inSeconds.toDouble()).toList(),
              labelBuilder: (value) =>
                  value == kMaxEngineSearchTime.inSeconds.toDouble() ? '∞' : '${value.toInt()}s',
              onChangeEnd: (value) {
                widget.onSetEngineSearchTime(Duration(seconds: value.toInt()));
              },
            ),
            if (widget.onSetNumEvalLines != null)
              SliderSettingsTile(
                title: Text(context.l10n.multipleLines),
                value: prefs.numEvalLines.toDouble(),
                values: const [0, 1, 2, 3, 4, 5],
                labelBuilder: (value) => value.toInt().toString(),
                onChangeEnd: (value) => widget.onSetNumEvalLines!.call(value.toInt()),
              ),
            SwitchSettingTile(
              title: const Text('Show multiple arrows'),
              value: prefs.showMultipleArrows,
              onChanged: (_) {
                ref.read(engineEvaluationPreferencesProvider.notifier).toggleShowMultipleArrows();
              },
            ),
            SwitchSettingTile(
              title: const Text('Multi-step best move'),
              subtitle: const Text('Show follow-up moves for the best line only'),
              value: prefs.showBestMovePv,
              onChanged: (_) {
                ref.read(engineEvaluationPreferencesProvider.notifier).toggleShowBestMovePv();
              },
            ),
            // an external engine always gets the threads and hash it was registered with
            if (chosen == null && maxEngineCores > 1)
              SliderSettingsTile(
                title: Text(context.l10n.threads),
                explanation: context.l10n.threadsDescriptionMobile,
                value: prefs.numEngineCores.toDouble(),
                values: List.generate(
                  maxEngineCores,
                  (index) => index + 1,
                ).map((e) => e.toDouble()).toList(),
                labelBuilder: (value) => value.toInt().toString(),
                onChangeEnd: (value) => widget.onSetEngineCores(value.toInt()),
              ),
            if (chosen == null && availableHashSizes.length > 1)
              SliderSettingsTile(
                title: const Text('Hash size'),
                explanation: 'Memory for the engine hash table. Takes effect on next engine start.',
                value: selectedHash.toDouble(),
                values: availableHashSizes.map((e) => e.toDouble()).toList(),
                labelBuilder: (value) => '${value.toInt()}MB',
                onChangeEnd: (value) {
                  ref
                      .read(engineEvaluationPreferencesProvider.notifier)
                      .setHashSizeInMb(value.toInt());
                },
              ),
          ],
        ),
      ],
    );
  }
}
