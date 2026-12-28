import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/db/database.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/engine/engine_budget.dart';
import 'package:lichess_mobile/src/model/engine/evaluation_preferences.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_controller.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_game_analyzer.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_repository.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_scan_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../test_container.dart';
import '../engine/fake_engine.dart';

class _DepthFakeEngine() extends FakeEngine {
  int goDepthCount = 0;

  @override
  void onGo(FakeEngineSession session, List<String> args) {
    if (args.contains('depth')) {
      goDepthCount++;
    }
    session.emit('info depth 10 multipv 1 score cp 25 pv e7e5');
    session.emit('bestmove e7e5');
  }
}

void main() {
  sqfliteFfiInit();

  test(
    'startLocalStockfishScan uses Engine directly with go depth and no 200ms throttle',
    () async {
      final fake = _DepthFakeEngine();
      fakeEngine = fake;

      final db = await openAppDatabase(databaseFactoryFfi, inMemoryDatabasePath);
      addTearDown(db.close);

      final digest = analyzeRawGameJson(
        json: {
          'id': 'scan0001',
          'rated': true,
          'variant': 'standard',
          'speed': 'blitz',
          'perf': 'blitz',
          'createdAt': 1700000000000,
          'status': 'resign',
          'winner': 'white',
          'players': {
            'white': {
              'user': {'id': 'alice', 'name': 'Alice'},
              'rating': 1600,
            },
            'black': {
              'user': {'id': 'bob', 'name': 'Bob'},
              'rating': 1590,
            },
          },
          'moves': 'e4 e5 Nf3 Nc6',
        },
        userId: 'alice',
      )!;
      expect(digest.hasEvals, isFalse);

      final repo = TutorRepository(client: testContainerMockClient, dbFuture: Future.value(db));
      await repo.saveFullRun(
        userId: 'alice',
        digests: [digest].lock,
        newSnapshot: const TutorSnapshotSummary(
          updatedAtMs: 1000,
          gameCount: 1,
          analyzedGameCount: 0,
          wins: 1,
          draws: 0,
          losses: 0,
          avgAccuracy: null,
          avgAcpl: null,
          blunderRatePerGame: 0,
          mistakeRatePerGame: 0,
          openingWinRates: IMapConst({}),
          openingAccuracies: IMapConst({}),
          phaseAccuracies: IMapConst({}),
          archetypeName: 'Balanced',
        ),
        config: const TutorRunConfig(),
      );

      final container = await makeContainer(
        overrides: {
          databaseProvider: databaseProvider.overrideWith((_) => Future.value(db)),
          engineBudgetProvider: engineBudgetProvider.overrideWithValue(
            const EngineBudget(maxMemoryInMb: 256, maxCores: 4),
          ),
        },
      );
      const args = TutorArgs(userId: UserId('alice'), username: 'Alice');
      final sub = container.listen(tutorControllerProvider(args), (_, _) {});
      addTearDown(sub.close);

      // Wait for initial cache load.
      while (container.read(tutorControllerProvider(args)).isLoadingCache) {
        await Future<void>.delayed(Duration.zero);
      }

      final sw = Stopwatch()..start();
      await container
          .read(tutorControllerProvider(args).notifier)
          .startLocalStockfishScan(
            maxGames: 1,
            depth: 10,
            maxTimePerPly: const Duration(seconds: 2),
            threads: 3,
            enginePref: ChessEnginePref.sfLight,
          );
      sw.stop();

      expect(fake.goDepthCount, 4);
      expect(fake.commands, contains('setoption name Threads value 3'));
      // Without the old 200ms/ply throttle, 4 instant plies finish far faster than 800ms.
      expect(sw.elapsedMilliseconds, lessThan(600));

      final state = container.read(tutorControllerProvider(args));
      expect(state.isScanning, isFalse);
      expect(state.scanGamesDone, 1);
      expect(state.digests.single.hasEvals, isTrue);
      expect(state.digests.single.evalSource, TutorEvalSource.local);
    },
  );

  test('startLocalStockfishScan runs multiple engines concurrently via shared queue', () async {
    final fake = _DepthFakeEngine();
    fakeEngine = fake;

    final db = await openAppDatabase(databaseFactoryFfi, inMemoryDatabasePath);
    addTearDown(db.close);

    final digests = [
      for (int i = 0; i < 4; i++)
        analyzeRawGameJson(
          json: {
            'id': 'par0000$i',
            'rated': true,
            'variant': 'standard',
            'speed': 'blitz',
            'perf': 'blitz',
            'createdAt': 1700000000000 + i * 1000,
            'status': 'resign',
            'winner': 'white',
            'players': {
              'white': {
                'user': {'id': 'alice', 'name': 'Alice'},
                'rating': 1600,
              },
              'black': {
                'user': {'id': 'bob', 'name': 'Bob'},
                'rating': 1590,
              },
            },
            'moves': 'e4 e5 Nf3 Nc6',
          },
          userId: 'alice',
        )!,
    ];

    final repo = TutorRepository(client: testContainerMockClient, dbFuture: Future.value(db));
    await repo.saveFullRun(
      userId: 'alice',
      digests: digests.lock,
      newSnapshot: const TutorSnapshotSummary(
        updatedAtMs: 1000,
        gameCount: 4,
        analyzedGameCount: 0,
        wins: 4,
        draws: 0,
        losses: 0,
        avgAccuracy: null,
        avgAcpl: null,
        blunderRatePerGame: 0,
        mistakeRatePerGame: 0,
        openingWinRates: IMapConst({}),
        openingAccuracies: IMapConst({}),
        phaseAccuracies: IMapConst({}),
        archetypeName: 'Balanced',
      ),
      config: const TutorRunConfig(),
    );

    final container = await makeContainer(
      overrides: {
        databaseProvider: databaseProvider.overrideWith((_) => Future.value(db)),
        engineBudgetProvider: engineBudgetProvider.overrideWithValue(
          const EngineBudget(maxMemoryInMb: 256, maxCores: 4),
        ),
      },
    );
    const args = TutorArgs(userId: UserId('alice'), username: 'Alice');
    final sub = container.listen(tutorControllerProvider(args), (_, _) {});
    addTearDown(sub.close);

    while (container.read(tutorControllerProvider(args)).isLoadingCache) {
      await Future<void>.delayed(Duration.zero);
    }

    await container
        .read(tutorControllerProvider(args).notifier)
        .startLocalStockfishScan(
          maxGames: 4,
          depth: 10,
          maxTimePerPly: const Duration(seconds: 2),
          threads: 3,
          engines: const ISetConst({TutorScanEngine.sfLight, TutorScanEngine.fairy}),
        );

    final state = container.read(tutorControllerProvider(args));
    expect(state.isScanning, isFalse);
    expect(state.scanEngines, 2);
    expect(state.scanThreads, 3);
    expect(state.scanGamesDone, 4);
    expect(state.digests.every((d) => d.hasEvals && d.evalSource == .local), isTrue);
    // 4 games * 4 plies each = 16 searches across the 2 engines.
    expect(fake.goDepthCount, 16);
    expect(fake.startCount, 2);
    // 3 threads split across [sfLight, fairy] -> 2t + 1t.
    expect(fake.commands, contains('setoption name Threads value 2'));
    expect(fake.commands, contains('setoption name Threads value 1'));
  });
}
