/// The phases a breathing exercise can be in.
enum BreathingStatus {
  /// Not started. Waiting for user to begin.
  idle,

  /// Active inhale phase — countdown running.
  inhaling,

  /// Active hold phase — lungs full, countdown running.
  holdingFull,

  /// Active exhale phase — countdown running.
  exhaling,

  /// Active hold phase — lungs empty, countdown running.
  holdingEmpty,

  /// User-paused mid-exercise.
  paused,

  /// All cycles finished.
  completed,
}
