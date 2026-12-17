import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:lichess_mobile/src/utils/monotonic_time.dart';

const _emergencyDelay = Duration(seconds: 20);
const _tickDelay = Duration(milliseconds: 100);

/// [nextEmergency] is a [ChessClock.now] timestamp.
typedef _EmergencyState = ({bool shouldTriggerEmergencyCallback, Duration? nextEmergency});

/// A chess clock.
///
/// Like the web client's clock, it never subtracts time in steps: the active side's time left is
/// always computed from its time when the clock started and the time elapsed since. Ticks only
/// publish that time to [whiteTime] and [blackTime], on the boundaries of the time shown, and check
/// whether the active side ran out of time.
///
/// Time is measured with [now], a monotonic clock, so a change to the device time does not affect
/// the clock.
class ChessClock({
  required Duration whiteTime,
  required Duration blackTime,

  /// The threshold at which the clock will call [onEmergency] if provided.
  final Duration? emergencyThreshold,

  /// Callback when the clock reaches zero.
  var VoidCallback? onFlag,

  /// Called when one clock timers reaches the emergency threshold.
  final void Function(Side activeSide)? onEmergency,

  /// The time source: [monotonicNow] keeps counting while the device is asleep, [stopwatchNow]
  /// stops on Android.
  final Duration Function() now = monotonicNow,
}) {
  this : _activeSide = Side.white;

  Timer? _timer;

  /// When the active side started counting down, after the start delay, as a [now] timestamp: it
  /// can be in the future.
  Duration? _lastStarted;

  /// The active side's time at [_lastStarted].
  Duration _timeAtStart = Duration.zero;
  _EmergencyState _whiteEmergencyState = (
    shouldTriggerEmergencyCallback: true,
    nextEmergency: null,
  );
  _EmergencyState _blackEmergencyState = (
    shouldTriggerEmergencyCallback: true,
    nextEmergency: null,
  );

  final ValueNotifier<Duration> _whiteTime = ValueNotifier(whiteTime);
  final ValueNotifier<Duration> _blackTime = ValueNotifier(blackTime);
  Side _activeSide;

  bool get isRunning {
    return _lastStarted != null;
  }

  /// Returns the current white time.
  ValueListenable<Duration> get whiteTime => _whiteTime;

  /// Returns the current black time.
  ValueListenable<Duration> get blackTime => _blackTime;

  /// Returns the current active time.
  ValueListenable<Duration> get activeTime => _activeTime;

  /// Returns the current active side.
  Side get activeSide => _activeSide;

  set _activeSideEmergencyState(_EmergencyState state) {
    if (_activeSide == Side.white) {
      _whiteEmergencyState = state;
    } else {
      _blackEmergencyState = state;
    }
  }

  _EmergencyState get _activeSideEmergencyState =>
      _activeSide == Side.white ? _whiteEmergencyState : _blackEmergencyState;

  /// Sets the time for either side.
  void setTimes({Duration? whiteTime, Duration? blackTime}) {
    if (whiteTime != null) {
      setTime(Side.white, whiteTime);
    }
    if (blackTime != null) {
      setTime(Side.black, blackTime);
    }
  }

  /// Sets the time for the given side.
  ///
  /// The time of a running side is its time left now: the time it ran so far is not subtracted
  /// from it again.
  void setTime(Side side, Duration time) {
    if (isRunning && side == _activeSide) {
      // Keep [_lastStarted], from which the think time is measured.
      _timeAtStart = time + _elapsed;
      _scheduleTick();
    }
    _notifierOf(side).value = time;
  }

  /// Increments the time for either side.
  void incTimes({Duration? whiteInc, Duration? blackInc}) {
    if (whiteInc != null) {
      incTime(Side.white, whiteInc);
    }
    if (blackInc != null) {
      incTime(Side.black, blackInc);
    }
  }

  /// Increments the time for the given side.
  void incTime(Side side, Duration increment) {
    if (isRunning && side == _activeSide) {
      _timeAtStart += increment;
      _scheduleTick();
    }
    _notifierOf(side).value += increment;
  }

  /// Starts the clock and switch to the given side.
  ///
  /// Trying to start an already running clock on the same side is a no-op.
  ///
  /// The [delay] parameter can be used to add a delay before the clock starts counting down. This
  /// is useful for lag compensation.
  ///
  /// Returns the think time of the active side before switching or `null` if the clock is not
  /// running.
  Duration? startSide(Side side, {Duration? delay}) {
    if (isRunning && _activeSide == side) {
      return _thinkTime;
    }
    final thinkTime = isRunning ? stop() : null;
    _activeSide = side;
    start(delay: delay);
    return thinkTime;
  }

  /// Starts the clock.
  ///
  /// The [delay] parameter can be used to add a delay before the clock starts counting down. This
  /// is useful for lag compensation.
  void start({Duration? delay}) {
    if (isRunning) stop();
    _lastStarted = now() + (delay ?? Duration.zero);
    _timeAtStart = _activeTime.value;
    _scheduleTick();
  }

  /// Pauses the clock.
  ///
  /// Returns the current think time for the active side.
  Duration stop() {
    _timer?.cancel();
    if (!isRunning) return Duration.zero;
    _activeTime.value = _timeLeft;
    final thinkTime = _thinkTime!;
    _lastStarted = null;
    return thinkTime;
  }

  void dispose() {
    _timer?.cancel();
    _whiteTime.dispose();
    _blackTime.dispose();
  }

  /// Returns the current think time for the active side, negative during the start delay.
  Duration? get _thinkTime {
    if (_lastStarted == null) {
      return null;
    }
    return now() - _lastStarted!;
  }

  /// The time the active side has run since [_lastStarted], zero during the start delay.
  Duration get _elapsed {
    final thinkTime = _thinkTime;
    return thinkTime == null || thinkTime.isNegative ? Duration.zero : thinkTime;
  }

  /// The active side's time left now.
  Duration get _timeLeft {
    final timeLeft = _timeAtStart - _elapsed;
    return timeLeft.isNegative ? Duration.zero : timeLeft;
  }

  ValueNotifier<Duration> _notifierOf(Side side) => side == Side.white ? _whiteTime : _blackTime;

  ValueNotifier<Duration> get _activeTime => _notifierOf(_activeSide);

  /// Schedules the next tick when the time shown changes: after the start delay, at the next
  /// [_tickDelay] boundary of the time left.
  void _scheduleTick() {
    _timer?.cancel();
    final untilStart = _lastStarted! - now();
    final sinceBoundary = Duration(
      microseconds: _timeLeft.inMicroseconds % _tickDelay.inMicroseconds,
    );
    final delay =
        (untilStart.isNegative ? Duration.zero : untilStart) +
        (sinceBoundary == Duration.zero ? _tickDelay : sinceBoundary);
    // Timers wait whole milliseconds, rounded down: round up, so that the tick does not come just
    // before the boundary, from where it would schedule zero-length timers until the boundary.
    _timer = Timer(Duration(milliseconds: (delay.inMicroseconds + 999) ~/ 1000), _tick);
  }

  void _tick() {
    _activeTime.value = _timeLeft;
    _checkEmergency();
    if (_activeTime.value == Duration.zero) {
      onFlag?.call();
    }
    // [onFlag] may have stopped the clock.
    if (isRunning) {
      _scheduleTick();
    }
  }

  void _checkEmergency() {
    final timeLeft = _activeTime.value;
    if (emergencyThreshold != null &&
        timeLeft <= emergencyThreshold! &&
        _activeSideEmergencyState.shouldTriggerEmergencyCallback &&
        (_activeSideEmergencyState.nextEmergency == null ||
            _activeSideEmergencyState.nextEmergency! < now())) {
      _activeSideEmergencyState = (
        shouldTriggerEmergencyCallback: false,
        nextEmergency: now() + _emergencyDelay,
      );
      onEmergency?.call(_activeSide);
    } else if (emergencyThreshold != null && timeLeft > emergencyThreshold! * 1.5) {
      _activeSideEmergencyState = (
        shouldTriggerEmergencyCallback: true,
        nextEmergency: _activeSideEmergencyState.nextEmergency,
      );
    }
  }
}
