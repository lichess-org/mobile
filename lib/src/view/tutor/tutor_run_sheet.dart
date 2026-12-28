import 'dart:async';
import 'dart:math' as math;

import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_scan_preferences.dart';
import 'package:lichess_mobile/src/service/weights_service.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/widgets/adaptive_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

const List<int> _kGameCountPresets = [50, 100, 200, 500, 1000];

const List<Perf> _kSelectablePerfs = [
  Perf.ultraBullet,
  Perf.bullet,
  Perf.blitz,
  Perf.rapid,
  Perf.classical,
  Perf.correspondence,
  Perf.chess960,
  Perf.crazyhouse,
  Perf.atomic,
  Perf.antichess,
  Perf.kingOfTheHill,
  Perf.threeCheck,
  Perf.horde,
  Perf.racingKings,
];

/// Modal sheet to configure a full Tutor & Insights game fetch run.
class const TutorRunConfigSheet({
  required final TutorRunConfig initialConfig,
  required final String username,
  required final void Function(TutorRunConfig config) onStart,
  super.key,
}) extends StatefulWidget {
  @override
  State<TutorRunConfigSheet> createState() => _TutorRunConfigSheetState();
}

class _TutorRunConfigSheetState() extends State<TutorRunConfigSheet> {
  late int _maxGames = widget.initialConfig.maxGames;
  late ISet<Perf> _perfs = widget.initialConfig.perfs;
  late Side? _side = widget.initialConfig.side;
  late bool _ratedOnly = widget.initialConfig.ratedOnly;
  late TutorDateRange _dateRange = widget.initialConfig.dateRange;
  late final TextEditingController _customCtrl = TextEditingController(
    text: _kGameCountPresets.contains(widget.initialConfig.maxGames)
        ? ''
        : '${widget.initialConfig.maxGames}',
  );

