import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';

final _epoch = DateTime.utc(2000);
final _monotonicTimeKey = Object();

/// A monotonic timestamp, like JS `performance.now()`: unlike [clock.now], it does not change when
/// the device time is changed, so the difference between two timestamps is the real time elapsed,
/// including the time the device was asleep.
///
/// When the zone overrides [clock] (in `fakeAsync` and widget tests), it follows that clock
/// instead, so that tests control the time elapsed.
Duration monotonicNow() => _now(_systemMonotonicNow);

/// A monotonic timestamp read from a [Stopwatch]: like [monotonicNow], it does not change when the
/// device time is changed, but whether it counts the time the device was asleep depends on the
/// platform. The Dart VM reads `CLOCK_MONOTONIC_RAW` on iOS, which counts it, and
/// `CLOCK_MONOTONIC` on Android, which does not.
///
/// When the zone overrides [clock] (in `fakeAsync` and widget tests), it follows that clock
/// instead, so that tests control the time elapsed.
Duration stopwatchNow() => _now(_stopwatch.call);

Duration _now(Duration Function() systemNow) {
  final override = Zone.current[_monotonicTimeKey] as Duration Function()?;
  if (override != null) return override();
  return identical(clock, const Clock()) ? systemNow() : clock.now().difference(_epoch);
}

/// Runs [body] with [monotonicNow] and [stopwatchNow] returning the time given by [now],
/// independently of [clock].
///
/// Lets a test change [clock], as the device time can change, without changing the monotonic time.
@visibleForTesting
T withMonotonicTime<T>(Duration Function() now, T Function() body) =>
    runZoned(body, zoneValues: {_monotonicTimeKey: now});

final Duration Function() _stopwatch = _stopwatchClock();

Duration Function() _stopwatchClock() {
  final stopwatch = Stopwatch()..start();
  return () => stopwatch.elapsed;
}

/// The system's monotonic clock that keeps counting while the device is asleep.
///
/// On iOS and macOS, that is the [Stopwatch]. On Android and Linux, where the [Stopwatch] does not
/// count that time, `CLOCK_BOOTTIME`. Falls back to the [Stopwatch] if that clock is not available.
final Duration Function() _systemMonotonicNow = _bootTimeClock() ?? _stopwatch;

Duration Function()? _bootTimeClock() {
  if (!Platform.isAndroid && !Platform.isLinux) return null;
  try {
    const clockBoottime = 7;
    // Allocated once and never freed: it lives as long as the app.
    final timespec = calloc<_Timespec>();
    Duration now() {
      if (_clockGettime(clockBoottime, timespec) != 0) {
        throw StateError('clock_gettime(CLOCK_BOOTTIME) failed');
      }
      final ts = timespec.ref;
      return Duration(seconds: ts.tvSec, microseconds: ts.tvNsec ~/ 1000);
    }

    // Checks once that the clock works, so that the app never switches clocks while running. A
    // native symbol that cannot be resolved throws here, on its first call.
    now();
    return now;
  } catch (e, st) {
    debugPrint('CLOCK_BOOTTIME unavailable, falling back to Stopwatch: $e\n$st');
    return null;
  }
}

/// `int clock_gettime(clockid_t clock_id, struct timespec *tp)`, from the C library.
///
/// The Dart runtime resolves it in the process, as it resolves `malloc` and `free` for
/// `package:ffi`. It never calls back into Dart, so it is a leaf call.
@Native<Int32 Function(Int32, Pointer<_Timespec>)>(symbol: 'clock_gettime', isLeaf: true)
external int _clockGettime(int clockId, Pointer<_Timespec> tp);

/// The C `struct timespec`: `time_t` and `long` are both the size of a C `long` on Android and
/// Linux.
final class _Timespec() extends Struct {
  @Long()
  external int tvSec;

  @Long()
  external int tvNsec;
}
