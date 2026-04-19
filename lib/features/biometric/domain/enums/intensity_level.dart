/// Classification of HRV trend indicating recovery status.
///
/// Based on HRV trend analysis over a rolling window.
/// Used to guide recovery recommendations and session intensity.
enum IntensityLevel {
  /// HRV significantly below baseline - high stress/fatigue.
  /// Recommendation: Rest or very light activity.
  crashed,

  /// HRV declining but not critical - moderate stress.
  /// Recommendation: Reduce intensity, consider shorter sessions.
  declining,

  /// HRV stable around baseline - normal state.
  /// Recommendation: Continue normal activity.
  stable,

  /// HRV above baseline and improving - good recovery.
  /// Recommendation: Can increase intensity if desired.
  rising;

  /// Human-readable label for UI display.
  String get label => switch (this) {
    crashed => 'Crashed',
    declining => 'Declining',
    stable => 'Stable',
    rising => 'Rising',
  };

  /// Description of what this level means.
  String get description => switch (this) {
    crashed => 'High stress or fatigue detected. Consider rest.',
    declining => 'Recovery declining. Reduce session intensity.',
    stable => 'Normal recovery state. Continue as usual.',
    rising => 'Good recovery. You can push harder if desired.',
  };

  /// Color for UI visualization (ARGB format).
  int get colorValue => switch (this) {
    crashed => 0xFFE53935, // Red
    declining => 0xFFFB8C00, // Orange
    stable => 0xFF43A047, // Green
    rising => 0xFF1E88E5, // Blue
  };
}

