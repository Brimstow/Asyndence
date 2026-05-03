/// The outcome of a completed timer session.
enum SessionOutcome {
  /// All configured cycles finished normally.
  completed,

  /// User stopped the session before it finished.
  abandoned,

  /// Session is still in progress.
  inProgress,
}
