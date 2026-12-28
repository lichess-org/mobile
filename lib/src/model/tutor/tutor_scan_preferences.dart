import 'dart:convert';
import 'dart:math' as math;

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/src/binding/binding.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';

final _logger = Logger('TutorScanPreferences');

const _kTutorScanPrefsStorageKey = 'tutor.scan_prefs.v1';

const int kTutorScanMinDepth = 6;
const int kTutorScanMaxDepth = 18;
const int kTutorScanMinTimeMs = 500;
const int kTutorScanMaxTimeMs = 5000;

/// Selectable max search time options per ply (in milliseconds) in custom scan controls.
const List<int> kTutorScanTimeOptionsMs = [500, 1000, 1500, 2000, 3000, 5000];

/// Detail-level presets for the Local Stockfish Batch Scan.
enum TutorScanPreset(final String label, final int depth, final Duration maxTimePerPly) {
  fast('Fast', 8, Duration(milliseconds: 500)),
  balanced('Balanced', 10, Duration(seconds: 1)),
  deep('Deep', 12, Duration(seconds: 2)),
  max('Max', 14, Duration(seconds: 3));

  String get shortDescription => 'd$depth · ${formatTutorScanTimePerPly(maxTimePerPly)}';

  /// Returns the preset matching [depth] and [maxTimePerPly], or `null` for custom settings.
  static TutorScanPreset? match(int depth, Duration maxTimePerPly) {
    for (final preset in TutorScanPreset.values) {
      if (preset.depth == depth && preset.maxTimePerPly == maxTimePerPly) {
        return preset;
      }
    }
    return null;
  }
}

/// Formats a per-ply search time such as `0.5s/ply`, `1s/ply`, or `1.5s/ply`.
String formatTutorScanTimePerPly(Duration duration) {
  final ms = duration.inMilliseconds;
  if (ms % 1000 == 0) return '${ms ~/ 1000}s/ply';
  return '${(ms / 1000).toStringAsFixed(1)}s/ply';
}

/// Formats a scan ETA cleanly (e.g., `42s`, `2m 15s`, `1h 04m`).
String formatTutorScanEta(Duration eta) {
  final totalSeconds = math.max(0, eta.inSeconds);
  if (totalSeconds < 60) return '${totalSeconds}s';
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  if (hours > 0) {
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }
  return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
}

/// Local engines that can participate in the Tutor batch scan, ordered strongest first.
enum TutorScanEngine() {
  sfLatest,
  sfLight,
  fairy;

  String get label => switch (this) {
    .sfLatest => 'SF 19 ($latestNetSizeMB)',
    .sfLight => 'SF 19 ($lightNetSizeMB)',
    .fairy => 'Fairy-Stockfish',
  };

  String get shortLabel => switch (this) {
    .sfLatest => '94MB',
    .sfLight => '1MB',
    .fairy => 'Fairy',
  };

  bool get requiresNnue => this == .sfLatest;

  static TutorScanEngine fromEnginePref(ChessEnginePref pref) => switch (pref) {
    .sfLatest => .sfLatest,
    .sfLight => .sfLight,
  };
}

/// Filters and clamps [selected] engines so they satisfy NNUE availability and [threads].
///
/// Always keeps at least 1 engine (falling back to [TutorScanEngine.sfLight]). Deactivates
/// [TutorScanEngine.fairy] automatically whenever [threads] is below 3.
ISet<TutorScanEngine> clampTutorScanEnginesForThreads({
  required ISet<TutorScanEngine> selected,
  required int threads,
  required bool hasNnue,
}) {
  final effectiveThreads = math.max(1, threads);
  final ordered = [
    for (final engine in TutorScanEngine.values)
      if (selected.contains(engine) &&
          (!engine.requiresNnue || hasNnue) &&
          (engine != .fairy || effectiveThreads >= 3))
        engine,
  ];
  if (ordered.isEmpty) {
    return const ISetConst({TutorScanEngine.sfLight});
  }
  return ordered.take(effectiveThreads).toISet();
}

/// Splits [totalThreads] across [selected] engines, giving remainder cores to stronger engines.
Map<TutorScanEngine, int> allocateTutorScanThreads({
  required ISet<TutorScanEngine> selected,
  required int totalThreads,
}) {
  final ordered = [
    for (final engine in TutorScanEngine.values)
      if (selected.contains(engine)) engine,
  ];
  if (ordered.isEmpty) return const {};
  final activeCount = math.min(ordered.length, math.max(1, totalThreads));
  final active = ordered.take(activeCount).toList();
  final effectiveTotal = math.max(active.length, totalThreads);
  final base = effectiveTotal ~/ active.length;
  final remainder = effectiveTotal % active.length;
  return {for (int i = 0; i < active.length; i++) active[i]: base + (i < remainder ? 1 : 0)};
}

