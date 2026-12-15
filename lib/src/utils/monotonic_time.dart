import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

final _stopwatch = Stopwatch()..start();
final _epoch = DateTime.utc(2000);
final _monotonicTimeKey = Object();

/// A monotonic timestamp, like JS `performance.now()`: unlike [clock.now], it does not change when
/// the device time is changed, so the difference between two timestamps is the real time elapsed.
///
/// When the zone overrides [clock] (in `fakeAsync` and widget tests), it follows that clock
/// instead, so that tests control the time elapsed.
Duration monotonicNow() {
  final override = Zone.current[_monotonicTimeKey] as Duration Function()?;
  if (override != null) return override();
  return identical(clock, const Clock()) ? _stopwatch.elapsed : clock.now().difference(_epoch);
}

/// Runs [body] with [monotonicNow] returning the time given by [now], independently of [clock].
///
/// Lets a test change [clock], as the device time can change, without changing the monotonic time.
@visibleForTesting
T withMonotonicTime<T>(Duration Function() now, T Function() body) =>
    runZoned(body, zoneValues: {_monotonicTimeKey: now});
