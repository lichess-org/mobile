import 'dart:async';
import 'dart:convert';

import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' show AbortableRequest, Client, RequestAbortedException;
import 'package:lichess_mobile/src/db/database.dart';
import 'package:lichess_mobile/src/model/common/id.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_game_analyzer_pool.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';
import 'package:lichess_mobile/src/network/http.dart';
import 'package:logging/logging.dart';
import 'package:sqflite/sqflite.dart';

final _logger = Logger('TutorRepository');

/// Cached snapshot metadata returned when opening a user profile or tutor screen.
class const TutorCachedData({
  required final IList<TutorGameDigest> digests,
  required final TutorSnapshotSummary? currentSnapshot,
  required final TutorSnapshotSummary? previousSnapshot,
  required final TutorRunConfig? lastConfig,
  required final IMap<String, TutorMistakeProgress> mistakeProgress,
});

/// Lightweight snapshot preview provider for `UserScreen` and `ProfileScreen`.
final tutorSnapshotSummaryProvider = FutureProvider.autoDispose
    .family<TutorSnapshotSummary?, UserId>((ref, userId) {
      final repo = ref.watch(tutorRepositoryProvider);
      return repo.loadCurrentSnapshotSummary(userId.value);
    }, name: 'TutorSnapshotSummaryProvider');

final tutorRepositoryProvider = Provider<TutorRepository>((ref) {
  final Client client = ref.watch(lichessClientProvider);
  final dbFuture = ref.watch(databaseProvider.future);
  return TutorRepository(client: client, dbFuture: dbFuture);
}, name: 'TutorRepositoryProvider');