  @override
  void dispose() {
    _customCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BottomSheetScrollableContainer(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text('Analyze ${widget.username}', style: const TextStyle(fontSize: 18, fontWeight: .w700)),
        const SizedBox(height: 4),
        const Text(
          'Games download straight from Lichess and are analyzed and cached locally on your device.',
          style: TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 16),
        const Text('Number of recent games', style: TextStyle(fontWeight: .w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in _kGameCountPresets)
              ChoiceChip(
                label: Text('$preset'),
                selected: _maxGames == preset,
                onSelected: (_) => setState(() {
                  _maxGames = preset;
                  _customCtrl.clear();
                }),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _customCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Custom game count (10–2500)',
            border: OutlineInputBorder(),
            isDense: true,
          ),
          onChanged: (val) {
            final parsed = int.tryParse(val.trim());
            if (parsed != null && parsed >= 10 && parsed <= 2500) {
              setState(() => _maxGames = parsed);
            }
          },
        ),
        const SizedBox(height: 16),
        const Text('Color', style: TextStyle(fontWeight: .w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Both'),
              selected: _side == null,
              onSelected: (_) => setState(() => _side = null),
            ),
            ChoiceChip(
              label: const Text('White'),
              selected: _side == Side.white,
              onSelected: (_) => setState(() => _side = Side.white),
            ),
            ChoiceChip(
              label: const Text('Black'),
              selected: _side == Side.black,
              onSelected: (_) => setState(() => _side = Side.black),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Rated games only'),
          value: _ratedOnly,
          onChanged: (v) => setState(() => _ratedOnly = v),
        ),
        const SizedBox(height: 8),
        const Text('Date range', style: TextStyle(fontWeight: .w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final dr in TutorDateRange.values)
              ChoiceChip(
                label: Text(dr.label),
                selected: _dateRange == dr,
                onSelected: (_) => setState(() => _dateRange = dr),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(
              child: Text('Variants / speeds (empty = all)', style: TextStyle(fontWeight: .w600)),
            ),
            TextButton(
              onPressed: () => setState(() => _perfs = kDefaultTutorPerfs),
              style: TextButton.styleFrom(
                visualDensity: .compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Text('Standard'),
            ),
            TextButton(
              onPressed: () => setState(() => _perfs = const ISetConst({})),
              style: TextButton.styleFrom(
                visualDensity: .compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Text('All'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final perf in _kSelectablePerfs)
              FilterChip(
                label: Text(perf.shortTitle),
                selected: _perfs.contains(perf),
                onSelected: (sel) => setState(() {
                  _perfs = sel ? _perfs.add(perf) : _perfs.remove(perf);
                }),
              ),
          ],
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text('Start analysis ($_maxGames games)'),
          onPressed: () {
            Navigator.of(context).pop();
            widget.onStart(
              TutorRunConfig(
                maxGames: _maxGames,
                perfs: _perfs,
                side: _side,
                ratedOnly: _ratedOnly,
                dateRange: _dateRange,
              ),
            );
          },
        ),
      ],
    );
  }
}

const List<int> _kScanCountPresets = [20, 50, 100, 200];

/// Callback signature when starting a local Stockfish batch scan from [TutorStockfishScanSheet].
typedef TutorScanStartCallback = void Function({
  required int maxGames,
  required int depth,
  required Duration maxTimePerPly,
  required int threads,
  required ISet<TutorScanEngine> engines,
});

/// Modal sheet to configure a single- or multi-engine on-device Stockfish scan for unanalyzed games
/// or a single game's mainline analysis.
class const TutorStockfishScanSheet({
  final int unanalyzedCount = 1,
  final bool singleGame = false,
  final int? plyCount,
  required final TutorScanStartCallback onStart,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<TutorStockfishScanSheet> createState() => _TutorStockfishScanSheetState();
}

class _TutorStockfishScanSheetState() extends ConsumerState<TutorStockfishScanSheet> {
  late int _maxGames;
  late int _threads;
  late int _depth;
  late Duration _maxTimePerPly;
  late ISet<TutorScanEngine> _selectedEngines;
  late final ValueListenable<double> _downloadProgress;
  bool _showCustom = false;
  bool? _hasVerifiedNnue;
  bool _isDownloadingNnue = false;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(tutorScanPrefsProvider);
    final globalEngine = ref.read(engineEvaluationPreferencesProvider).enginePref;
    final maxCores = math.max(1, ref.read(engineBudgetProvider).maxCores);
    _downloadProgress = ref.read(stockfishNnueServiceProvider).nnueDownloadProgress;

    _maxGames = widget.singleGame ? 1 : widget.unanalyzedCount.clamp(1, 20);
    _threads = saved.threads.clamp(1, maxCores);
    _depth = saved.depth;
    _maxTimePerPly = saved.maxTimePerPly;
    final initialEngines =
        saved.enabledEngines ?? ISet([TutorScanEngine.fromEnginePref(globalEngine)]);
    _selectedEngines = clampTutorScanEnginesForThreads(
      selected: initialEngines,
      threads: _threads,
      hasNnue: true,
    );
    _showCustom = saved.matchingPreset == null;

    unawaited(_checkNnue());
  }

  Future<void> _checkNnue() async {
    final hasNnue = await ref.read(stockfishNnueServiceProvider).checkNNUEFile();
    if (!mounted) return;
    setState(() {
      _hasVerifiedNnue = hasNnue;
      if (!hasNnue) {
        _selectedEngines = clampTutorScanEnginesForThreads(
          selected: _selectedEngines,
          threads: _threads,
          hasNnue: false,
        );
      }
    });
  }

  Future<void> _downloadNnue() async {
    if (_isDownloadingNnue) return;
    setState(() => _isDownloadingNnue = true);
    final ok = await ref.read(stockfishNnueServiceProvider).downloadNNUEFile(inBackground: false);
    if (!mounted) return;
    setState(() {
      _isDownloadingNnue = false;
      if (ok) {
        _hasVerifiedNnue = true;
      }
    });
  }

  void _setThreads(int nextThreads) {
    setState(() {
      _threads = nextThreads;
      _selectedEngines = clampTutorScanEnginesForThreads(
        selected: _selectedEngines,
        threads: _threads,
        hasNnue: _hasVerifiedNnue ?? true,
      );
    });
  }

  void _toggleEngine(TutorScanEngine engine, bool checked) {
    final next = checked ? _selectedEngines.add(engine) : _selectedEngines.remove(engine);
    if (next.isEmpty) return;
    setState(() {
      _selectedEngines = clampTutorScanEnginesForThreads(
        selected: next,
        threads: _threads,
        hasNnue: _hasVerifiedNnue ?? true,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final maxCap = math.max(1, widget.unanalyzedCount);
    final maxCores = math.max(1, ref.read(engineBudgetProvider).maxCores);
    final matchingPreset = TutorScanPreset.match(_depth, _maxTimePerPly);
    final canUseLatest = _hasVerifiedNnue ?? false;
    final hasCheckedNnue = _hasVerifiedNnue != null;
    final subtitleColor = textShade(context, Styles.subtitleOpacity);
    final effectiveSelected = clampTutorScanEnginesForThreads(
      selected: _selectedEngines,
      threads: _threads,
      hasNnue: _hasVerifiedNnue ?? true,
    );
    final allocation = allocateTutorScanThreads(
      selected: effectiveSelected,
      totalThreads: _threads,
    );
    final activeCount = allocation.length;

    return BottomSheetScrollableContainer(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          widget.singleGame ? 'Analyze on device' : 'Local Stockfish Batch Scan',
          style: const TextStyle(fontSize: 18, fontWeight: .w700),
        ),
        const SizedBox(height: 4),
        Text(
          widget.singleGame
              ? (widget.plyCount != null
                    ? 'Runs Stockfish locally across ${widget.plyCount} plies. '
                          'Settings are shared with Tutor batch scans.'
                    : 'Runs Stockfish locally on this game. '
                          'Settings are shared with Tutor batch scans.')
              : '${widget.unanalyzedCount} Standard / Chess960 games have no Lichess server analysis. '
                    'Runs locally on device and saves after every game.',
          style: TextStyle(fontSize: 12, color: subtitleColor),
        ),
        if (!widget.singleGame) ...[
          const SizedBox(height: 16),
          Text('Games to scan: $_maxGames', style: const TextStyle(fontWeight: .w600)),
          if (maxCap > 1) ...[
            Slider(
              value: _maxGames.toDouble().clamp(1, maxCap.toDouble()),
              min: 1,
              max: maxCap.toDouble(),
              divisions: maxCap <= 200 ? maxCap - 1 : null,
              label: '$_maxGames',
              onChanged: (v) => setState(() => _maxGames = v.round().clamp(1, maxCap)),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in _kScanCountPresets)
                  if (preset < maxCap)
                    ChoiceChip(
                      label: Text('$preset'),
                      selected: _maxGames == preset,
                      onSelected: (_) => setState(() => _maxGames = preset),
                    ),
                ChoiceChip(
                  label: Text('All ($maxCap)'),
                  selected: _maxGames == maxCap,
                  onSelected: (_) => setState(() => _maxGames = maxCap),
                ),
              ],
            ),
          ],
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                'CPU threads: $_threads / $maxCores',
                style: const TextStyle(fontWeight: .w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          maxCores > 1
              ? (_threads == maxCores
                    ? 'Uses all cores minus 1 to keep the UI responsive.'
                    : 'Higher threads finish faster using more battery & heat.')
              : '1 core available for engine use on this device.',
          style: TextStyle(fontSize: 11, color: subtitleColor),
        ),
        if (maxCores > 1)
          Slider(
            value: _threads.toDouble().clamp(1, maxCores.toDouble()),
            min: 1,
            max: maxCores.toDouble(),
            divisions: maxCores - 1,
            label: '$_threads',
            onChanged: (v) => _setThreads(v.round().clamp(1, maxCores)),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(
              child: Text('Local engines', style: TextStyle(fontWeight: .w600)),
            ),
            Text(
              widget.singleGame
                  ? (activeCount > 1
                        ? 'Parallel · $activeCount positions at once'
                        : 'Single (1 position)')
                  : (activeCount > 1 ? 'Parallel · $activeCount games at once' : 'Single (1 game)'),
              style: TextStyle(fontSize: 11, fontWeight: .w600, color: subtitleColor),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          widget.singleGame
              ? 'Up to 3 positions can be evaluated at once using distinct bundled engine binaries. '
                    'Mobile OS & plugin limits prevent cloning extra Stockfish copies at runtime.'
              : 'Up to 3 games can run at once using distinct bundled engine binaries. '
                    'Mobile OS & plugin limits prevent cloning extra Stockfish copies at runtime.',
          style: TextStyle(fontSize: 11, color: subtitleColor),
        ),
        const SizedBox(height: 6),
        for (final engine in TutorScanEngine.values) ...[
          Builder(
            builder: (context) {
              final isSelected = effectiveSelected.contains(engine);
              final isOnlySelected = isSelected && effectiveSelected.length == 1;
              final needsNnue = engine.requiresNnue && !canUseLatest;
              final lacksThreadsForFairy = engine == .fairy && _threads < 3;
              final lacksThreadSlot = !isSelected && effectiveSelected.length >= _threads;
              final enabled =
                  !isOnlySelected && !needsNnue && !lacksThreadsForFairy && !lacksThreadSlot;
              final assignedThreads = allocation[engine];

              final subtitle = switch (engine) {
                .sfLatest when needsNnue =>
                  hasCheckedNnue
                      ? 'Not downloaded ($nnueDownloadSizeMB) · Stronger evaluation'
                      : 'Checking NNUE file…',
                .sfLatest => 'Full strength official Stockfish 19',
                .sfLight => 'Fast bundled Stockfish 19',
                .fairy when lacksThreadsForFairy =>
                  'Needs at least 3 CPU threads to run in parallel',
                .fairy => 'Slightly weaker evals on standard chess',
              };

              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                controlAffinity: .leading,
                value: isSelected,
                onChanged: enabled ? (v) => _toggleEngine(engine, v ?? false) : null,
                title: Row(
                  children: [
                    Text(engine.label, style: const TextStyle(fontWeight: .w600, fontSize: 13)),
                    if (assignedThreads != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: ColorScheme.of(context).secondaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${assignedThreads}t',
                          style: const TextStyle(fontSize: 10, fontWeight: .w700),
                        ),
                      ),
                    ],
                  ],
                ),
                subtitle: Text(subtitle, style: TextStyle(fontSize: 11, color: subtitleColor)),
              );
            },
          ),
          if (engine == .sfLatest && _hasVerifiedNnue == false)
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 8, bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _isDownloadingNnue
                        ? ValueListenableBuilder<double>(
                            valueListenable: _downloadProgress,
                            builder: (context, progress, _) => Column(
                              crossAxisAlignment: .start,
                              children: [
                                Text(
                                  'Downloading $latestNetSizeMB NNUE… ${(progress * 100).round()}%',
                                  style: const TextStyle(fontSize: 11, fontWeight: .w600),
                                ),
                                const SizedBox(height: 4),
                                LinearProgressIndicator(value: progress > 0 ? progress : null),
                              ],
                            ),
                          )
                        : Text(
                            'Download the $latestNetSizeMB NNUE network to unlock SF 19 ($latestNetSizeMB) for stronger analysis and parallel scanning.',
                            style: TextStyle(fontSize: 11, color: subtitleColor),
                          ),
                  ),
                  if (!_isDownloadingNnue) ...[
                    const SizedBox(width: 8),
                    FilledButton.tonalIcon(
                      icon: const Icon(Icons.download_rounded, size: 16),
                      label: const Text('Download'),
                      style: FilledButton.styleFrom(visualDensity: .compact),
                      onPressed: _downloadNnue,
                    ),
                  ],
                ],
              ),
            ),
        ],
        if (activeCount >= 3)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: Text(
              'Note: Running 3 engines at once exceeds the standard 2-engine RAM budget and may use extra memory on lower-RAM devices.',
              style: TextStyle(fontSize: 11, color: ColorScheme.of(context).error),
            ),
          ),
        const SizedBox(height: 12),
        const Text('Detail level', style: TextStyle(fontWeight: .w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in TutorScanPreset.values)
              ChoiceChip(
                label: Text('${preset.label} (${preset.shortDescription})'),
                selected: matchingPreset == preset,
                onSelected: (_) => setState(() {
                  _depth = preset.depth;
                  _maxTimePerPly = preset.maxTimePerPly;
                }),
              ),
          ],
        ),
        const SizedBox(height: 8),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => setState(() => _showCustom = !_showCustom),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(_showCustom ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 20),
                const SizedBox(width: 4),
                Text(
                  matchingPreset == null
                      ? 'Custom (d$_depth · ${formatTutorScanTimePerPly(_maxTimePerPly)})'
                      : 'Custom depth & time',
                  style: const TextStyle(fontSize: 13, fontWeight: .w600),
                ),
              ],
            ),
          ),
        ),
        if (_showCustom) ...[
          const SizedBox(height: 8),
          Text('Target depth: $_depth', style: const TextStyle(fontWeight: .w600)),
          Slider(
            value: _depth.toDouble().clamp(
              kTutorScanMinDepth.toDouble(),
              kTutorScanMaxDepth.toDouble(),
            ),
            min: kTutorScanMinDepth.toDouble(),
            max: kTutorScanMaxDepth.toDouble(),
            divisions: kTutorScanMaxDepth - kTutorScanMinDepth,
            label: 'Depth $_depth',
            onChanged: (v) =>
                setState(() => _depth = v.round().clamp(kTutorScanMinDepth, kTutorScanMaxDepth)),
          ),
          const SizedBox(height: 6),
          Text(
            'Max time per move: ${formatTutorScanTimePerPly(_maxTimePerPly)}',
            style: const TextStyle(fontWeight: .w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final ms in kTutorScanTimeOptionsMs)
                ChoiceChip(
                  label: Text(formatTutorScanTimePerPly(Duration(milliseconds: ms))),
                  selected: _maxTimePerPly.inMilliseconds == ms,
                  onSelected: (_) => setState(() => _maxTimePerPly = Duration(milliseconds: ms)),
                ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        FilledButton.icon(
          icon: const Icon(Icons.memory_rounded),
          label: Text(
            widget.singleGame
                ? 'Analyze game'
                      '${activeCount > 1 ? ' · $activeCount engines' : ''}'
                      ' · ${_threads}t · d$_depth'
                : 'Scan $_maxGames ${_maxGames == 1 ? 'game' : 'games'}'
                      '${activeCount > 1 ? ' · $activeCount engines' : ''}'
                      ' · ${_threads}t · d$_depth',
          ),
          onPressed: () {
            unawaited(
              ref
                  .read(tutorScanPrefsProvider.notifier)
                  .save(
                    TutorScanPrefs(
                      threads: _threads,
                      depth: _depth,
                      maxTimePerPly: _maxTimePerPly,
                      enabledEngines: effectiveSelected,
                    ),
                  ),
            );
            Navigator.of(context).pop();
            widget.onStart(
              maxGames: _maxGames,
              depth: _depth,
              maxTimePerPly: _maxTimePerPly,
              threads: _threads,
              engines: effectiveSelected,
            );
          },
        ),
      ],
    );
  }
}
