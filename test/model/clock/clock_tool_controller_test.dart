import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/clock/clock_tool_controller.dart';
import 'package:lichess_mobile/src/model/clock/clock_tool_preferences.dart';
import 'package:lichess_mobile/src/model/common/time_increment.dart';
import 'package:lichess_mobile/src/service/sound_service.dart';

import '../../service/fake_sound_service.dart';

class FakeClockToolPreferences() extends ClockToolPreferences {
  @override
  ClockToolPrefs build() => ClockToolPrefs.defaults;

  @override
  Future<void> setTimeIncrement(TimeIncrement timeIncrement) async {
    await Future<void>.delayed(Duration.zero);
    state = state.copyWith(
      timeIncrement: timeIncrement,
      topTimeIncrement: timeIncrement,
      bottomTimeIncrement: timeIncrement,
    );
  }
}

void main() {
  ProviderContainer makeClockContainer() {
    final container = ProviderContainer(
      overrides: [
        soundServiceProvider.overrideWithValue(FakeSoundService()),
        clockToolPreferencesProvider.overrideWith(FakeClockToolPreferences.new),
      ],
    );
    final subscription = container.listen(clockToolControllerProvider, (_, _) {});
    addTearDown(subscription.close);
    addTearDown(container.dispose);
    return container;
  }

  test('flag when tapping after running out of time between two ticks', () {
    fakeAsync((async) {
      final container = makeClockContainer();
      final controller = container.read(clockToolControllerProvider.notifier);

      controller
        ..updateOptions(const TimeIncrement(1, 2))
        ..start(ClockSide.top);

      async.elapse(const Duration(milliseconds: 550));
      controller.onTap(ClockSide.bottom);
      expect(
        container.read(clockToolControllerProvider).bottomTime.value,
        const Duration(milliseconds: 2450),
      );

      async.elapse(const Duration(milliseconds: 100));
      controller.onTap(ClockSide.top);

      // bottom has 50 ms left after the last tick, then taps 80 ms later
      async.elapse(const Duration(milliseconds: 2480));
      expect(container.read(clockToolControllerProvider).flagged, isNull);
      controller.onTap(ClockSide.bottom);

      final state = container.read(clockToolControllerProvider);
      expect(state.flagged, ClockSide.bottom);
      expect(state.activeSide, ClockSide.bottom);
      expect(state.bottomMoves, 1);
      // no increment after running out of time
      expect(state.bottomTime.value, Duration.zero);
    });
  });

  test('flag when pausing after running out of time between two ticks', () {
    fakeAsync((async) {
      final container = makeClockContainer();
      final controller = container.read(clockToolControllerProvider.notifier);

      controller
        ..updateOptions(const TimeIncrement(1, 2))
        ..start(ClockSide.top);

      async.elapse(const Duration(milliseconds: 550));
      controller.onTap(ClockSide.bottom);
      async.elapse(const Duration(milliseconds: 100));
      controller.onTap(ClockSide.top);

      // bottom has 50 ms left after the last tick, then the clock is paused 80 ms later
      async.elapse(const Duration(milliseconds: 2480));
      controller.pause();

      final state = container.read(clockToolControllerProvider);
      expect(state.flagged, ClockSide.bottom);
      expect(state.paused, isFalse);
      expect(state.bottomTime.value, Duration.zero);
    });
  });

  test('no flag when moving or pausing during the delay with no main time left', () {
    fakeAsync((async) {
      final container = makeClockContainer();
      final controller = container.read(clockToolControllerProvider.notifier);

      controller
        ..updateOptions(const TimeIncrement(0, 5))
        ..updateClockType(ClockTimeControlType.simpleDelay)
        ..start(ClockSide.top);

      // zero start time: the clocks start ticking once each side has moved
      controller.onTap(ClockSide.bottom);
      controller.onTap(ClockSide.top);

      // bottom is in its 5 s delay, with no main time left
      async.elapse(const Duration(seconds: 2));
      controller.pause();
      expect(container.read(clockToolControllerProvider).flagged, isNull);
      expect(container.read(clockToolControllerProvider).paused, isTrue);

      controller.resume();
      async.elapse(const Duration(seconds: 1));
      controller.onTap(ClockSide.bottom);

      final state = container.read(clockToolControllerProvider);
      expect(state.flagged, isNull);
      expect(state.activeSide, ClockSide.top);
      expect(state.bottomMoves, 2);
    });
  });

  test('simple delay does not subtract main time during delay', () {
    fakeAsync((async) {
      final container = makeClockContainer();
      final controller = container.read(clockToolControllerProvider.notifier);

      controller
        ..updateOptions(const TimeIncrement(5, 2))
        ..updateClockType(ClockTimeControlType.simpleDelay)
        ..start(ClockSide.top);

      expect(
        container.read(clockToolControllerProvider).bottomTime.value,
        const Duration(seconds: 5),
      );

      async.elapse(const Duration(seconds: 2));
      expect(
        container.read(clockToolControllerProvider).bottomTime.value,
        const Duration(seconds: 5),
      );

      async.elapse(const Duration(milliseconds: 100));
      expect(
        container.read(clockToolControllerProvider).bottomTime.value,
        const Duration(milliseconds: 4900),
      );
    });
  });

  test('simple delay applies again after each move', () {
    fakeAsync((async) {
      final container = makeClockContainer();
      final controller = container.read(clockToolControllerProvider.notifier);

      controller
        ..updateOptions(const TimeIncrement(5, 2))
        ..updateClockType(ClockTimeControlType.simpleDelay)
        ..start(ClockSide.top);

      async.elapse(const Duration(seconds: 3));
      expect(
        container.read(clockToolControllerProvider).bottomTime.value,
        const Duration(seconds: 4),
      );

      controller.onTap(ClockSide.bottom);
      async.elapse(const Duration(seconds: 2));
      expect(container.read(clockToolControllerProvider).topTime.value, const Duration(seconds: 5));

      async.elapse(const Duration(milliseconds: 100));
      expect(
        container.read(clockToolControllerProvider).topTime.value,
        const Duration(milliseconds: 4900),
      );
    });
  });

  test('simple delay preserves remaining delay across pause and resume', () {
    fakeAsync((async) {
      final container = makeClockContainer();
      final controller = container.read(clockToolControllerProvider.notifier);

      controller
        ..updateOptions(const TimeIncrement(5, 2))
        ..updateClockType(ClockTimeControlType.simpleDelay)
        ..start(ClockSide.top);

      async.elapse(const Duration(seconds: 1));
      controller.pause();
      async.elapse(const Duration(seconds: 5));
      expect(
        container.read(clockToolControllerProvider).bottomTime.value,
        const Duration(seconds: 5),
      );

      controller.resume();
      async.elapse(const Duration(seconds: 1));
      expect(
        container.read(clockToolControllerProvider).bottomTime.value,
        const Duration(seconds: 5),
      );

      async.elapse(const Duration(milliseconds: 100));
      expect(
        container.read(clockToolControllerProvider).bottomTime.value,
        const Duration(milliseconds: 4900),
      );
    });
  });

  test('simple delay does not reapply expired delay across pause and resume', () {
    fakeAsync((async) {
      final container = makeClockContainer();
      final controller = container.read(clockToolControllerProvider.notifier);

      controller
        ..updateOptions(const TimeIncrement(5, 2))
        ..updateClockType(ClockTimeControlType.simpleDelay)
        ..start(ClockSide.top);

      async.elapse(const Duration(seconds: 3));
      expect(
        container.read(clockToolControllerProvider).bottomTime.value,
        const Duration(seconds: 4),
      );

      controller.pause();
      async.elapse(const Duration(seconds: 5));
      expect(
        container.read(clockToolControllerProvider).bottomTime.value,
        const Duration(seconds: 4),
      );

      controller.resume();
      async.elapse(const Duration(milliseconds: 100));
      expect(
        container.read(clockToolControllerProvider).bottomTime.value,
        const Duration(milliseconds: 3900),
      );
    });
  });

  test('bronstein delay restores only the time spent up to the delay', () {
    fakeAsync((async) {
      final container = makeClockContainer();
      final controller = container.read(clockToolControllerProvider.notifier);

      controller
        ..updateOptions(const TimeIncrement(5, 2))
        ..updateClockType(ClockTimeControlType.bronsteinDelay)
        ..start(ClockSide.top);

      async.elapse(const Duration(seconds: 1));
      expect(
        container.read(clockToolControllerProvider).bottomTime.value,
        const Duration(seconds: 4),
      );

      controller.onTap(ClockSide.bottom);
      expect(
        container.read(clockToolControllerProvider).bottomTime.value,
        const Duration(seconds: 5),
      );

      async.elapse(const Duration(seconds: 3));
      expect(container.read(clockToolControllerProvider).topTime.value, const Duration(seconds: 2));

      controller.onTap(ClockSide.top);
      expect(container.read(clockToolControllerProvider).topTime.value, const Duration(seconds: 4));
    });
  });

  test('bronstein delay does not increase time on repeated fast moves', () {
    fakeAsync((async) {
      final container = makeClockContainer();
      final controller = container.read(clockToolControllerProvider.notifier);

      controller
        ..updateOptions(const TimeIncrement(180, 2))
        ..updateClockType(ClockTimeControlType.bronsteinDelay)
        ..start(ClockSide.top);

      final initialTopTime = container.read(clockToolControllerProvider).topTime.value;
      final initialBottomTime = container.read(clockToolControllerProvider).bottomTime.value;

      for (int i = 0; i < 20; i++) {
        async.elapse(const Duration(milliseconds: 50));
        controller.onTap(container.read(clockToolControllerProvider).activeSide!);
      }

      expect(container.read(clockToolControllerProvider).topTime.value <= initialTopTime, true);
      expect(
        container.read(clockToolControllerProvider).bottomTime.value <= initialBottomTime,
        true,
      );
    });
  });
}
