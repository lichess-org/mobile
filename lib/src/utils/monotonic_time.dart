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
Duration monotonicNow() {
  final override = Zone.current[_monotonicTimeKey] as Duration Function()?;
  if (override != null) return override();
  return identical(clock, const Clock()) ? _systemMonotonicNow() : clock.now().difference(_epoch);
}

/// Runs [body] with [monotonicNow] returning the time given by [now], independently of [clock].
///
/// Lets a test change [clock], as the device time can change, without changing the monotonic time.
@visibleForTesting
T withMonotonicTime<T>(Duration Function() now, T Function() body) =>
    runZoned(body, zoneValues: {_monotonicTimeKey: now});

/// The system's monotonic clock that keeps counting while the device is asleep.
///
/// A [Stopwatch] does not count that time: the Dart VM reads `CLOCK_MONOTONIC` on Android and
/// Linux, and `CLOCK_MONOTONIC_RAW` on iOS and macOS. Falls back to a [Stopwatch] where no such
/// clock is available.
final Duration Function() _systemMonotonicNow = _awakeAndAsleepClock() ?? _stopwatchClock();

Duration Function() _stopwatchClock() {
  final stopwatch = Stopwatch()..start();
  return () => stopwatch.elapsed;
}

Duration Function()? _awakeAndAsleepClock() {
  try {
    final Duration Function()? now;
    if (Platform.isIOS || Platform.isMacOS) {
      // `CLOCK_MONOTONIC` counts sleep on Darwin, unlike `CLOCK_MONOTONIC_RAW`.
      const clockMonotonic = 6;
      now = () => Duration(microseconds: _clockGettimeNsecNp(clockMonotonic) ~/ 1000);
    } else if (Platform.isAndroid || Platform.isLinux) {
      const clockBoottime = 7;
      // Allocated once and never freed: it lives as long as the app.
      final timespec = calloc<_Timespec>();
      now = () {
        if (_clockGettime(clockBoottime, timespec) != 0) {
          throw StateError('clock_gettime(CLOCK_BOOTTIME) failed');
        }
        final ts = timespec.ref;
        return Duration(seconds: ts.tvSec, microseconds: ts.tvNsec ~/ 1000);
      };
    } else {
      now = null;
    }
    // Checks once that the clock works, so that the app never switches clocks while running. A
    // native symbol that cannot be resolved throws here, on its first call.
    now?.call();
    return now;
  } catch (e, st) {
    debugPrint('Monotonic clock unavailable, falling back to Stopwatch: $e\n$st');
    return null;
  }
}

// The Dart runtime resolves these C library functions in the process, as it resolves `malloc` and
// `free` for `package:ffi`. They never call back into Dart, so they are leaf calls.

/// `uint64_t clock_gettime_nsec_np(clockid_t clock_id)`, on iOS and macOS.
@Native<Uint64 Function(Int32)>(symbol: 'clock_gettime_nsec_np', isLeaf: true)
external int _clockGettimeNsecNp(int clockId);

/// `int clock_gettime(clockid_t clock_id, struct timespec *tp)`, on Android and Linux.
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
