import 'package:pulse/features/timer/domain/entities/timer_state.dart';
import 'package:pulse/features/timer/domain/enums/timer_event.dart';
import 'package:pulse/features/timer/domain/enums/timer_status.dart';

/// Pure state machine: (TimerState, TimerEvent) -> TimerState.
///
/// No side effects. No I/O. Exhaustively handles all (state, event) pairs.
/// Unrecognized combinations return the current state unchanged.
TimerState timerReducer(TimerState state, TimerEvent event) =>
    switch (state.status) {
      TimerStatus.idle => _reduceIdle(state, event),
      TimerStatus.focusing => _reduceFocusing(state, event),
      TimerStatus.paused => _reducePaused(state, event),
      TimerStatus.breakTime => _reduceBreakTime(state, event),
      TimerStatus.breakPaused => _reduceBreakPaused(state, event),
      TimerStatus.completed => _reduceCompleted(state, event),
    };

TimerState _reduceIdle(TimerState state, TimerEvent event) => switch (event) {
  TimerEvent.start => state.copyWith(
    status: TimerStatus.focusing,
    remainingSeconds: state.focusDurationSeconds,
  ),
  _ => state,
};

TimerState _reduceFocusing(TimerState state, TimerEvent event) =>
    switch (event) {
      TimerEvent.pause => state.copyWith(status: TimerStatus.paused),
      TimerEvent.skip => state.copyWith(
        status: TimerStatus.breakTime,
        remainingSeconds: state.breakDurationSeconds,
      ),
      TimerEvent.tick =>
        state.remainingSeconds <= 1
            ? state.copyWith(
                status: TimerStatus.breakTime,
                remainingSeconds: state.breakDurationSeconds,
              )
            : state.copyWith(remainingSeconds: state.remainingSeconds - 1),
      TimerEvent.reset => _resetToIdle(state),
      _ => state,
    };

TimerState _reducePaused(TimerState state, TimerEvent event) => switch (event) {
  TimerEvent.resume => state.copyWith(status: TimerStatus.focusing),
  TimerEvent.skip => state.copyWith(
    status: TimerStatus.breakTime,
    remainingSeconds: state.breakDurationSeconds,
  ),
  TimerEvent.reset => _resetToIdle(state),
  _ => state,
};

TimerState _reduceBreakTime(TimerState state, TimerEvent event) =>
    switch (event) {
      TimerEvent.pause => state.copyWith(status: TimerStatus.breakPaused),
      TimerEvent.skip => state.copyWith(
        status: TimerStatus.idle,
        remainingSeconds: state.focusDurationSeconds,
        completedSessions: state.completedSessions + 1,
      ),
      TimerEvent.tick =>
        state.remainingSeconds <= 1
            ? state.copyWith(
                status: TimerStatus.completed,
                remainingSeconds: 0,
                completedSessions: state.completedSessions + 1,
              )
            : state.copyWith(remainingSeconds: state.remainingSeconds - 1),
      TimerEvent.reset => _resetToIdle(state),
      _ => state,
    };

TimerState _reduceBreakPaused(TimerState state, TimerEvent event) =>
    switch (event) {
      TimerEvent.resume => state.copyWith(status: TimerStatus.breakTime),
      TimerEvent.skip => state.copyWith(
        status: TimerStatus.idle,
        remainingSeconds: state.focusDurationSeconds,
        completedSessions: state.completedSessions + 1,
      ),
      TimerEvent.reset => _resetToIdle(state),
      _ => state,
    };

TimerState _reduceCompleted(TimerState state, TimerEvent event) =>
    switch (event) {
      TimerEvent.start => state.copyWith(
        status: TimerStatus.focusing,
        remainingSeconds: state.focusDurationSeconds,
      ),
      TimerEvent.reset => _resetToIdle(state),
      _ => state,
    };

/// Nuclear reset: back to idle, sessions zeroed.
TimerState _resetToIdle(TimerState state) => state.copyWith(
  status: TimerStatus.idle,
  remainingSeconds: state.focusDurationSeconds,
  completedSessions: 0,
);
