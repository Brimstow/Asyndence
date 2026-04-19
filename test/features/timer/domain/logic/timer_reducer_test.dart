import 'package:flutter_test/flutter_test.dart';

import 'package:pulse/features/timer/domain/entities/timer_state.dart';
import 'package:pulse/features/timer/domain/enums/timer_event.dart';
import 'package:pulse/features/timer/domain/enums/timer_status.dart';
import 'package:pulse/features/timer/domain/logic/timer_reducer.dart';

void main() {
  late TimerState initial;

  setUp(() {
    initial = TimerState.initial(focusMinutes: 90, breakMinutes: 20);
  });

  group('idle state', () {
    test('start -> focusing with full focus duration', () {
      final result = timerReducer(initial, TimerEvent.start);
      expect(result.status, TimerStatus.focusing);
      expect(result.remainingSeconds, 90 * 60);
    });

    test('pause in idle -> no change', () {
      final result = timerReducer(initial, TimerEvent.pause);
      expect(result, initial);
    });

    test('resume in idle -> no change', () {
      final result = timerReducer(initial, TimerEvent.resume);
      expect(result, initial);
    });

    test('tick in idle -> no change', () {
      final result = timerReducer(initial, TimerEvent.tick);
      expect(result, initial);
    });

    test('skip in idle -> no change', () {
      final result = timerReducer(initial, TimerEvent.skip);
      expect(result, initial);
    });

    test('reset in idle -> no change (already idle)', () {
      final result = timerReducer(initial, TimerEvent.reset);
      expect(result.status, TimerStatus.idle);
      expect(result.completedSessions, 0);
    });
  });

  group('focusing state', () {
    late TimerState focusing;

    setUp(() {
      focusing = initial.copyWith(
        status: TimerStatus.focusing,
        remainingSeconds: 5400,
      );
    });

    test('tick decrements remainingSeconds by 1', () {
      final result = timerReducer(focusing, TimerEvent.tick);
      expect(result.remainingSeconds, 5399);
      expect(result.status, TimerStatus.focusing);
    });

    test('tick at 1 second transitions to breakTime', () {
      final atOne = focusing.copyWith(remainingSeconds: 1);
      final result = timerReducer(atOne, TimerEvent.tick);
      expect(result.status, TimerStatus.breakTime);
      expect(result.remainingSeconds, 20 * 60);
    });

    test('tick at 0 seconds transitions to breakTime', () {
      final atZero = focusing.copyWith(remainingSeconds: 0);
      final result = timerReducer(atZero, TimerEvent.tick);
      expect(result.status, TimerStatus.breakTime);
      expect(result.remainingSeconds, 20 * 60);
    });

    test('pause -> paused', () {
      final result = timerReducer(focusing, TimerEvent.pause);
      expect(result.status, TimerStatus.paused);
      expect(result.remainingSeconds, focusing.remainingSeconds);
    });

    test('skip -> breakTime with full break duration', () {
      final result = timerReducer(focusing, TimerEvent.skip);
      expect(result.status, TimerStatus.breakTime);
      expect(result.remainingSeconds, 20 * 60);
    });

    test('reset -> idle with sessions zeroed', () {
      final withSessions = focusing.copyWith(completedSessions: 3);
      final result = timerReducer(withSessions, TimerEvent.reset);
      expect(result.status, TimerStatus.idle);
      expect(result.completedSessions, 0);
      expect(result.remainingSeconds, 90 * 60);
    });

    test('start in focusing -> no change', () {
      final result = timerReducer(focusing, TimerEvent.start);
      expect(result, focusing);
    });

    test('resume in focusing -> no change', () {
      final result = timerReducer(focusing, TimerEvent.resume);
      expect(result, focusing);
    });
  });

  group('paused state', () {
    late TimerState paused;

    setUp(() {
      paused = initial.copyWith(
        status: TimerStatus.paused,
        remainingSeconds: 3000,
      );
    });

    test('resume -> focusing', () {
      final result = timerReducer(paused, TimerEvent.resume);
      expect(result.status, TimerStatus.focusing);
      expect(result.remainingSeconds, 3000);
    });

    test('skip -> breakTime', () {
      final result = timerReducer(paused, TimerEvent.skip);
      expect(result.status, TimerStatus.breakTime);
      expect(result.remainingSeconds, 20 * 60);
    });

    test('reset -> idle', () {
      final result = timerReducer(paused, TimerEvent.reset);
      expect(result.status, TimerStatus.idle);
    });

    test('tick in paused -> no change', () {
      final result = timerReducer(paused, TimerEvent.tick);
      expect(result, paused);
    });

    test('pause in paused -> no change', () {
      final result = timerReducer(paused, TimerEvent.pause);
      expect(result, paused);
    });
  });

  group('breakTime state', () {
    late TimerState breakTime;

    setUp(() {
      breakTime = initial.copyWith(
        status: TimerStatus.breakTime,
        remainingSeconds: 1200,
        completedSessions: 0,
      );
    });

    test('tick decrements remainingSeconds by 1', () {
      final result = timerReducer(breakTime, TimerEvent.tick);
      expect(result.remainingSeconds, 1199);
      expect(result.status, TimerStatus.breakTime);
    });

    test('tick at 1 second -> completed with session incremented', () {
      final atOne = breakTime.copyWith(remainingSeconds: 1);
      final result = timerReducer(atOne, TimerEvent.tick);
      expect(result.status, TimerStatus.completed);
      expect(result.remainingSeconds, 0);
      expect(result.completedSessions, 1);
    });

    test('pause -> breakPaused', () {
      final result = timerReducer(breakTime, TimerEvent.pause);
      expect(result.status, TimerStatus.breakPaused);
    });

    test('skip -> idle with session incremented', () {
      final result = timerReducer(breakTime, TimerEvent.skip);
      expect(result.status, TimerStatus.idle);
      expect(result.completedSessions, 1);
      expect(result.remainingSeconds, 90 * 60);
    });

    test('reset -> idle with sessions zeroed', () {
      final withSessions = breakTime.copyWith(completedSessions: 2);
      final result = timerReducer(withSessions, TimerEvent.reset);
      expect(result.status, TimerStatus.idle);
      expect(result.completedSessions, 0);
    });

    test('start in breakTime -> no change', () {
      final result = timerReducer(breakTime, TimerEvent.start);
      expect(result, breakTime);
    });
  });

  group('breakPaused state', () {
    late TimerState breakPaused;

    setUp(() {
      breakPaused = initial.copyWith(
        status: TimerStatus.breakPaused,
        remainingSeconds: 600,
      );
    });

    test('resume -> breakTime', () {
      final result = timerReducer(breakPaused, TimerEvent.resume);
      expect(result.status, TimerStatus.breakTime);
      expect(result.remainingSeconds, 600);
    });

    test('skip -> idle with session incremented', () {
      final result = timerReducer(breakPaused, TimerEvent.skip);
      expect(result.status, TimerStatus.idle);
      expect(result.completedSessions, 1);
    });

    test('reset -> idle', () {
      final result = timerReducer(breakPaused, TimerEvent.reset);
      expect(result.status, TimerStatus.idle);
      expect(result.completedSessions, 0);
    });

    test('tick in breakPaused -> no change', () {
      final result = timerReducer(breakPaused, TimerEvent.tick);
      expect(result, breakPaused);
    });
  });

  group('completed state', () {
    late TimerState completed;

    setUp(() {
      completed = initial.copyWith(
        status: TimerStatus.completed,
        remainingSeconds: 0,
        completedSessions: 1,
      );
    });

    test('start -> focusing with full focus duration', () {
      final result = timerReducer(completed, TimerEvent.start);
      expect(result.status, TimerStatus.focusing);
      expect(result.remainingSeconds, 90 * 60);
    });

    test('reset -> idle with sessions zeroed', () {
      final result = timerReducer(completed, TimerEvent.reset);
      expect(result.status, TimerStatus.idle);
      expect(result.completedSessions, 0);
    });

    test('pause in completed -> no change', () {
      final result = timerReducer(completed, TimerEvent.pause);
      expect(result, completed);
    });

    test('tick in completed -> no change', () {
      final result = timerReducer(completed, TimerEvent.tick);
      expect(result, completed);
    });
  });

  group('full cycle', () {
    test('idle -> focus -> break -> completed (full session)', () {
      var state = TimerState.initial(focusMinutes: 1, breakMinutes: 1);

      // Start
      state = timerReducer(state, TimerEvent.start);
      expect(state.status, TimerStatus.focusing);
      expect(state.remainingSeconds, 60);

      // Tick down focus to 1
      for (var i = 0; i < 59; i++) {
        state = timerReducer(state, TimerEvent.tick);
      }
      expect(state.remainingSeconds, 1);
      expect(state.status, TimerStatus.focusing);

      // Final tick transitions to break
      state = timerReducer(state, TimerEvent.tick);
      expect(state.status, TimerStatus.breakTime);
      expect(state.remainingSeconds, 60);

      // Tick down break to 1
      for (var i = 0; i < 59; i++) {
        state = timerReducer(state, TimerEvent.tick);
      }
      expect(state.remainingSeconds, 1);

      // Final tick transitions to completed
      state = timerReducer(state, TimerEvent.tick);
      expect(state.status, TimerStatus.completed);
      expect(state.completedSessions, 1);
      expect(state.remainingSeconds, 0);
    });

    test('multiple sessions accumulate', () {
      var state = TimerState.initial(focusMinutes: 1, breakMinutes: 1);

      // Complete first session via skip
      state = timerReducer(state, TimerEvent.start);
      state = timerReducer(state, TimerEvent.skip); // skip focus -> break
      state = timerReducer(state, TimerEvent.skip); // skip break -> idle
      expect(state.completedSessions, 1);
      expect(state.status, TimerStatus.idle);

      // Start second session
      state = timerReducer(state, TimerEvent.start);
      state = timerReducer(state, TimerEvent.skip);
      state = timerReducer(state, TimerEvent.skip);
      expect(state.completedSessions, 2);
    });
  });
}
