import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:lichess_mobile/src/model/engine/engine_diagnostics.dart';
import 'package:lichess_mobile/src/model/engine/engine_failure.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/model/engine/engine_transport.dart';
import 'package:lichess_mobile/src/model/engine/oex_engine_repository.dart';
import 'package:logging/logging.dart';

/// How long an OEX process is given to answer `uciok` during startup.
const _kUciHandshakeTimeout = Duration(seconds: 10);

/// How long an OEX process is given to exit cleanly after `quit` before receiving SIGTERM.
const _kQuitTimeout = Duration(seconds: 3);

/// How long an OEX process is given to exit after SIGTERM before receiving SIGKILL.
const _kKillTimeout = Duration(seconds: 1);

/// Seam for spawning OS processes, replaceable in unit tests.
typedef ProcessStarter =
    Future<Process> Function(
      String executable,
      List<String> arguments, {
      String? workingDirectory,
    });

/// An [EngineTransport] over a standalone Android OEX engine binary spawned via `dart:io`.
class OexEngineTransport._(
  @override final OexEngineSpec spec,
  final Process _process,
  List<String> startupLines,
) implements EngineTransport {
  this {
    _startupLines.addAll(startupLines);
    _controller.onListen = _replayStartupLines;
  }

  final _logger = Logger('OexEngineTransport');

  /// Resolves the OEX binary, spawns the process, and completes once it answers `uciok`.
  static Future<OexEngineTransport> connect(
    OexEngineSpec spec,
    OexEngineRepository repository, {
    ProcessStarter startProcess = Process.start,
    Duration handshakeTimeout = _kUciHandshakeTimeout,
  }) async {
    final resolved = await repository.resolveExecutable(spec.engine);
    if (resolved == null) {
      throw StateError(
        'OEX engine "${spec.engine.name}" is no longer installed or cannot be executed.',
      );
    }

    final process = await startProcess(
      resolved.executablePath,
      const [],
      workingDirectory: resolved.workingDirectory,
    );

    final buffered = <String>[];
    final handshake = Completer<void>();
    OexEngineTransport? transport;

    final stdoutSub = process.stdout
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen(
          (line) {
            final trimmed = line.trim();
            if (trimmed.isEmpty) return;
            if (transport == null) {
              buffered.add(trimmed);
              if (trimmed == 'uciok' && !handshake.isCompleted) {
                handshake.complete();
              }
            } else {
              transport._receive(trimmed);
            }
          },
          onError: (Object e, StackTrace st) {
            if (!handshake.isCompleted) {
              handshake.completeError(e, st);
            } else {
              transport?._die(
                transport._failure(
                  EngineFailureKind.runtime,
                  'The OEX engine output stream failed',
                  error: e,
                  stackTrace: st,
                ),
              );
            }
          },
        );

    // Always drain stderr so verbose third-party engines cannot fill the pipe buffer and deadlock.
    final stderrLogger = Logger('OexEngineTransport.stderr');
    final stderrSub = process.stderr
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen(
          (line) {
            if (line.trim().isNotEmpty) {
              stderrLogger.fine('[${spec.engine.name}] $line');
            }
          },
          onError: (Object e, StackTrace st) {
            stderrLogger.fine('[${spec.engine.name}] stderr error', e, st);
          },
        );

    unawaited(
      process.stdin.done.catchError((Object e, StackTrace st) {
        if (!handshake.isCompleted) {
          handshake.completeError(e, st);
        } else if (transport != null && !transport._disposing) {
          transport._die(
            transport._failure(
              EngineFailureKind.command,
              'The OEX engine input pipe closed unexpectedly',
              error: e,
              stackTrace: st,
            ),
          );
        }
      }),
    );

    unawaited(
      process.exitCode.then((exitCode) {
        if (!handshake.isCompleted) {
          handshake.completeError(
            StateError('OEX engine "${spec.engine.name}" exited during startup (code $exitCode)'),
          );
        } else if (transport != null) {
          transport._onProcessExit(exitCode);
        }
      }),
    );

    try {
      process.stdin.writeln('uci');
      await handshake.future.timeout(
        handshakeTimeout,
        onTimeout: () => throw TimeoutException(
          'OEX engine "${spec.engine.name}" did not answer uciok within '
          '${handshakeTimeout.inSeconds}s',
          handshakeTimeout,
        ),
      );
    } catch (_) {
      unawaited(stdoutSub.cancel());
      unawaited(stderrSub.cancel());
      process.kill(ProcessSignal.sigkill);
      rethrow;
    }

    transport = OexEngineTransport._(spec, process, buffered)
      .._stdoutSubscription = stdoutSub
      .._stderrSubscription = stderrSub;
    return transport;
  }

  final _controller = StreamController<String>.broadcast();
  final _death = Completer<EngineFailure?>();
  final List<String> _startupLines = [];
  bool _replayed = false;

  late final StreamSubscription<String> _stdoutSubscription;
  late final StreamSubscription<String> _stderrSubscription;

  bool _disposing = false;
  Future<void>? _disposal;

  @override
  Stream<String> get lines => _controller.stream;

  @override
  Future<EngineFailure?> get death => _death.future;

  @override
  bool get isDead => _death.isCompleted;

  @override
  EngineDiagnostics? get diagnostics => null;

  @override
  void send(String command) {
    if (_disposing || isDead) {
      _logger.fine('Dropping "$command": the OEX engine is gone or on its way out.');
      return;
    }
    try {
      _process.stdin.writeln(command);
    } catch (e, st) {
      _die(
        _failure(
          EngineFailureKind.command,
          'The OEX engine refused the command "$command"',
          error: e,
          stackTrace: st,
        ),
      );
    }
  }

  @override
  Future<void> dispose() {
    if (_disposal case final disposal?) return disposal;
    _disposing = true;
    return _disposal = _shutdown();
  }

  Future<void> _shutdown() async {
    try {
      try {
        _process.stdin.writeln('quit');
        await _process.stdin.flush().timeout(_kQuitTimeout);
      } catch (_) {
        // Broken pipe or already exited.
      }
      try {
        await _process.stdin.close().timeout(_kQuitTimeout);
      } catch (_) {
        // Ignore close failures on an exiting process.
      }

      try {
        await _process.exitCode.timeout(_kQuitTimeout);
      } on TimeoutException {
        _logger.warning('OEX engine "${spec.engine.name}" did not exit after quit; sending SIGTERM');
        _process.kill(ProcessSignal.sigterm);
        try {
          await _process.exitCode.timeout(_kKillTimeout);
        } on TimeoutException {
          _logger.warning('OEX engine "${spec.engine.name}" ignored SIGTERM; sending SIGKILL');
          _process.kill(ProcessSignal.sigkill);
          await _process.exitCode.timeout(_kKillTimeout).catchError((_) => -1);
        }
      }
    } catch (e, st) {
      _logger.warning('The OEX engine could not be disposed cleanly', e, st);
    } finally {
      unawaited(_stdoutSubscription.cancel());
      unawaited(_stderrSubscription.cancel());
      _die(null);
    }
  }

  void _onProcessExit(int exitCode) {
    if (_disposing) {
      _die(null);
    } else {
      _die(
        _failure(
          EngineFailureKind.runtime,
          'OEX engine "${spec.engine.name}" exited unexpectedly (exit code $exitCode)',
        ),
      );
    }
  }

  void _replayStartupLines() {
    if (_replayed) return;
    _replayed = true;
    for (final line in _startupLines) {
      _receive(line);
    }
    _startupLines.clear();
  }

  void _receive(String line) {
    if (_controller.isClosed) return;
    if (_replayed) {
      _controller.add(line);
    } else {
      _startupLines.add(line);
    }
  }

  void _die(EngineFailure? failure) {
    if (_death.isCompleted) return;
    _death.complete(failure);
    if (!_controller.isClosed) _controller.close();
  }

  EngineFailure _failure(
    EngineFailureKind kind,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) => EngineFailure(
    kind: kind,
    message: message,
    engine: spec.label,
    error: error,
    stackTrace: stackTrace,
  );
}