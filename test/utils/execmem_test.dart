import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/utils/execmem.dart';

void main() {
  void reset() {
    ExecmemRestriction.resetCache();
    ExecmemRestriction.debugReadFile = null;
    ExecmemRestriction.debugProbeExecmem = null;
  }

  setUp(reset);
  tearDown(reset);

  String? Function(String) grapheneOsFlags(String value) {
    return (path) => path.endsWith('/grapheneos_flags') ? value : null;
  }

  test('detects the DENY_EXECMEM bit', () {
    ExecmemRestriction.debugReadFile = grapheneOsFlags('1');

    expect(ExecmemRestriction.isRestricted, isTrue);
  });

  test('allows execution when only other flags are set', () {
    ExecmemRestriction.debugReadFile = grapheneOsFlags('100');

    expect(ExecmemRestriction.isRestricted, isFalse);
  });

  test('parses combined flags', () {
    ExecmemRestriction.debugReadFile = grapheneOsFlags('101');

    expect(ExecmemRestriction.isRestricted, isTrue);
  });

  test('falls back to the legacy attribute', () {
    ExecmemRestriction.debugReadFile = (path) => path.endsWith('/selinux_flags') ? '1' : null;

    expect(ExecmemRestriction.isRestricted, isTrue);
  });

  test('prefers the current attribute over the legacy one', () {
    ExecmemRestriction.debugReadFile = (path) {
      if (path.endsWith('/grapheneos_flags')) return '0';
      if (path.endsWith('/selinux_flags')) return '1';
      return null;
    };

    expect(ExecmemRestriction.isRestricted, isFalse);
  });

  test('probes when neither attribute exists', () {
    ExecmemRestriction.debugReadFile = (_) => null;
    ExecmemRestriction.debugProbeExecmem = () => true;

    expect(ExecmemRestriction.isRestricted, isTrue);
  });

  test('probes when attributes cannot be parsed', () {
    ExecmemRestriction.debugReadFile = grapheneOsFlags('not-hex');
    ExecmemRestriction.debugProbeExecmem = () => false;

    expect(ExecmemRestriction.isRestricted, isFalse);
  });

  test('caches the result until the cache is reset', () {
    var reads = 0;
    ExecmemRestriction.debugReadFile = (path) {
      reads++;
      return path.endsWith('/grapheneos_flags') ? '0' : null;
    };

    expect(ExecmemRestriction.isRestricted, isFalse);
    expect(ExecmemRestriction.isRestricted, isFalse);
    expect(reads, 1);

    ExecmemRestriction.resetCache();
    expect(ExecmemRestriction.isRestricted, isFalse);
    expect(reads, 2);
  });
}
