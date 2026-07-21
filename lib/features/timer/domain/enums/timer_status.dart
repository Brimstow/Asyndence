/// The phases a timer can be in.
enum TimerStatus {
  /// No session active. Waiting for user to start.
  idle,

  /// Focus phase — countdown running.
  focusing,

  /// Focus phase — countdown paused by user.
  paused,

  /// Wind-down phase — transition countdown before breathing.
  /// Only used in structured break mode.
  windDown,

  /// Break phase — free-break countdown running, or structured
  /// breathing exercise in progress (see [BreakPhase]).
  breakTime,

  /// Break phase — countdown paused by user.
  breakPaused,

  /// Ramp-up phase — transition countdown after breathing.
  /// Only used in structured break mode.
  rampUp,

  /// Break finished naturally. Session cycle complete.
  completed,
}