class const TutorRepository({
  required final Client client,
  required final Future<Database> dbFuture,
}) {
  /// Streams and parses games for [userId] from `/api/games/user/{userId}` using a lazy parallel
  /// Dart isolate pool for CPU-bound parsing and replay.
  ///
  /// When [sinceMs] is provided, only games newer than that timestamp are requested (incremental
  /// Update mode). Calls [onProgress] as lines arrive and [onAnalysisProgress] with fetched,
  /// analyzed, target, and active worker counts.
  Future<IList<TutorGameDigest>> fetchUserGames({
    required String userId,
    required TutorRunConfig config,
    int? sinceMs,
    String? viewerUserId,
    Future<void>? abortTrigger,
    int? maxWorkers,
    void Function(int fetchedCount, int targetCount)? onProgress,
    void Function(int fetchedCount, int analyzedCount, int targetCount, int workers)?
    onAnalysisProgress,
  }) async {
    final now = DateTime.now();
    final cutoffMs = config.dateRange.cutoffFrom(now)?.millisecondsSinceEpoch;
    final effectiveSince = (sinceMs != null && cutoffMs != null)
        ? (sinceMs > cutoffMs ? sinceMs : cutoffMs)
        : (sinceMs ?? cutoffMs);

    final queryParams = <String, String>{
      'max': config.maxGames.toString(),
      'moves': 'true',
      'clocks': 'true',
      'evals': 'true',
      'accuracy': 'true',
      'opening': 'true',
      'division': 'true',
      if (config.perfs.isNotEmpty) 'perfType': config.perfs.map((p) => p.name).join(','),
      if (config.side != null) 'color': config.side!.name,
      if (config.ratedOnly) 'rated': 'true',
      if (effectiveSince != null) 'since': effectiveSince.toString(),
    };

    final uri = lichessUri('/api/games/user/$userId', queryParams);
    final request = AbortableRequest('GET', uri, abortTrigger: abortTrigger)
      ..headers['Accept'] = 'application/x-ndjson';

    final response = await client.send(request);
    if (response.statusCode >= 400) {
      throw ServerException(
        response.statusCode,
        'Failed to fetch games for $userId (HTTP ${response.statusCode}).',
        uri,
        null,
      );
    }

    int received = 0;
    int analyzed = 0;
    int workers = 0;
    bool aborted = false;
    final pool = TutorGameAnalyzerPool(
      userId: userId,
      viewerUserId: viewerUserId,
      maxWorkers: maxWorkers,
      onProgress: (done, activeWorkers) {
        analyzed = done;
        workers = activeWorkers;
        onAnalysisProgress?.call(received, analyzed, config.maxGames, workers);
      },
    );

    if (abortTrigger != null) {
      unawaited(
        abortTrigger.then((_) {
          aborted = true;
          pool.dispose();
        }),
      );
    }

    try {
      final lines = response.stream.transform(utf8.decoder).transform(const LineSplitter());
      await for (final line in lines) {
        if (aborted) throw RequestAbortedException(uri);
        if (line.trim().isEmpty) continue;
        received++;
        pool.submit(line);
        workers = pool.activeWorkerCount;
        onProgress?.call(received, config.maxGames);
        onAnalysisProgress?.call(received, analyzed, config.maxGames, workers);
      }
      if (aborted) throw RequestAbortedException(uri);
      final digests = await pool.finish();
      if (aborted) throw RequestAbortedException(uri);
      return digests.lock;
    } catch (_) {
      pool.dispose();
      rethrow;
    } finally {
      pool.dispose();
    }
  }

  /// Loads only the `current` snapshot summary for fast profile preview rendering.
  Future<TutorSnapshotSummary?> loadCurrentSnapshotSummary(String userId) async {
    final db = await dbFuture;
    final normalized = userId.toLowerCase();
    final rows = await db.query(
      'tutor_snapshot',
      where: 'userId = ? AND slot = ?',
      whereArgs: [normalized, 'current'],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    try {
      final json = jsonDecode(rows.first['summary']! as String) as Map<String, dynamic>;
      return TutorSnapshotSummary.fromJson(json);
    } catch (e, st) {
      _logger.warning('Failed to decode cached tutor summary for $userId', e, st);
      return null;
    }
  }

  /// Loads all cached digests, snapshots, last run config, and mistake progress for [userId].
  Future<TutorCachedData> loadCachedData(String userId) async {
    final db = await dbFuture;
    final normalized = userId.toLowerCase();

    final digestRows = await db.query(
      'tutor_game_digest',
      where: 'userId = ?',
      whereArgs: [normalized],
      orderBy: 'createdAt DESC',
    );
    final digests = <TutorGameDigest>[];
    for (final row in digestRows) {
      try {
        final json = jsonDecode(row['digest']! as String) as Map<String, dynamic>;
        digests.add(TutorGameDigest.fromJson(json));
      } catch (e, st) {
        _logger.warning('Skipping corrupt cached digest for $userId', e, st);
      }
    }

    final snapRows = await db.query('tutor_snapshot', where: 'userId = ?', whereArgs: [normalized]);
    TutorSnapshotSummary? currentSnap;
    TutorSnapshotSummary? prevSnap;
    TutorRunConfig? lastConfig;
    for (final row in snapRows) {
      final slot = row['slot'] as String?;
      try {
        final summary = TutorSnapshotSummary.fromJson(
          jsonDecode(row['summary']! as String) as Map<String, dynamic>,
        );
        if (slot == 'current') {
          currentSnap = summary;
          lastConfig = TutorRunConfig.fromJson(
            jsonDecode(row['config']! as String) as Map<String, dynamic>,
          );
        } else if (slot == 'previous') {
          prevSnap = summary;
        }
      } catch (e, st) {
        _logger.warning('Failed to decode cached snapshot ($slot) for $userId', e, st);
      }
    }

    final progressRows = await db.query(
      'tutor_mistake_progress',
      where: 'userId = ?',
      whereArgs: [normalized],
    );
    final progress = <String, TutorMistakeProgress>{};
    for (final row in progressRows) {
      final id = row['mistakeId']! as String;
      progress[id] = TutorMistakeProgress(
        mistakeId: id,
        mastered: ((row['mastered'] as int?) ?? 0) == 1,
        attempts: (row['attempts'] as int?) ?? 0,
        lastDrilledMs: row['lastDrilled'] as int?,
      );
    }

    return TutorCachedData(
      digests: digests.lock,
      currentSnapshot: currentSnap,
      previousSnapshot: prevSnap,
      lastConfig: lastConfig,
      mistakeProgress: progress.lock,
    );
  }

  /// Replaces cached game digests for [userId] (Full Rerun) and shifts `current` -> `previous`
  /// snapshot for rerun diffing.
  Future<void> saveFullRun({
    required String userId,
    required IList<TutorGameDigest> digests,
    required TutorSnapshotSummary newSnapshot,
    required TutorRunConfig config,
  }) async {
    final db = await dbFuture;
    final normalized = userId.toLowerCase();
    final nowIso = DateTime.now().toIso8601String();

    await db.transaction((txn) async {
      await _shiftCurrentToPrevious(txn, normalized, nowIso);
      await txn.delete('tutor_game_digest', where: 'userId = ?', whereArgs: [normalized]);
      final batch = txn.batch();
      for (final d in digests) {
        batch.insert('tutor_game_digest', {
          'userId': normalized,
          'gameId': d.gameId,
          'createdAt': d.createdAtMs,
          'hasEvals': d.hasEvals ? 1 : 0,
          'digestSource': d.evalSource.name,
          'digest': jsonEncode(d.toJson()),
          'lastModified': nowIso,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
      await _saveCurrentSnapshot(txn, normalized, newSnapshot, config, nowIso);
    });
  }

  /// Merges newly fetched digests into SQLite (Update mode) and shifts `current` -> `previous`.
  Future<void> saveIncrementalUpdate({
    required String userId,
    required IList<TutorGameDigest> newDigests,
    required TutorSnapshotSummary newSnapshot,
    required TutorRunConfig config,
  }) async {
    final db = await dbFuture;
    final normalized = userId.toLowerCase();
    final nowIso = DateTime.now().toIso8601String();

    await db.transaction((txn) async {
      await _shiftCurrentToPrevious(txn, normalized, nowIso);
      if (newDigests.isNotEmpty) {
        final batch = txn.batch();
        for (final d in newDigests) {
          batch.insert('tutor_game_digest', {
            'userId': normalized,
            'gameId': d.gameId,
            'createdAt': d.createdAtMs,
            'hasEvals': d.hasEvals ? 1 : 0,
            'digestSource': d.evalSource.name,
            'digest': jsonEncode(d.toJson()),
            'lastModified': nowIso,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        }
        await batch.commit(noResult: true);
      }
      await _saveCurrentSnapshot(txn, normalized, newSnapshot, config, nowIso);
    });
  }

  /// Persists a single updated game digest (e.g. after local Stockfish scan).
  Future<void> saveDigest({required String userId, required TutorGameDigest digest}) async {
    final db = await dbFuture;
    final normalized = userId.toLowerCase();
    await db.insert('tutor_game_digest', {
      'userId': normalized,
      'gameId': digest.gameId,
      'createdAt': digest.createdAtMs,
      'hasEvals': digest.hasEvals ? 1 : 0,
      'digestSource': digest.evalSource.name,
      'digest': jsonEncode(digest.toJson()),
      'lastModified': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Saves only the current snapshot metadata without shifting `previous`.
  Future<void> updateCurrentSnapshot({
    required String userId,
    required TutorSnapshotSummary snapshot,
    required TutorRunConfig config,
  }) async {
    final db = await dbFuture;
    final normalized = userId.toLowerCase();
    await _saveCurrentSnapshot(db, normalized, snapshot, config, DateTime.now().toIso8601String());
  }

  /// Records a drill attempt and mastery status for [mistakeId].
  Future<TutorMistakeProgress> recordMistakeAttempt({
    required String userId,
    required String mistakeId,
    required bool mastered,
  }) async {
    final db = await dbFuture;
    final normalized = userId.toLowerCase();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final existing = await db.query(
      'tutor_mistake_progress',
      where: 'userId = ? AND mistakeId = ?',
      whereArgs: [normalized, mistakeId],
      limit: 1,
    );
    final prevAttempts = existing.isEmpty ? 0 : ((existing.first['attempts'] as int?) ?? 0);
    final prevMastered = existing.isNotEmpty && ((existing.first['mastered'] as int?) ?? 0) == 1;
    final updated = TutorMistakeProgress(
      mistakeId: mistakeId,
      mastered: prevMastered || mastered,
      attempts: prevAttempts + 1,
      lastDrilledMs: nowMs,
    );
    await db.insert('tutor_mistake_progress', {
      'userId': normalized,
      'mistakeId': mistakeId,
      'mastered': updated.mastered ? 1 : 0,
      'attempts': updated.attempts,
      'lastDrilled': nowMs,
      'lastModified': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    return updated;
  }

  /// Removes all cached digests, snapshots, and drill progress for [userId].
  Future<void> clearCache(String userId) async {
    final db = await dbFuture;
    final normalized = userId.toLowerCase();
    await db.transaction((txn) async {
      await txn.delete('tutor_game_digest', where: 'userId = ?', whereArgs: [normalized]);
      await txn.delete('tutor_snapshot', where: 'userId = ?', whereArgs: [normalized]);
      await txn.delete('tutor_mistake_progress', where: 'userId = ?', whereArgs: [normalized]);
    });
  }

  Future<void> _shiftCurrentToPrevious(
    DatabaseExecutor db,
    String normalizedUserId,
    String nowIso,
  ) async {
    final rows = await db.query(
      'tutor_snapshot',
      where: 'userId = ? AND slot = ?',
      whereArgs: [normalizedUserId, 'current'],
      limit: 1,
    );
    if (rows.isEmpty) return;
    final current = rows.first;
    await db.insert('tutor_snapshot', {
      'userId': normalizedUserId,
      'slot': 'previous',
      'updatedAt': current['updatedAt'],
      'gameCount': current['gameCount'],
      'summary': current['summary'],
      'config': current['config'],
      'lastModified': nowIso,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> _saveCurrentSnapshot(
    DatabaseExecutor db,
    String normalizedUserId,
    TutorSnapshotSummary snapshot,
    TutorRunConfig config,
    String nowIso,
  ) async {
    await db.insert('tutor_snapshot', {
      'userId': normalizedUserId,
      'slot': 'current',
      'updatedAt': snapshot.updatedAtMs,
      'gameCount': snapshot.gameCount,
      'summary': jsonEncode(snapshot.toJson()),
      'config': jsonEncode(config.toJson()),
      'lastModified': nowIso,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
