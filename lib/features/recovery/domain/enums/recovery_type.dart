/// The intensity/duration tier of a recovery protocol.
///
/// Determines how long and how intensive the suggested recovery is,
/// based on time of day, session count, and (eventually) biometrics.
enum RecoveryType {
  /// Full breathing exercise, 5+ minutes. For deep recovery after long
  /// sessions or when biometrics indicate fatigue.
  fullBreathing(
    label: 'Full Breathing',
    durationRange: '5-7 min',
  ),

  /// Short breathwork session, 2-3 minutes. The default recommendation
  /// for most break periods.
  shortBreathwork(
    label: 'Short Breathwork',
    durationRange: '2-3 min',
  ),

  /// Quick micro-reset, 30-60 seconds. For first breaks or when the user
  /// needs a minimal interruption.
  microReset(
    label: 'Micro Reset',
    durationRange: '30-60 sec',
  );

  const RecoveryType({
    required this.label,
    required this.durationRange,
  });

  final String label;
  final String durationRange;
}
