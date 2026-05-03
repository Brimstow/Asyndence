/// Events that drive breathing state transitions.
///
/// These are the only inputs the breathing state machine accepts.
enum BreathingEvent {
  /// Begin the breathing exercise.
  start,

  /// One second elapsed.
  tick,

  /// Pause the exercise.
  pause,

  /// Resume from pause.
  resume,

  /// Skip the current phase, advance to next.
  skipPhase,

  /// Stop the exercise entirely (abandon).
  stop,
}
