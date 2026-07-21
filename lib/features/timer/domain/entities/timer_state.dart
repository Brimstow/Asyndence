import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:asyndence/core/constants/timer_defaults.dart';
import 'package:asyndence/features/timer/domain/enums/break_mode.dart';
import 'package:asyndence/features/timer/domain/enums/break_phase.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

part 'timer_state.freezed.dart';

/// Immutable state of the timer at any point in time.
///
/// The reducer produces new instances via copyWith — state is never mutated.
@freezed
abstract class TimerState with _$TimerState {
  const factory TimerState({
    required TimerStatus status,
    required int remainingSeconds,
    required int focusDurationSeconds,
    required int breakDurationSeconds,
    required int completedSessions,

    /// Sub-phase of the current break. Only meaningful when
    /// [status] is [TimerStatus.breakTime] or [TimerStatus.breakPaused].
    BreakPhase? breakPhase,

    /// Whether breaks are structured (wind-down → breathing → ramp-up)
    /// or free (traditional countdown).
    @Default(BreakMode.structured) BreakMode breakMode,

    /// Duration of the wind-down phase in seconds (snapshotted at session start).
    @Default(TimerDefaults.windDownSeconds) int windDownSeconds,

    /// Duration of the ramp-up phase in seconds (snapshotted at session start).
    @Default(TimerDefaults.rampUpSeconds) int rampUpSeconds,

    /// When paused, remembers which active state to resume to.
    /// Set when transitioning to [TimerStatus.paused] or
    /// [TimerStatus.breakPaused] from windDown/rampUp.
    TimerStatus? statusBeforePause,
  }) = _TimerState;

  /// Initial idle state with default or user-configured durations.
  factory TimerState.initial({
    int focusMinutes = TimerDefaults.focusDurationMinutes,
    int breakMinutes = TimerDefaults.breakDurationMinutes,
    BreakMode breakMode = BreakMode.structured,
    int windDownSeconds = TimerDefaults.windDownSeconds,
    int rampUpSeconds = TimerDefaults.rampUpSeconds,
  }) =>
      TimerState(
        status: TimerStatus.idle,
        remainingSeconds: focusMinutes * 60,
        focusDurationSeconds: focusMinutes * 60,
        breakDurationSeconds: breakMinutes * 60,
        completedSessions: 0,
        breakMode: breakMode,
        windDownSeconds: windDownSeconds,
        rampUpSeconds: rampUpSeconds,
      );
}
