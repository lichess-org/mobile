import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/engine/oex_engine.dart';
import 'package:lichess_mobile/src/model/engine/oex_engine_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(kOexEnginesChannelName);

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      null,
    );
  });

  test('returns empty list on unsupported platforms without calling channel', () async {
    var called = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async {
        called = true;
        return null;
      },
    );

    final repo = OexEngineRepository(isSupported: false);
    final engines = await repo.getOexEngines();

    expect(engines, isEmpty);
    expect(called, isFalse);
  });

  test('parses valid OEX engines and skips malformed entries', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async {
        expect(call.method, 'listEngines');
        return [
          {
            'id': 'com.example.sf:libstockfish.so',
            'name': 'Stockfish OEX',
            'packageName': 'com.example.sf',
            'fileName': 'libstockfish.so',
            'versionCode': 42,
          },
          {'invalid': 'entry'},
        ];
      },
    );

    final repo = OexEngineRepository(isSupported: true);
    final engines = await repo.getOexEngines();

    expect(engines.length, 1);
    expect(engines.first.id, 'com.example.sf:libstockfish.so');
    expect(engines.first.name, 'Stockfish OEX');
    expect(engines.first.versionCode, 42);
    expect(engines.first.shortName, 'Stockfis…');
  });

  test('resolves executable path and working directory', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async {
        expect(call.method, 'resolveExecutable');
        expect(call.arguments, {
          'packageName': 'com.example.sf',
          'fileName': 'libstockfish.so',
        });
        return {
          'executablePath': '/data/app/com.example.sf/lib/arm64/libstockfish.so',
          'workingDirectory': '/data/user/0/org.lichess.mobileV2/files/oex/work/sf',
        };
      },
    );

    final repo = OexEngineRepository(isSupported: true);
    const engine = OexEngine(
      id: 'com.example.sf:libstockfish.so',
      name: 'Stockfish OEX',
      packageName: 'com.example.sf',
      fileName: 'libstockfish.so',
    );
    final resolved = await repo.resolveExecutable(engine);

    expect(
      resolved,
      const ResolvedOexExecutable(
        executablePath: '/data/app/com.example.sf/lib/arm64/libstockfish.so',
        workingDirectory: '/data/user/0/org.lichess.mobileV2/files/oex/work/sf',
      ),
    );
  });
}