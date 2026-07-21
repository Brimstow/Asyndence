/// Events that drive timer state transitions.
///
/// These are the only inputs the state machine accepts.
enum TimerEvent {
  /// Begin a focus session (from idle or completed).
  start,

  /// Pause the current countdown.
  pause,

  /// Resume a paused countdown.
  resume,

  /// Skip the current phase (focus → break, break → idle+session++).
  skip,

  /// One second elapsed. Decrements remaining time.
  tick,

  /// Reset to idle, clearing session count.
  reset,

  /// Break sub-phase completed — advance to the next phase.
  /// Dispatched by the bridge provider when breathing completes,
  /// or by the reducer when wind-down/ramp-up countdown reaches zero.
  phaseComplete,
}
