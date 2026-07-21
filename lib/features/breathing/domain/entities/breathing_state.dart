import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:asyndence/features/breathing/domain/entities/breathing_pattern.dart';
import 'package:asyndence/features/breathing/domain/entities/breathing_phase.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';

part 'breathing_state.freezed.dart';

/// Immutable state of a breathing exercise at any point in time.
///
/// The reducer produces new instances via copyWith — state is never mutated.
@freezed
abstract class BreathingState with _$BreathingState {
  const factory BreathingState({
    required BreathingStatus status,
    required BreathingPattern pattern,

    /// 1-based current cycle number.
    required int currentCycle,
    required int totalCycles,

    /// Index into [pattern.phases] for the active phase.
    required int currentPhaseIndex,

    /// Seconds remaining in the current phase.
    required int phaseRemainingSeconds,

    /// Total seconds elapsed since exercise started.
    required int totalElapsedSeconds,

    /// The active status before a pause, so we can resume correctly.
    BreathingStatus? statusBeforePause,
  }) = _BreathingState;

  const BreathingState._();

  /// The currently active phase definition.
  BreathingPhase get currentPhase => pattern.phases[currentPhaseIndex];

  /// Progress through the current phase (0.0 = just started, 1.0 = done).
  /// Open-ended phases always return 0.0 (no finite progress).
  double get phaseProgress {
    if (currentPhase.isOpenEnded) return 0.0;
    final total = currentPhase.durationSeconds;
    if (total == 0) return 1.0;
    return 1.0 - (phaseRemainingSeconds / total);
  }

  /// Whether the current phase is open-ended (no fixed duration).
  bool get isOpenEndedPhase => currentPhase.isOpenEnded;

  /// Whether the exercise is in an active (non-idle, non-paused, non-completed)
  /// state where the ticker should be running.
  bool get isActive => switch (status) {
        BreathingStatus.inhaling ||
        BreathingStatus.holdingFull ||
        BreathingStatus.exhaling ||
        BreathingStatus.holdingEmpty =>
          true,
        _ => false,
      };

  /// Creates the initial idle state for a given pattern and cycle count.
  factory BreathingState.initial(
    BreathingPattern pattern, {
    int? cycles,
  }) =>
      BreathingState(
        status: BreathingStatus.idle,
        pattern: pattern,
        currentCycle: 1,
        totalCycles: cycles ?? pattern.defaultCycles,
        currentPhaseIndex: 0,
        phaseRemainingSeconds: 0,
        totalElapsedSeconds: 0,
      );
}
