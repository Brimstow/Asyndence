import 'package:asyndence/features/breathing/domain/entities/breathing_phase.dart';
import 'package:asyndence/features/breathing/domain/entities/breathing_state.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_event.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_phase_type.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';

/// Pure state machine: (BreathingState, BreathingEvent) -> BreathingState.
///
/// No side effects. No I/O. Exhaustively handles all (state, event) pairs.
/// Unrecognized combinations return the current state unchanged.
/// Zero-duration phases are automatically skipped.
BreathingState breathingReducer(BreathingState state, BreathingEvent event) =>
    switch (state.status) {
      BreathingStatus.idle => _reduceIdle(state, event),
      BreathingStatus.inhaling => _reduceActive(state, event),
      BreathingStatus.holdingFull => _reduceActive(state, event),
      BreathingStatus.exhaling => _reduceActive(state, event),
      BreathingStatus.holdingEmpty => _reduceActive(state, event),
      BreathingStatus.paused => _reducePaused(state, event),
      BreathingStatus.completed => _reduceCompleted(state, event),
    };

BreathingState _reduceIdle(BreathingState state, BreathingEvent event) =>
    switch (event) {
      BreathingEvent.start => _startExercise(state),
      _ => state,
    };

BreathingState _reduceActive(BreathingState state, BreathingEvent event) =>
    switch (event) {
      BreathingEvent.tick => _handleTick(state),
      BreathingEvent.pause => state.copyWith(
          status: BreathingStatus.paused,
          statusBeforePause: state.status,
        ),
      BreathingEvent.skipPhase => _advanceToNextPhase(state),
      BreathingEvent.stop => _stopExercise(state),
      _ => state,
    };

BreathingState _reducePaused(BreathingState state, BreathingEvent event) =>
    switch (event) {
      BreathingEvent.resume => state.copyWith(
          status: state.statusBeforePause ?? BreathingStatus.inhaling,
          statusBeforePause: null,
        ),
      BreathingEvent.stop => _stopExercise(state),
      BreathingEvent.skipPhase => _advanceToNextPhase(
          // Restore active status before advancing so the logic works correctly.
          state.copyWith(
            status: state.statusBeforePause ?? BreathingStatus.inhaling,
            statusBeforePause: null,
          ),
        ),
      _ => state,
    };

BreathingState _reduceCompleted(BreathingState state, BreathingEvent event) =>
    switch (event) {
      BreathingEvent.stop => state.copyWith(status: BreathingStatus.idle),
      _ => state,
    };

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Starts the exercise by finding the first non-zero-duration phase.
BreathingState _startExercise(BreathingState state) {
  final firstIndex = _findNextActivePhase(state.pattern.phases, -1);
  if (firstIndex == null) return state; // All phases are zero — nothing to do.

  final phase = state.pattern.phases[firstIndex];
  return state.copyWith(
    status: _statusForPhaseType(phase.type),
    currentPhaseIndex: firstIndex,
    phaseRemainingSeconds: phase.isOpenEnded ? 0 : phase.durationSeconds,
    currentCycle: 1,
    totalElapsedSeconds: 0,
  );
}

/// Handles a one-second tick: decrements remaining, advances phase at zero.
BreathingState _handleTick(BreathingState state) {
  final newElapsed = state.totalElapsedSeconds + 1;

  // Open-ended phase: count up, never auto-advance.
  if (state.currentPhase.isOpenEnded) {
    return state.copyWith(
      phaseRemainingSeconds: state.phaseRemainingSeconds + 1,
      totalElapsedSeconds: newElapsed,
    );
  }

  if (state.phaseRemainingSeconds <= 1) {
    // Phase complete — advance.
    return _advanceToNextPhase(
      state.copyWith(totalElapsedSeconds: newElapsed),
    );
  }

  return state.copyWith(
    phaseRemainingSeconds: state.phaseRemainingSeconds - 1,
    totalElapsedSeconds: newElapsed,
  );
}

/// Advances to the next non-zero-duration phase, cycling or completing.
BreathingState _advanceToNextPhase(BreathingState state) {
  final phases = state.pattern.phases;
  final nextIndex = _findNextActivePhase(phases, state.currentPhaseIndex);

  if (nextIndex == null) {
    // No more active phases in this cycle — should not happen with valid
    // patterns, but handle gracefully.
    return state.copyWith(
      status: BreathingStatus.completed,
      phaseRemainingSeconds: 0,
    );
  }

  // Did we wrap around to an earlier index? That means a new cycle.
  final wrapped = nextIndex <= state.currentPhaseIndex;

  if (wrapped) {
    final nextCycle = state.currentCycle + 1;
    if (nextCycle > state.totalCycles) {
      // All cycles done.
      return state.copyWith(
        status: BreathingStatus.completed,
        phaseRemainingSeconds: 0,
      );
    }

    final phase = phases[nextIndex];
    return state.copyWith(
      status: _statusForPhaseType(phase.type),
      currentCycle: nextCycle,
      currentPhaseIndex: nextIndex,
      phaseRemainingSeconds: phase.isOpenEnded ? 0 : phase.durationSeconds,
    );
  }

  final phase = phases[nextIndex];
  return state.copyWith(
    status: _statusForPhaseType(phase.type),
    currentPhaseIndex: nextIndex,
    phaseRemainingSeconds: phase.isOpenEnded ? 0 : phase.durationSeconds,
  );
}

/// Stops the exercise, returning to idle.
BreathingState _stopExercise(BreathingState state) => state.copyWith(
      status: BreathingStatus.idle,
      phaseRemainingSeconds: 0,
      statusBeforePause: null,
    );

/// Finds the next phase index after [currentIndex] that has durationSeconds > 0.
/// Scans forward only within the current cycle (does not wrap).
/// Returns null if no active phase is found after the current index.
int? _findNextActivePhase(List<BreathingPhase> phases, int currentIndex) {
  for (var i = currentIndex + 1; i < phases.length; i++) {
    if (phases[i].durationSeconds > 0 || phases[i].isOpenEnded) return i;
  }
  // Wrap to beginning for the next cycle.
  for (var i = 0; i <= currentIndex && i < phases.length; i++) {
    if (phases[i].durationSeconds > 0 || phases[i].isOpenEnded) return i;
  }
  return null;
}

/// Maps a [BreathingPhaseType] to the corresponding active [BreathingStatus].
BreathingStatus _statusForPhaseType(BreathingPhaseType type) => switch (type) {
      BreathingPhaseType.inhale => BreathingStatus.inhaling,
      BreathingPhaseType.holdFull => BreathingStatus.holdingFull,
      BreathingPhaseType.exhale => BreathingStatus.exhaling,
      BreathingPhaseType.holdEmpty => BreathingStatus.holdingEmpty,
    };
