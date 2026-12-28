import 'package:dartchess/dartchess.dart';
import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/analysis/local_chart_scan_controller.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/common/node.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_context.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_scan_preferences.dart';

import '../../test_container.dart';
import '../engine/fake_engine.dart';

class _DepthRecordingFakeEngine() extends FakeEngine {
  final List<List<String>> goArgs = [];
  int depth = 10;

  @override
  void onGo(FakeEngineSession session, List<String> args) {
    goArgs.add(List<String>.of(args));
    final depthIdx = args.indexOf('depth');
    final reportedDepth = depthIdx != -1 && depthIdx + 1 < args.length
        ? int.parse(args[depthIdx + 1])
        : depth;
    session.emit('info depth $reportedDepth multipv 1 score cp 25 pv e7e5');
    session.emit('bestmove e7e5');
  }
}

Root _makeSampleRoot({int plies = 2}) {
  final root = Root(position: Chess.initial);
  const sans = ['e4', 'e5', 'Nf3', 'Nc6'];
  Node current = root;
  Position pos = Chess.initial;
  for (var i = 0; i < plies && i < sans.length; i++) {
    final move = pos.parseSan(sans[i])!;
    pos = pos.playUnchecked(move);
    final branch = Branch(position: pos, sanMove: SanMove(sans[i], move));
    current.addChild(branch);
    current = branch;
  }
  return root;
}

void main() {
  test('formatLocalScanStatus includes depth, engine count, threads, and ETA', () {
    const single = LocalChartScanState(
      isScanning: true,
      scannedCount: 5,
      totalCount: 20,
      targetDepth: 10,
      activeEngines: 1,
      activeThreads: 2,
      estimatedRemaining: Duration(seconds: 15),
    );
    expect(formatLocalScanStatus(single), 'Analyzing on device (5/20, d10 · 2t) · ~15s left');

    const multi = LocalChartScanState(
      isScanning: true,
      scannedCount: 10,
      totalCount: 40,
      targetDepth: 12,
      activeEngines: 2,
      activeThreads: 4,
    );
    expect(formatLocalScanStatus(multi), 'Analyzing on device (10/40, d12 · 2 engines · 4t)');
  });

  test('startManualScan uses direct go depth from tutorScanPrefsProvider and upgrades on deeper rescan', () async {
    final fake = _DepthRecordingFakeEngine();
    fakeEngine = fake;

    final container = await makeContainer(
      overrides: {
        engineBudgetProvider: engineBudgetProvider.overrideWithValue(
          const EngineBudget(maxMemoryInMb: 256, maxCores: 4),
        ),
      },
    );

    await container
        .read(tutorScanPrefsProvider.notifier)
        .save(
          const TutorScanPrefs(
            threads: 2,
            depth: 9,
            maxTimePerPly: Duration(seconds: 1),
            enabledEngines: ISetConst({TutorScanEngine.sfLight}),
          ),
        );

    // Disable live analysis so background scan state does not interfere.
    await container.read(engineEvaluationPreferencesProvider.notifier).toggle();

    const ctx = EvaluationContext(
      id: GameId('test0001'),
      variant: Variant.standard,
      initialPosition: Chess.initial,
    );
    final root = _makeSampleRoot(plies: 2);
    final sub = container.listen(localChartScanControllerProvider(ctx), (_, _) {});
    addTearDown(sub.close);

    final notifier = container.read(localChartScanControllerProvider(ctx).notifier);
    notifier.startManualScan(root.view);

    // Wait for completion.
    await Future<void>.delayed(const Duration(milliseconds: 200));

    var state = container.read(localChartScanControllerProvider(ctx));
    expect(state.isScanning, isFalse);
    expect(state.targetDepth, 9);
    expect(state.evalsByMoveIndex.length, 2);
    expect(fake.goArgs.length, 2);
    expect(fake.goArgs.every((a) => a.contains('depth') && a.contains('9')), isTrue);
    // Ply 0 is after White's move (Black to move), so cp +25 POV becomes -25 White POV.
    expect(state.evalsByMoveIndex[0]?.cp, -25);
    // Ply 1 is after Black's move (White to move), so cp +25 POV stays +25 White POV.
    expect(state.evalsByMoveIndex[1]?.cp, 25);

    // Re-scanning at depth 9 skips already-evaluated plies.
    fake.goArgs.clear();
    notifier.startManualScan(root.view, depth: 9);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(fake.goArgs, isEmpty);

    // Re-scanning at depth 12 upgrades both plies.
    notifier.startManualScan(root.view, depth: 12);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    state = container.read(localChartScanControllerProvider(ctx));
    expect(state.targetDepth, 12);
    expect(fake.goArgs.length, 2);
    expect(fake.goArgs.every((a) => a.contains('depth') && a.contains('12')), isTrue);
    expect(state.evalsByMoveIndex[0]?.depth, 12);
    expect(state.evalsByMoveIndex[1]?.depth, 12);
  });
}
