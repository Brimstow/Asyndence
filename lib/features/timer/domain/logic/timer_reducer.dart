import 'package:asyndence/core/constants/timer_defaults.dart';
import 'package:asyndence/features/timer/domain/entities/timer_state.dart';
import 'package:asyndence/features/timer/domain/enums/break_mode.dart';
import 'package:asyndence/features/timer/domain/enums/break_phase.dart';
import 'package:asyndence/features/timer/domain/enums/timer_event.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

/// Pure state machine: (TimerState, TimerEvent) -> TimerState.
///
/// No side effects. No I/O. Exhaustively handles all (state, event) pairs.
/// Unrecognized combinations return the current state unchanged.
TimerState timerReducer(TimerState state, TimerEvent event) =>
    switch (state.status) {
      TimerStatus.idle => _reduceIdle(state, event),
      TimerStatus.focusing => _reduceFocusing(state, event),
      TimerStatus.paused => _reducePaused(state, event),
      TimerStatus.windDown => _reduceWindDown(state, event),
      TimerStatus.breakTime => _reduceBreakTime(state, event),
      TimerStatus.breakPaused => _reduceBreakPaused(state, event),
      TimerStatus.rampUp => _reduceRampUp(state, event),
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
      TimerEvent.pause => state.copyWith(
          status: TimerStatus.paused,
          statusBeforePause: TimerStatus.focusing,
        ),
      TimerEvent.skip => _transitionToBreak(state),
      TimerEvent.tick => state.remainingSeconds <= 1
          ? _transitionToBreak(state)
          : state.copyWith(remainingSeconds: state.remainingSeconds - 1),
      TimerEvent.reset => _resetToIdle(state),
      _ => state,
    };

TimerState _reducePaused(TimerState state, TimerEvent event) => switch (event) {
      TimerEvent.resume => state.copyWith(
          status: state.statusBeforePause ?? TimerStatus.focusing,
          statusBeforePause: null,
        ),
      TimerEvent.skip => _transitionToBreak(state),
      TimerEvent.reset => _resetToIdle(state),
      _ => state,
    };

TimerState _reduceWindDown(TimerState state, TimerEvent event) =>
    switch (event) {
      TimerEvent.pause => state.copyWith(
          status: TimerStatus.paused,
          statusBeforePause: TimerStatus.windDown,
        ),
      TimerEvent.skip => _transitionToBreathing(state),
      TimerEvent.tick => state.remainingSeconds <= 1
          ? _transitionToBreathing(state)
          : state.copyWith(remainingSeconds: state.remainingSeconds - 1),
      TimerEvent.reset => _resetToIdle(state),
      _ => state,
    };

TimerState _reduceBreakTime(TimerState state, TimerEvent event) =>
    switch (state.breakPhase) {
      // Structured breathing phase — breathing notifier drives its own timer.
      BreakPhase.breathing => _reduceStructuredBreathing(state, event),
      // Free break — traditional countdown.
      BreakPhase.freeBreak || null => _reduceFreeBreak(state, event),
      // windDown and rampUp are handled by their own TimerStatus handlers.
      _ => state,
    };

TimerState _reduceStructuredBreathing(TimerState state, TimerEvent event) =>
    switch (event) {
      TimerEvent.pause => state.copyWith(
          status: TimerStatus.breakPaused,
          statusBeforePause: TimerStatus.breakTime,
        ),
      TimerEvent.skip => _transitionToRampUp(state),
      TimerEvent.phaseComplete => _transitionToRampUp(state),
      TimerEvent.reset => _resetToIdle(state),
      _ => state,
    };

TimerState _reduceFreeBreak(TimerState state, TimerEvent event) =>
    switch (event) {
      TimerEvent.pause => state.copyWith(status: TimerStatus.breakPaused),
      TimerEvent.skip => state.copyWith(
          status: TimerStatus.idle,
          remainingSeconds: state.focusDurationSeconds,
          completedSessions: state.completedSessions + 1,
        ),
      TimerEvent.tick => state.remainingSeconds <= 1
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
      TimerEvent.resume => state.copyWith(
          status: state.statusBeforePause ?? TimerStatus.breakTime,
          statusBeforePause: null,
        ),
      TimerEvent.skip => state.copyWith(
          status: TimerStatus.idle,
          remainingSeconds: state.focusDurationSeconds,
          completedSessions: state.completedSessions + 1,
        ),
      TimerEvent.reset => _resetToIdle(state),
      _ => state,
    };

TimerState _reduceRampUp(TimerState state, TimerEvent event) => switch (event) {
      TimerEvent.pause => state.copyWith(
          status: TimerStatus.paused,
          statusBeforePause: TimerStatus.rampUp,
        ),
      TimerEvent.skip => _transitionToFocus(state),
      TimerEvent.tick => state.remainingSeconds <= 1
          ? _transitionToFocus(state)
          : state.copyWith(remainingSeconds: state.remainingSeconds - 1),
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

// ---------------------------------------------------------------------------
// Transition helpers
// ---------------------------------------------------------------------------

/// Focus ended — transition to the appropriate break mode.
TimerState _transitionToBreak(TimerState state) {
  if (state.breakMode == BreakMode.structured && state.windDownSeconds > 0) {
    return state.copyWith(
      status: TimerStatus.windDown,
      remainingSeconds: state.windDownSeconds,
      breakPhase: BreakPhase.windDown,
    );
  }
  if (state.breakMode == BreakMode.structured) {
    // Wind-down is 0 seconds — skip directly to breathing.
    return _transitionToBreathing(state);
  }
  // Free break mode.
  return state.copyWith(
    status: TimerStatus.breakTime,
    remainingSeconds: state.breakDurationSeconds,
    breakPhase: BreakPhase.freeBreak,
  );
}

/// Wind-down complete — transition to structured breathing.
TimerState _transitionToBreathing(TimerState state) => state.copyWith(
      status: TimerStatus.breakTime,
      breakPhase: BreakPhase.breathing,
      remainingSeconds: 0, // breathing has its own timer
    );

/// Breathing complete — transition to ramp-up.
TimerState _transitionToRampUp(TimerState state) {
  if (state.rampUpSeconds > 0) {
    return state.copyWith(
      status: TimerStatus.rampUp,
      breakPhase: BreakPhase.rampUp,
      remainingSeconds: state.rampUpSeconds,
    );
  }
  // Ramp-up is 0 seconds — skip directly to focus.
  return _transitionToFocus(state);
}

/// Ramp-up complete — transition to next focus session.
TimerState _transitionToFocus(TimerState state) => state.copyWith(
      status: TimerStatus.focusing,
      remainingSeconds: state.focusDurationSeconds,
      breakPhase: null,
      completedSessions: state.completedSessions + 1,
    );

/// Nuclear reset: back to idle, sessions zeroed, phase durations restored.
TimerState _resetToIdle(TimerState state) => state.copyWith(
      status: TimerStatus.idle,
      remainingSeconds: state.focusDurationSeconds,
      completedSessions: 0,
      breakPhase: null,
      statusBeforePause: null,
      windDownSeconds: TimerDefaults.windDownSeconds,
      rampUpSeconds: TimerDefaults.rampUpSeconds,
    );
