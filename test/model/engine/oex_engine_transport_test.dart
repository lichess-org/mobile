import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/engine/engine_failure.dart';
import 'package:lichess_mobile/src/model/engine/engine_spec.dart';
import 'package:lichess_mobile/src/model/engine/oex_engine.dart';
import 'package:lichess_mobile/src/model/engine/oex_engine_repository.dart';
import 'package:lichess_mobile/src/model/engine/oex_engine_transport.dart';

class _FakeIOSink implements IOSink {
  _FakeIOSink(this.onCommand);

  final void Function(String line) onCommand;
  final List<String> commands = [];
  final _done = Completer<void>();

  @override
  Encoding encoding = utf8;

  @override
  void writeln([Object? object = '']) {
    final line = '$object';
    commands.add(line);
    onCommand(line);
  }

  @override
  Future<void> flush() async {}

  @override
  Future<void> close() async {
    if (!_done.isCompleted) _done.complete();
  }

  @override
  Future<void> get done => _done.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProcess implements Process {
  _FakeProcess() {
    _stdin = _FakeIOSink(_handleCommand);
  }

  final _stdout = StreamController<List<int>>();
  final _stderr = StreamController<List<int>>();
  final _exitCode = Completer<int>();
  late final _FakeIOSink _stdin;
  final List<ProcessSignal> killSignals = [];
  bool respondToUci = true;
  bool exitOnQuit = true;

  void emitStdout(String line) => _stdout.add(utf8.encode('$line\n'));
  void emitStderr(String line) => _stderr.add(utf8.encode('$line\n'));

  void finish(int code) {
    if (!_exitCode.isCompleted) _exitCode.complete(code);
    if (!_stdout.isClosed) unawaited(_stdout.close());
    if (!_stderr.isClosed) unawaited(_stderr.close());
  }

  void _handleCommand(String command) {
    if (command == 'uci' && respondToUci) {
      emitStdout('id name Fake OEX 1.0');
      emitStdout('option name Threads type spin default 1 min 1 max 8');
      emitStdout('uciok');
    } else if (command == 'quit' && exitOnQuit) {
      finish(0);
    }
  }

  @override
  Stream<List<int>> get stdout => _stdout.stream;

  @override
  Stream<List<int>> get stderr => _stderr.stream;

  @override
  IOSink get stdin => _stdin;

  @override
  Future<int> get exitCode => _exitCode.future;

  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) {
    killSignals.add(signal);
    finish(-1);
    return true;
  }

  @override
  int get pid => 12345;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(kOexEnginesChannelName);
  const engine = OexEngine(
    id: 'com.example.fake:libfake.so',
    name: 'Fake OEX',
    packageName: 'com.example.fake',
    fileName: 'libfake.so',
  );
  const spec = OexEngineSpec(engine);

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async {
        if (call.method == 'resolveExecutable') {
          return {
            'executablePath': '/data/app/com.example.fake/lib/arm64/libfake.so',
            'workingDirectory': '/tmp/oex',
          };
        }
        return null;
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      null,
    );
  });

  test('performs uci handshake, replays startup lines, and disposes cleanly', () async {
    final fakeProcess = _FakeProcess();
    final repo = OexEngineRepository(isSupported: true);

    final transport = await OexEngineTransport.connect(
      spec,
      repo,
      startProcess: (_, _, {workingDirectory}) async => fakeProcess,
    );

    final received = <String>[];
    final sub = transport.lines.listen(received.add);
    await pumpEventQueue();

    expect(received, [
      'id name Fake OEX 1.0',
      'option name Threads type spin default 1 min 1 max 8',
      'uciok',
    ]);

    transport.send('isready');
    fakeProcess.emitStdout('readyok');
    await pumpEventQueue();
    expect(received.last, 'readyok');

    await transport.dispose();
    expect(transport.isDead, isTrue);
    expect(await transport.death, isNull);
    await sub.cancel();
  });

  test('reports runtime EngineFailure when process crashes unexpectedly', () async {
    final fakeProcess = _FakeProcess();
    final repo = OexEngineRepository(isSupported: true);

    final transport = await OexEngineTransport.connect(
      spec,
      repo,
      startProcess: (_, _, {workingDirectory}) async => fakeProcess,
    );

    fakeProcess.finish(139);
    final failure = await transport.death;

    expect(failure, isNotNull);
    expect(failure!.kind, EngineFailureKind.runtime);
    expect(failure.engine, 'oex');
    expect(transport.isDead, isTrue);
  });

  test('kills process and throws TimeoutException if uciok never arrives', () async {
    final fakeProcess = _FakeProcess()..respondToUci = false;
    final repo = OexEngineRepository(isSupported: true);

    await expectLater(
      OexEngineTransport.connect(
        spec,
        repo,
        startProcess: (_, _, {workingDirectory}) async => fakeProcess,
        handshakeTimeout: const Duration(milliseconds: 50),
      ),
      throwsA(isA<TimeoutException>()),
    );
    expect(fakeProcess.killSignals, contains(ProcessSignal.sigkill));
  });
}