/// Default timer durations and bounds.
///
/// Single source of truth for timer configuration.
/// Domain logic references these; settings feature uses them as defaults.
abstract final class TimerDefaults {
  static const int focusDurationMinutes = 90;
  static const int breakDurationMinutes = 20;
  static const int minDurationMinutes = 1;
  static const int maxDurationMinutes = 240;

  /// Structured break phase defaults (seconds).
  static const int windDownSeconds = 120;
  static const int rampUpSeconds = 60;
}
