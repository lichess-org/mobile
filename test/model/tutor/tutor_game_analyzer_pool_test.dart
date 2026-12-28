import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_game_analyzer_pool.dart';

String _sampleGameLine({required String id, required int createdAtMs}) => jsonEncode({
  'id': id,
  'rated': true,
  'variant': 'standard',
  'speed': 'blitz',
  'perf': 'blitz',
  'createdAt': createdAtMs,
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
  'moves': 'e4 d5 exd5 Qxd5 Nc3 Qa5',
});

void main() {
  test('empty pool finishes immediately without spawning workers', () async {
    final pool = TutorGameAnalyzerPool(userId: 'alice', maxWorkers: 4);
    final results = await pool.finish();
    expect(results, isEmpty);
    expect(pool.activeWorkerCount, 0);
    expect(pool.analyzedCount, 0);
  });

  test('spawns workers lazily for single game', () async {
    final pool = TutorGameAnalyzerPool(userId: 'alice', maxWorkers: 4);
    pool.submit(_sampleGameLine(id: 'g1', createdAtMs: 1700000001000));
    expect(pool.activeWorkerCount, 1);

    final results = await pool.finish();
    expect(results.length, 1);
    expect(results.first.gameId, 'g1');
    expect(pool.activeWorkerCount, 0);
  });

  test('analyzes batch in parallel across isolates and sorts newest-first', () async {
    final progressEvents = <(int, int)>[];
    final pool = TutorGameAnalyzerPool(
      userId: 'alice',
      maxWorkers: 3,
      onProgress: (done, workers) => progressEvents.add((done, workers)),
    );

    final lines = [
      _sampleGameLine(id: 'oldest', createdAtMs: 1700000001000),
      '{not valid json',
      _sampleGameLine(id: 'middle', createdAtMs: 1700000002000),
      _sampleGameLine(id: 'newest', createdAtMs: 1700000003000),
      _sampleGameLine(id: 'second', createdAtMs: 1700000002500),
    ];
    for (final line in lines) {
      pool.submit(line);
    }

    expect(pool.activeWorkerCount, 3);
    final results = await pool.finish();
    expect(results.map((d) => d.gameId).toList(), ['newest', 'second', 'middle', 'oldest']);
    expect(pool.analyzedCount, lines.length);
    expect(progressEvents.length, lines.length);
    expect(pool.activeWorkerCount, 0);
  });

  test('dispose cancels pending work and shuts down workers cleanly', () async {
    final pool = TutorGameAnalyzerPool(userId: 'alice', maxWorkers: 2);
    for (int i = 0; i < 6; i++) {
      pool.submit(_sampleGameLine(id: 'g$i', createdAtMs: 1700000000000 + i));
    }
    pool.dispose();
    expect(pool.activeWorkerCount, 0);
    final results = await pool.finish();
    expect(results, isEmpty);
  });
}
