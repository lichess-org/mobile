import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_scan_preferences.dart';

import '../../test_container.dart';

void main() {
  group('TutorScanPreset', () {
    test('defines expected presets and matches exact depth/time pairs', () {
      expect(TutorScanPreset.fast.depth, 8);
      expect(TutorScanPreset.fast.maxTimePerPly, const Duration(milliseconds: 500));
      expect(TutorScanPreset.balanced.depth, 10);
      expect(TutorScanPreset.balanced.maxTimePerPly, const Duration(seconds: 1));
      expect(TutorScanPreset.deep.depth, 12);
      expect(TutorScanPreset.deep.maxTimePerPly, const Duration(seconds: 2));
      expect(TutorScanPreset.max.depth, 14);
      expect(TutorScanPreset.max.maxTimePerPly, const Duration(seconds: 3));

      expect(TutorScanPreset.match(10, const Duration(seconds: 1)), TutorScanPreset.balanced);
      expect(TutorScanPreset.match(8, const Duration(milliseconds: 500)), TutorScanPreset.fast);
      expect(TutorScanPreset.match(11, const Duration(seconds: 1)), isNull);
      expect(TutorScanPreset.match(10, const Duration(milliseconds: 1500)), isNull);
    });
  });

  group('formatting helpers', () {
    test('formatTutorScanTimePerPly formats whole and fractional seconds', () {
      expect(formatTutorScanTimePerPly(const Duration(milliseconds: 500)), '0.5s/ply');
      expect(formatTutorScanTimePerPly(const Duration(seconds: 1)), '1s/ply');
      expect(formatTutorScanTimePerPly(const Duration(milliseconds: 1500)), '1.5s/ply');
      expect(formatTutorScanTimePerPly(const Duration(seconds: 3)), '3s/ply');
    });

    test('formatTutorScanEta formats seconds, minutes, and hours', () {
      expect(formatTutorScanEta(const Duration(seconds: -5)), '0s');
      expect(formatTutorScanEta(const Duration(seconds: 42)), '42s');
      expect(formatTutorScanEta(const Duration(seconds: 135)), '2m 15s');
      expect(formatTutorScanEta(const Duration(seconds: 3840)), '1h 04m');
    });
  });

  group('engine clamping and thread allocation', () {
    test('deactivates Fairy-Stockfish below 3 threads and respects NNUE', () {
      const all = ISetConst({
        TutorScanEngine.sfLatest,
        TutorScanEngine.sfLight,
        TutorScanEngine.fairy,
      });
      expect(clampTutorScanEnginesForThreads(selected: all, threads: 3, hasNnue: true), all);
      expect(
        clampTutorScanEnginesForThreads(selected: all, threads: 2, hasNnue: true),
        const ISetConst({TutorScanEngine.sfLatest, TutorScanEngine.sfLight}),
      );
      expect(
        clampTutorScanEnginesForThreads(selected: all, threads: 1, hasNnue: true),
        const ISetConst({TutorScanEngine.sfLatest}),
      );
      expect(
        clampTutorScanEnginesForThreads(selected: all, threads: 4, hasNnue: false),
        const ISetConst({TutorScanEngine.sfLight, TutorScanEngine.fairy}),
      );
      expect(
        clampTutorScanEnginesForThreads(
          selected: const ISetConst({TutorScanEngine.sfLatest}),
          threads: 4,
          hasNnue: false,
        ),
        const ISetConst({TutorScanEngine.sfLight}),
      );
    });

    test('splits threads across engines with remainder going to strongest first', () {
      const all = ISetConst({
        TutorScanEngine.sfLatest,
        TutorScanEngine.sfLight,
        TutorScanEngine.fairy,
      });
      expect(allocateTutorScanThreads(selected: all, totalThreads: 7), const {
        TutorScanEngine.sfLatest: 3,
        TutorScanEngine.sfLight: 2,
        TutorScanEngine.fairy: 2,
      });
      expect(allocateTutorScanThreads(selected: all, totalThreads: 4), const {
        TutorScanEngine.sfLatest: 2,
        TutorScanEngine.sfLight: 1,
        TutorScanEngine.fairy: 1,
      });
      expect(
        allocateTutorScanThreads(
          selected: const ISetConst({TutorScanEngine.sfLatest, TutorScanEngine.sfLight}),
          totalThreads: 5,
        ),
        const {TutorScanEngine.sfLatest: 3, TutorScanEngine.sfLight: 2},
      );
    });
  });

  group('TutorScanPrefs', () {
    test('defaults use maxCores and balanced preset', () {
      final prefs = TutorScanPrefs.defaults(maxCores: 6);
      expect(prefs.threads, 6);
      expect(prefs.depth, 10);
      expect(prefs.maxTimePerPly, const Duration(seconds: 1));
      expect(prefs.enabledEngines, isNull);
      expect(prefs.matchingPreset, TutorScanPreset.balanced);
    });

    test('JSON round-trip preserves values, supports legacy key, and clamps fields', () {
      const original = TutorScanPrefs(
        threads: 3,
        depth: 12,
        maxTimePerPly: Duration(milliseconds: 2000),
        enabledEngines: ISetConst({TutorScanEngine.sfLatest, TutorScanEngine.fairy}),
      );
      final decoded = TutorScanPrefs.fromJson(original.toJson(), maxCores: 4);
      expect(decoded, original);

      final legacy = TutorScanPrefs.fromJson(const {
        'threads': 2,
        'depth': 10,
        'maxTimePerPlyMs': 1000,
        'enginePref': 'sfLatest',
      }, maxCores: 4);
      expect(legacy.enabledEngines, const ISetConst({TutorScanEngine.sfLatest}));

      final clamped = TutorScanPrefs.fromJson(const {
        'threads': 64,
        'depth': 99,
        'maxTimePerPlyMs': 50,
        'enabledEngines': ['unknown'],
      }, maxCores: 4);
      expect(clamped.threads, 4);
      expect(clamped.depth, kTutorScanMaxDepth);
      expect(clamped.maxTimePerPly, const Duration(milliseconds: kTutorScanMinTimeMs));
      expect(clamped.enabledEngines, isNull);
    });

    test('tutorScanPrefsProvider persists saved settings across containers', () async {
      final container = await makeContainer();
      final initial = container.read(tutorScanPrefsProvider);
      expect(initial.threads, maxEngineCores);
      expect(initial.matchingPreset, TutorScanPreset.balanced);

      const saved = TutorScanPrefs(
        threads: 3,
        depth: 14,
        maxTimePerPly: Duration(seconds: 3),
        enabledEngines: ISetConst({TutorScanEngine.sfLight, TutorScanEngine.fairy}),
      );
      await container.read(tutorScanPrefsProvider.notifier).save(saved);
      expect(container.read(tutorScanPrefsProvider), saved);

      final secondContainer = await makeContainer();
      expect(secondContainer.read(tutorScanPrefsProvider), saved);
    });
  });
}