/// Persisted settings for the Tutor Local Stockfish Batch Scan.
///
/// Stored separately from global live analysis engine preferences.
@immutable
class const TutorScanPrefs({
  required final int threads,
  final int depth = 10,
  final Duration maxTimePerPly = const Duration(seconds: 1),

  /// Selected local engines to run (1 = Single, 2+ = Parallel), or `null` to follow global pref.
  final ISet<TutorScanEngine>? enabledEngines,
}) {
  factory defaults({int? maxCores}) => TutorScanPrefs(
    threads: math.max(1, maxCores ?? maxEngineCores),
    depth: TutorScanPreset.balanced.depth,
    maxTimePerPly: TutorScanPreset.balanced.maxTimePerPly,
  );

  /// The matching detail preset, or `null` when custom depth/time values are selected.
  TutorScanPreset? get matchingPreset => TutorScanPreset.match(depth, maxTimePerPly);

  TutorScanPrefs copyWith({
    int? threads,
    int? depth,
    Duration? maxTimePerPly,
    ISet<TutorScanEngine>? Function()? enabledEngines,
  }) => TutorScanPrefs(
    threads: threads ?? this.threads,
    depth: depth ?? this.depth,
    maxTimePerPly: maxTimePerPly ?? this.maxTimePerPly,
    enabledEngines: enabledEngines != null ? enabledEngines() : this.enabledEngines,
  );

  Map<String, dynamic> toJson() => {
    'threads': threads,
    'depth': depth,
    'maxTimePerPlyMs': maxTimePerPly.inMilliseconds,
    if (enabledEngines != null) 'enabledEngines': [for (final e in enabledEngines!) e.name],
  };

  factory fromJson(Map<String, dynamic> json, {int? maxCores}) {
    final effectiveMaxCores = math.max(1, maxCores ?? maxEngineCores);
    final rawThreads = (json['threads'] as num?)?.toInt() ?? effectiveMaxCores;
    final rawDepth = (json['depth'] as num?)?.toInt() ?? TutorScanPreset.balanced.depth;
    final rawTimeMs =
        (json['maxTimePerPlyMs'] as num?)?.toInt() ??
        TutorScanPreset.balanced.maxTimePerPly.inMilliseconds;

    ISet<TutorScanEngine>? enabledEngines;
    final rawEngines = json['enabledEngines'];
    if (rawEngines is List) {
      final parsed = <TutorScanEngine>{};
      for (final item in rawEngines) {
        if (item is String) {
          final match = TutorScanEngine.values.where((e) => e.name == item).firstOrNull;
          if (match != null) parsed.add(match);
        }
      }
      if (parsed.isNotEmpty) enabledEngines = parsed.lock;
    } else {
      // Backward compatibility with the earlier single-engine `enginePref` key.
      final rawEngine = json['enginePref'] as String?;
      enabledEngines = switch (rawEngine) {
        'sfLight' => const ISetConst({TutorScanEngine.sfLight}),
        'sfLatest' => const ISetConst({TutorScanEngine.sfLatest}),
        _ => null,
      };
    }

    return TutorScanPrefs(
      threads: rawThreads.clamp(1, effectiveMaxCores),
      depth: rawDepth.clamp(kTutorScanMinDepth, kTutorScanMaxDepth),
      maxTimePerPly: Duration(
        milliseconds: rawTimeMs.clamp(kTutorScanMinTimeMs, kTutorScanMaxTimeMs),
      ),
      enabledEngines: enabledEngines,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TutorScanPrefs &&
          other.threads == threads &&
          other.depth == depth &&
          other.maxTimePerPly == maxTimePerPly &&
          other.enabledEngines == enabledEngines);

  @override
  int get hashCode => Object.hash(threads, depth, maxTimePerPly, enabledEngines);
}

final tutorScanPrefsProvider = NotifierProvider<TutorScanPrefsNotifier, TutorScanPrefs>(
  TutorScanPrefsNotifier.new,
  name: 'TutorScanPrefsProvider',
);

class TutorScanPrefsNotifier() extends Notifier<TutorScanPrefs> {
  @override
  TutorScanPrefs build() {
    final stored = LichessBinding.instance.sharedPreferences.getString(_kTutorScanPrefsStorageKey);
    if (stored == null) return TutorScanPrefs.defaults();
    try {
      final decoded = jsonDecode(stored);
      if (decoded is Map<String, dynamic>) {
        return TutorScanPrefs.fromJson(decoded);
      }
    } catch (e, st) {
      _logger.warning('Failed to decode tutor scan prefs:', e, st);
    }
    return TutorScanPrefs.defaults();
  }

  Future<void> save(TutorScanPrefs prefs) async {
    final clamped = TutorScanPrefs(
      threads: prefs.threads.clamp(1, math.max(1, maxEngineCores)),
      depth: prefs.depth.clamp(kTutorScanMinDepth, kTutorScanMaxDepth),
      maxTimePerPly: Duration(
        milliseconds: prefs.maxTimePerPly.inMilliseconds.clamp(
          kTutorScanMinTimeMs,
          kTutorScanMaxTimeMs,
        ),
      ),
      enabledEngines: prefs.enabledEngines,
    );
    state = clamped;
    await LichessBinding.instance.sharedPreferences.setString(
      _kTutorScanPrefsStorageKey,
      jsonEncode(clamped.toJson()),
    );
  }
}
