import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/timer/domain/entities/timer_state.dart';
import 'package:asyndence/features/timer/domain/enums/break_mode.dart';
import 'package:asyndence/features/timer/domain/enums/break_phase.dart';
import 'package:asyndence/features/timer/domain/enums/timer_event.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';
import 'package:asyndence/features/timer/domain/logic/timer_reducer.dart';

void main() {
  late TimerState initial;

  setUp(() {
    // Default to free break mode for backward-compatible tests.
    initial = TimerState.initial(
      focusMinutes: 90,
      breakMinutes: 20,
      breakMode: BreakMode.free,
    );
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

  group('breakTime state (free break)', () {
    late TimerState breakTime;

    setUp(() {
      breakTime = initial.copyWith(
        status: TimerStatus.breakTime,
        remainingSeconds: 1200,
        completedSessions: 0,
        breakPhase: BreakPhase.freeBreak,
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
    test('idle -> focus -> break -> completed (free break full session)', () {
      var state = TimerState.initial(
        focusMinutes: 1,
        breakMinutes: 1,
        breakMode: BreakMode.free,
      );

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

    test('multiple sessions accumulate (free break)', () {
      var state = TimerState.initial(
        focusMinutes: 1,
        breakMinutes: 1,
        breakMode: BreakMode.free,
      );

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

  // ---------------------------------------------------------------------------
  // D9: Structured break flow tests
  // ---------------------------------------------------------------------------

  group('structured break — focus to wind-down transition', () {
    late TimerState structured;

    setUp(() {
      structured = TimerState.initial(
        focusMinutes: 90,
        breakMinutes: 20,
        breakMode: BreakMode.structured,
        windDownSeconds: 120,
        rampUpSeconds: 60,
      );
    });

    test('focus tick at 1 → windDown (not breakTime)', () {
      final focusing = structured.copyWith(
        status: TimerStatus.focusing,
        remainingSeconds: 1,
      );
      final result = timerReducer(focusing, TimerEvent.tick);
      expect(result.status, TimerStatus.windDown);
      expect(result.remainingSeconds, 120);
      expect(result.breakPhase, BreakPhase.windDown);
    });

    test('focus skip → windDown', () {
      final focusing = structured.copyWith(
        status: TimerStatus.focusing,
        remainingSeconds: 3000,
      );
      final result = timerReducer(focusing, TimerEvent.skip);
      expect(result.status, TimerStatus.windDown);
      expect(result.remainingSeconds, 120);
    });

    test('focus tick with windDownSeconds=0 → breathing directly', () {
      final noWindDown = structured.copyWith(windDownSeconds: 0);
      final focusing = noWindDown.copyWith(
        status: TimerStatus.focusing,
        remainingSeconds: 1,
      );
      final result = timerReducer(focusing, TimerEvent.tick);
      expect(result.status, TimerStatus.breakTime);
      expect(result.breakPhase, BreakPhase.breathing);
    });
  });

  group('structured break — wind-down phase', () {
    late TimerState windDown;

    setUp(() {
      windDown = TimerState.initial(
        focusMinutes: 90,
        breakMinutes: 20,
        breakMode: BreakMode.structured,
        windDownSeconds: 120,
        rampUpSeconds: 60,
      ).copyWith(
        status: TimerStatus.windDown,
        remainingSeconds: 120,
        breakPhase: BreakPhase.windDown,
      );
    });

    test('tick decrements remainingSeconds', () {
      final result = timerReducer(windDown, TimerEvent.tick);
      expect(result.remainingSeconds, 119);
      expect(result.status, TimerStatus.windDown);
    });

    test('tick at 1 → breathing phase', () {
      final atOne = windDown.copyWith(remainingSeconds: 1);
      final result = timerReducer(atOne, TimerEvent.tick);
      expect(result.status, TimerStatus.breakTime);
      expect(result.breakPhase, BreakPhase.breathing);
      expect(result.remainingSeconds, 0);
    });

    test('skip → breathing phase', () {
      final result = timerReducer(windDown, TimerEvent.skip);
      expect(result.status, TimerStatus.breakTime);
      expect(result.breakPhase, BreakPhase.breathing);
    });

    test('pause → paused with statusBeforePause', () {
      final result = timerReducer(windDown, TimerEvent.pause);
      expect(result.status, TimerStatus.paused);
      expect(result.statusBeforePause, TimerStatus.windDown);
    });

    test('reset → idle', () {
      final result = timerReducer(windDown, TimerEvent.reset);
      expect(result.status, TimerStatus.idle);
      expect(result.breakPhase, isNull);
    });
  });

  group('structured break — breathing phase', () {
    late TimerState breathing;

    setUp(() {
      breathing = TimerState.initial(
        focusMinutes: 90,
        breakMinutes: 20,
        breakMode: BreakMode.structured,
        windDownSeconds: 120,
        rampUpSeconds: 60,
      ).copyWith(
        status: TimerStatus.breakTime,
        breakPhase: BreakPhase.breathing,
        remainingSeconds: 0,
      );
    });

    test('tick is no-op (breathing has its own timer)', () {
      final result = timerReducer(breathing, TimerEvent.tick);
      expect(result, breathing);
    });

    test('phaseComplete → rampUp', () {
      final result = timerReducer(breathing, TimerEvent.phaseComplete);
      expect(result.status, TimerStatus.rampUp);
      expect(result.breakPhase, BreakPhase.rampUp);
      expect(result.remainingSeconds, 60);
    });

    test('skip → rampUp', () {
      final result = timerReducer(breathing, TimerEvent.skip);
      expect(result.status, TimerStatus.rampUp);
      expect(result.remainingSeconds, 60);
    });

    test('phaseComplete with rampUpSeconds=0 → focusing', () {
      final noRampUp = breathing.copyWith(rampUpSeconds: 0);
      final result = timerReducer(noRampUp, TimerEvent.phaseComplete);
      expect(result.status, TimerStatus.focusing);
      expect(result.completedSessions, 1);
    });

    test('pause → breakPaused', () {
      final result = timerReducer(breathing, TimerEvent.pause);
      expect(result.status, TimerStatus.breakPaused);
      expect(result.statusBeforePause, TimerStatus.breakTime);
    });

    test('reset → idle with breakPhase cleared', () {
      final result = timerReducer(breathing, TimerEvent.reset);
      expect(result.status, TimerStatus.idle);
      expect(result.breakPhase, isNull);
    });
  });

  group('structured break — ramp-up phase', () {
    late TimerState rampUp;

    setUp(() {
      rampUp = TimerState.initial(
        focusMinutes: 90,
        breakMinutes: 20,
        breakMode: BreakMode.structured,
        windDownSeconds: 120,
        rampUpSeconds: 60,
      ).copyWith(
        status: TimerStatus.rampUp,
        breakPhase: BreakPhase.rampUp,
        remainingSeconds: 60,
      );
    });

    test('tick decrements remainingSeconds', () {
      final result = timerReducer(rampUp, TimerEvent.tick);
      expect(result.remainingSeconds, 59);
      expect(result.status, TimerStatus.rampUp);
    });

    test('tick at 1 → focusing with session incremented', () {
      final atOne = rampUp.copyWith(remainingSeconds: 1);
      final result = timerReducer(atOne, TimerEvent.tick);
      expect(result.status, TimerStatus.focusing);
      expect(result.remainingSeconds, 90 * 60);
      expect(result.completedSessions, 1);
      expect(result.breakPhase, isNull);
    });

    test('skip → focusing with session incremented', () {
      final result = timerReducer(rampUp, TimerEvent.skip);
      expect(result.status, TimerStatus.focusing);
      expect(result.completedSessions, 1);
    });

    test('pause → paused with statusBeforePause', () {
      final result = timerReducer(rampUp, TimerEvent.pause);
      expect(result.status, TimerStatus.paused);
      expect(result.statusBeforePause, TimerStatus.rampUp);
    });

    test('reset → idle', () {
      final result = timerReducer(rampUp, TimerEvent.reset);
      expect(result.status, TimerStatus.idle);
      expect(result.breakPhase, isNull);
    });
  });

  group('structured break — pause/resume with statusBeforePause', () {
    test('resume from paused after windDown → windDown', () {
      final pausedAfterWindDown = TimerState.initial(
        focusMinutes: 90,
        breakMinutes: 20,
        breakMode: BreakMode.structured,
        windDownSeconds: 120,
        rampUpSeconds: 60,
      ).copyWith(
        status: TimerStatus.paused,
        statusBeforePause: TimerStatus.windDown,
        remainingSeconds: 60,
      );
      final result = timerReducer(pausedAfterWindDown, TimerEvent.resume);
      expect(result.status, TimerStatus.windDown);
      expect(result.statusBeforePause, isNull);
    });

    test('resume from paused after rampUp → rampUp', () {
      final pausedAfterRampUp = TimerState.initial(
        focusMinutes: 90,
        breakMinutes: 20,
        breakMode: BreakMode.structured,
        windDownSeconds: 120,
        rampUpSeconds: 60,
      ).copyWith(
        status: TimerStatus.paused,
        statusBeforePause: TimerStatus.rampUp,
        remainingSeconds: 30,
      );
      final result = timerReducer(pausedAfterRampUp, TimerEvent.resume);
      expect(result.status, TimerStatus.rampUp);
      expect(result.statusBeforePause, isNull);
    });

    test('resume from breakPaused during breathing → breakTime', () {
      final breakPausedBreathing = TimerState.initial(
        focusMinutes: 90,
        breakMinutes: 20,
        breakMode: BreakMode.structured,
        windDownSeconds: 120,
        rampUpSeconds: 60,
      ).copyWith(
        status: TimerStatus.breakPaused,
        statusBeforePause: TimerStatus.breakTime,
        breakPhase: BreakPhase.breathing,
        remainingSeconds: 0,
      );
      final result = timerReducer(breakPausedBreathing, TimerEvent.resume);
      expect(result.status, TimerStatus.breakTime);
      expect(result.breakPhase, BreakPhase.breathing);
      expect(result.statusBeforePause, isNull);
    });

    test('resume from paused without statusBeforePause defaults to focusing',
        () {
      final pausedNoBefore = TimerState.initial(
        focusMinutes: 90,
        breakMinutes: 20,
        breakMode: BreakMode.free,
      ).copyWith(
        status: TimerStatus.paused,
        remainingSeconds: 3000,
      );
      final result = timerReducer(pausedNoBefore, TimerEvent.resume);
      expect(result.status, TimerStatus.focusing);
    });
  });

  group('structured break — full structured cycle', () {
    test('focus → windDown → breathing → rampUp → focusing', () {
      var state = TimerState.initial(
        focusMinutes: 1,
        breakMinutes: 1,
        breakMode: BreakMode.structured,
        windDownSeconds: 10,
        rampUpSeconds: 5,
      );

      // Start focusing
      state = timerReducer(state, TimerEvent.start);
      expect(state.status, TimerStatus.focusing);

      // Skip focus → windDown
      state = timerReducer(state, TimerEvent.skip);
      expect(state.status, TimerStatus.windDown);
      expect(state.remainingSeconds, 10);

      // Skip windDown → breathing
      state = timerReducer(state, TimerEvent.skip);
      expect(state.status, TimerStatus.breakTime);
      expect(state.breakPhase, BreakPhase.breathing);

      // phaseComplete → rampUp
      state = timerReducer(state, TimerEvent.phaseComplete);
      expect(state.status, TimerStatus.rampUp);
      expect(state.remainingSeconds, 5);

      // Skip rampUp → focusing
      state = timerReducer(state, TimerEvent.skip);
      expect(state.status, TimerStatus.focusing);
      expect(state.completedSessions, 1);
    });

    test('free break mode — focus → breakTime directly (no windDown)', () {
      var state = TimerState.initial(
        focusMinutes: 1,
        breakMinutes: 1,
        breakMode: BreakMode.free,
      );

      state = timerReducer(state, TimerEvent.start);
      state = timerReducer(state, TimerEvent.skip);
      expect(state.status, TimerStatus.breakTime);
      expect(state.breakPhase, BreakPhase.freeBreak);
    });
  });
}
