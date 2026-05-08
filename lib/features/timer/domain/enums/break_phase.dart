/// Sub-phase of the break period.
///
/// Only meaningful when [TimerStatus.breakTime] is active and
/// [BreakMode] is [BreakMode.structured].
enum BreakPhase {
  /// Wind-down countdown before breathing exercise.
  windDown,

  /// Active breathing exercise (driven by BreathingNotifier).
  breathing,

  /// Ramp-up countdown after breathing exercise.
  rampUp,

  /// Traditional free-break countdown (no breathing guidance).
  freeBreak,
}
