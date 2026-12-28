import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/engine_utils.dart';

void main() {
  group('EngineBudget', () {
    test('gives every engine the same table, whatever it is for', () {
      const budget = EngineBudget(maxMemoryInMb: 300, maxCores: 4);
      expect(budget.engineHash, 150);
    });

    test('two resident engines never ask for more than the budget', () {
      for (final memory in [25, 64, 128, 200, 300, 512, 1200, 4096]) {
        final budget = EngineBudget(maxMemoryInMb: memory, maxCores: 4);
        expect(
          budget.engineHash * kMaxResidentEngines,
          lessThanOrEqualTo(memory < 32 ? 32 : memory),
          reason: 'memory=$memory',
        );
      }
    });

    test('never gives an engine a table too small to be worth having', () {
      const tiny = EngineBudget(maxMemoryInMb: 25, maxCores: 1);
      expect(tiny.engineHash, 16);
    });

    test('caps a large device, which cannot be asked for one huge block', () {
      // `TranspositionTable::resize` calls `exit(EXIT_FAILURE)` — killing the app, not the engine —
      // when the allocation fails, and it is one contiguous block.
      const big = EngineBudget(maxMemoryInMb: 4096, maxCores: 8);
      expect(big.engineHash, kMaxHashPerEngineInMb);
    });

    test('the evaluator leaves at least half the cores to the UI', () {
      // It searches while the board is being touched and animated, so saturating the device shows
      // up as dropped frames in the move animation.
      for (final cores in [1, 2, 3, 4, 7, 8]) {
        final budget = EngineBudget(maxMemoryInMb: 300, maxCores: cores);
        expect(budget.offlineEvalThreads, greaterThanOrEqualTo(1));
        expect(budget.offlineEvalThreads, lessThanOrEqualTo(cores - budget.offlineEvalThreads + 1));
      }

      expect(const EngineBudget(maxMemoryInMb: 300, maxCores: 7).offlineEvalThreads, 3);
      expect(const EngineBudget(maxMemoryInMb: 300, maxCores: 1).offlineEvalThreads, 1);
    });

    test('an opponent on its own engine gets the threads its level asks for', () {
      const budget = EngineBudget(maxMemoryInMb: 300, maxCores: 3);
      expect(budget.offlineOpponentThreads(sharesEngineWithEvaluator: false, threads: 2), 2);
    });

    test('cores are clamped but never split: one engine searches at a time', () {
      const budget = EngineBudget(maxMemoryInMb: 300, maxCores: 3);
      expect(budget.analysisThreads(1), 1);
      expect(budget.analysisThreads(3), 3);
      expect(budget.analysisThreads(8), 3);
      expect(budget.analysisThreads(0), 1);
    });
  });

  group('engineMaxMemoryFor', () {
    test('gives a small device a share of what it has', () {
      expect(engineMaxMemoryFor(512), 32);
      expect(engineMaxMemoryFor(1024), 64);
      expect(engineMaxMemoryFor(2048), 128);
    });

    test('a small device still leaves both resident engines a usable table', () {
      final budget = EngineBudget(maxMemoryInMb: engineMaxMemoryFor(2048), maxCores: 4);
      expect(budget.engineHash, 64);
    });

    test('a large device is bounded by the cap rather than by its RAM', () {
      final budget = EngineBudget(maxMemoryInMb: engineMaxMemoryFor(12288), maxCores: 8);
      expect(budget.engineHash, kMaxHashPerEngineInMb);
    });

    test('user-selectable hash sizes allow up to 512MB when RAM permits', () {
      const large = EngineBudget(maxMemoryInMb: 1200, maxCores: 8);
      expect(large.maxUserHash, kMaxUserHashPerEngineInMb);
      expect(large.availableHashSizes, [16, 32, 64, 128, 256, 512]);
      expect(large.hashSizeFor(null), large.engineHash);
      expect(large.hashSizeFor(512), 512);
      expect(large.hashSizeFor(1024), 512);
      expect(large.hashSizeFor(8), 16);

      const small = EngineBudget(maxMemoryInMb: 128, maxCores: 4);
      expect(small.availableHashSizes, [16, 32, 64]);
      expect(small.hashSizeFor(512), 64);
    });
  });
}
