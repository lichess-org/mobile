import 'dart:convert';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show BaseClient, BaseRequest, ByteStream, StreamedResponse;
import 'package:lichess_mobile/src/db/database.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeStreamingClient() extends BaseClient {
  String ndjsonBody = '';

  @override
  Future<StreamedResponse> send(BaseRequest request) async {
    return StreamedResponse(ByteStream.fromBytes(utf8.encode(ndjsonBody)), 200);
  }
}

void main() {
  sqfliteFfiInit();

  test('streams NDJSON, caches digests/snapshots/mistakes, supports diff shift & clear', () async {
    final db = await openAppDatabase(databaseFactoryFfi, inMemoryDatabasePath);
    addTearDown(db.close);

    final client = _FakeStreamingClient()
      ..ndjsonBody = jsonEncode({
        'id': 'game0001',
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
            'analysis': {'accuracy': 85, 'acpl': 22},
          },
          'black': {
            'user': {'id': 'bob', 'name': 'Bob'},
            'rating': 1590,
          },
        },
        'opening': {'eco': 'B01', 'name': 'Scandinavian Defense'},
        'moves': 'e4 d5 exd5 Qxd5',
      });

    final repo = TutorRepository(client: client, dbFuture: Future.value(db));
    final fetched = await repo.fetchUserGames(
      userId: 'alice',
      config: const TutorRunConfig(maxGames: 50),
    );
    expect(fetched.length, 1);

    const snap1 = TutorSnapshotSummary(
      updatedAtMs: 1000,
      gameCount: 1,
      analyzedGameCount: 1,
      wins: 1,
      draws: 0,
      losses: 0,
      avgAccuracy: 85,
      avgAcpl: 22,
      blunderRatePerGame: 0,
      mistakeRatePerGame: 0,
      openingWinRates: IMapConst({'Scandinavian Defense': 1.0}),
      openingAccuracies: IMapConst({'Scandinavian Defense': 85.0}),
      phaseAccuracies: IMapConst({}),
      archetypeName: 'Balanced Strategist',
    );
    await repo.saveFullRun(
      userId: 'alice',
      digests: fetched,
      newSnapshot: snap1,
      config: const TutorRunConfig(maxGames: 50),
    );

    const snap2 = TutorSnapshotSummary(
      updatedAtMs: 2000,
      gameCount: 2,
      analyzedGameCount: 2,
      wins: 1,
      draws: 1,
      losses: 0,
      avgAccuracy: 88,
      avgAcpl: 18,
      blunderRatePerGame: 0,
      mistakeRatePerGame: 0,
      openingWinRates: IMapConst({'Scandinavian Defense': 0.75}),
      openingAccuracies: IMapConst({'Scandinavian Defense': 88.0}),
      phaseAccuracies: IMapConst({}),
      archetypeName: 'Opening Specialist',
    );
    await repo.saveIncrementalUpdate(
      userId: 'alice',
      newDigests: const IListConst([]),
      newSnapshot: snap2,
      config: const TutorRunConfig(maxGames: 50),
    );

    final prog = await repo.recordMistakeAttempt(
      userId: 'alice',
      mistakeId: 'game0001_2',
      mastered: true,
    );
    expect(prog.mastered, isTrue);
    expect(prog.attempts, 1);

    final cached = await repo.loadCachedData('alice');
    expect(cached.digests.length, 1);
    expect(cached.currentSnapshot?.gameCount, 2);
    expect(cached.previousSnapshot?.gameCount, 1);
    expect(cached.mistakeProgress['game0001_2']?.mastered, isTrue);

    await repo.clearCache('alice');
    final cleared = await repo.loadCachedData('alice');
    expect(cleared.digests, isEmpty);
    expect(cleared.currentSnapshot, isNull);
  });
}
