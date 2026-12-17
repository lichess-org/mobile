import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/utils/monotonic_time.dart';

void main() {
  // Waits in real time, not in `fakeAsync`: it checks the system clock, which fake time replaces.
  test('follows the real time elapsed', () async {
    final start = monotonicNow();
    final stopwatchStart = stopwatchNow();
    final stopwatch = Stopwatch()..start();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final elapsed = monotonicNow() - start;
    expect(elapsed, greaterThanOrEqualTo(const Duration(milliseconds: 100)));
    // Up to the time the Stopwatch measured, give or take its own reading.
    expect(elapsed, lessThanOrEqualTo(stopwatch.elapsed + const Duration(milliseconds: 5)));
    final stopwatchElapsed = stopwatchNow() - stopwatchStart;
    expect(stopwatchElapsed, greaterThanOrEqualTo(const Duration(milliseconds: 100)));
    expect(
      stopwatchElapsed,
      lessThanOrEqualTo(stopwatch.elapsed + const Duration(milliseconds: 5)),
    );
  });

  test('follows the fake clock', () {
    fakeAsync((async) {
      final start = monotonicNow();
      final stopwatchStart = stopwatchNow();
      async.elapse(const Duration(seconds: 3));
      expect(monotonicNow() - start, const Duration(seconds: 3));
      expect(stopwatchNow() - stopwatchStart, const Duration(seconds: 3));
    });
  });

  test('follows the time given to withMonotonicTime, not the clock', () {
    var now = const Duration(seconds: 10);
    withMonotonicTime(() => now, () {
      withClock(Clock.fixed(DateTime(2030)), () {
        expect(monotonicNow(), const Duration(seconds: 10));
        now += const Duration(seconds: 1);
        expect(monotonicNow(), const Duration(seconds: 11));
        expect(stopwatchNow(), const Duration(seconds: 11));
      });
    });
  });
}
