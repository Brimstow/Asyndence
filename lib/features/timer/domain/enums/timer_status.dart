/// The six phases a timer can be in.
enum TimerStatus {
  /// No session active. Waiting for user to start.
  idle,

  /// Focus phase — countdown running.
  focusing,

  /// Focus phase — countdown paused by user.
  paused,

  /// Break phase — countdown running.
  breakTime,

  /// Break phase — countdown paused by user.
  breakPaused,

  /// Break finished naturally. Session cycle complete.
  completed,
}
