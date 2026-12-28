import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:lichess_mobile/src/model/engine/engine_utils.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_game_analyzer.dart';
import 'package:lichess_mobile/src/model/tutor/tutor_models.dart';
import 'package:logging/logging.dart';

final _logger = Logger('TutorGameAnalyzerPool');

/// Lazy pool of Dart isolates that parse and analyze raw Lichess NDJSON game lines in parallel.
///
/// Workers are spawned only when existing workers are busy and the pool is below [maxWorkers], so
/// small incremental updates stay cheap while large profile runs fan out across CPU cores.
class TutorGameAnalyzerPool({
  required final String userId,
  final String? viewerUserId,
  int? maxWorkers,
  final void Function(int analyzedCount, int activeWorkers)? onProgress,
}) {
  final int maxWorkers = math.max(1, maxWorkers ?? maxEngineCores);

  final List<_AnalyzerWorker> _workers = [];
  final Queue<(int id, String line)> _pending = Queue();
  final List<TutorGameDigest> _results = [];

  Completer<List<TutorGameDigest>>? _finishCompleter;
  int _nextId = 0;
  int _spawnedCount = 0;
  int _pendingOrRunning = 0;
  int _completedCount = 0;
  bool _closed = false;
  bool _aborted = false;

  /// Number of worker isolates currently live or starting.
  int get activeWorkerCount => _aborted ? 0 : _spawnedCount;

  /// Number of submitted game lines that have finished analyzing (including skipped/invalid ones).
  int get analyzedCount => _completedCount;

  /// Enqueues one NDJSON game [line] for parallel parsing and analysis.
  void submit(String line) {
    if (_closed || _aborted) return;
    _pending.add((_nextId++, line));
    _pendingOrRunning++;
    _dispatch();
  }

  /// Waits for all queued/in-flight jobs to complete, shuts down workers, and returns digests
  /// sorted newest-first by [TutorGameDigest.createdAtMs].
  Future<List<TutorGameDigest>> finish() {
    if (_aborted) return Future.value(const []);
    _closed = true;
    final existing = _finishCompleter;
    if (existing != null) return existing.future;

    if (_pendingOrRunning == 0) {
      dispose();
      return Future.value(_sortedResults());
    }

    final completer = Completer<List<TutorGameDigest>>();
    _finishCompleter = completer;
    return completer.future;
  }

  /// Immediately clears pending work and kills all spawned worker isolates.
  void dispose() {
    if (_aborted) return;
    _aborted = true;
    _closed = true;
    _pending.clear();
    _pendingOrRunning = 0;
    for (final worker in _workers) {
      worker.kill();
    }
    _workers.clear();
    if (_finishCompleter case final completer? when !completer.isCompleted) {
      completer.complete(_sortedResults());
    }
  }

  List<TutorGameDigest> _sortedResults() {
    final copy = List<TutorGameDigest>.of(_results)
      ..sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs));
    return copy;
  }

  void _dispatch() {
    if (_aborted) return;
    while (_pending.isNotEmpty) {
      _AnalyzerWorker? idle;
      for (final worker in _workers) {
        if (!worker.busy) {
          idle = worker;
          break;
        }
      }
      if (idle != null) {
        final job = _pending.removeFirst();
        idle.busy = true;
        idle.sendPort.send(job);
      } else {
        break;
      }
    }

    // Spawn additional workers only for queued items not already covered by in-flight spawns.
    final startingCount = _spawnedCount - _workers.length;
    final needed = _pending.length - startingCount;
    final canSpawn = maxWorkers - _spawnedCount;
    final toSpawn = math.min(needed, canSpawn);
    for (int i = 0; i < toSpawn; i++) {
      _spawnedCount++;
      unawaited(_spawnWorker());
    }
  }

  Future<void> _spawnWorker() async {
    final receivePort = ReceivePort();
    Isolate? isolate;
    try {
      isolate = await Isolate.spawn<(SendPort, String, String?)>(_analyzerWorkerEntry, (
        receivePort.sendPort,
        userId,
        viewerUserId,
      ), debugName: 'tutor-analyzer-$_spawnedCount');
    } catch (e, st) {
      receivePort.close();
      _logger.warning('Failed to spawn tutor analyzer isolate', e, st);
      if (!_aborted) {
        _spawnedCount = math.max(0, _spawnedCount - 1);
        _drainOnMainIsolateIfNoWorkers();
      }
      return;
    }

    if (_aborted) {
      receivePort.close();
      isolate.kill(priority: Isolate.immediate);
      return;
    }

    _AnalyzerWorker? worker;
    receivePort.listen((message) {
      if (_aborted) return;
      if (message is SendPort) {
        final created = _AnalyzerWorker(
          isolate: isolate!,
          sendPort: message,
          receivePort: receivePort,
        );
        worker = created;
        _workers.add(created);
        _dispatch();
        return;
      }
      if (message is (int, TutorGameDigest?, String?)) {
        final (_, digest, error) = message;
        if (error != null) {
          _logger.warning('Skipping malformed game JSON line for $userId: $error');
        } else if (digest != null) {
          _results.add(digest);
        }
        if (worker != null) worker!.busy = false;
        _completedCount++;
        _pendingOrRunning = math.max(0, _pendingOrRunning - 1);
        onProgress?.call(_completedCount, _spawnedCount);
        _checkFinishedOrDispatch();
      }
    });
  }

  /// Fallback if the runtime cannot spawn any worker isolate.
  void _drainOnMainIsolateIfNoWorkers() {
    if (_workers.isNotEmpty || _spawnedCount > 0) return;
    while (_pending.isNotEmpty && !_aborted) {
      final (_, line) = _pending.removeFirst();
      try {
        final json = jsonDecode(line) as Map<String, dynamic>;
        final digest = analyzeRawGameJson(json: json, userId: userId, viewerUserId: viewerUserId);
        if (digest != null) _results.add(digest);
      } catch (e, st) {
        _logger.warning('Skipping malformed game JSON line for $userId', e, st);
      }
      _completedCount++;
      _pendingOrRunning = math.max(0, _pendingOrRunning - 1);
      onProgress?.call(_completedCount, 0);
    }
    _checkFinishedOrDispatch();
  }

  void _checkFinishedOrDispatch() {
    if (_aborted) return;
    if (_pending.isNotEmpty) {
      _dispatch();
      return;
    }
    if (_closed && _pendingOrRunning == 0) {
      final results = _sortedResults();
      final completer = _finishCompleter;
      _finishCompleter = null;
      for (final worker in _workers) {
        worker.kill();
      }
      _workers.clear();
      _aborted = true;
      completer?.complete(results);
    }
  }
}

class _AnalyzerWorker({
  required final Isolate isolate,
  required final SendPort sendPort,
  required final ReceivePort receivePort,
}) {
  bool busy = false;

  void kill() {
    try {
      sendPort.send(null);
    } catch (_) {
      // Ignore send errors while tearing down.
    }
    receivePort.close();
    isolate.kill(priority: Isolate.immediate);
  }
}

void _analyzerWorkerEntry((SendPort, String, String?) init) {
  final (replyPort, userId, viewerUserId) = init;
  final inbox = ReceivePort();
  replyPort.send(inbox.sendPort);
  inbox.listen((message) {
    if (message == null) {
      inbox.close();
      return;
    }
    final (_, line) = message as (int, String);
    try {
      final json = jsonDecode(line) as Map<String, dynamic>;
      final digest = analyzeRawGameJson(json: json, userId: userId, viewerUserId: viewerUserId);
      replyPort.send((0, digest, null));
    } catch (e) {
      replyPort.send((0, null, e.toString()));
    }
  });
}
