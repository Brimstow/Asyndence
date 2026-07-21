/// How the user wants breaks to behave.
///
/// Stored as a string in [UserSettings] to avoid cross-feature
/// domain imports (settings shouldn't depend on timer domain types).
enum BreakMode {
  /// Structured: Wind Down → Breathing → Ramp Up (automatic).
  structured,

  /// Free: Traditional countdown, no breathing guidance.
  free,
}
