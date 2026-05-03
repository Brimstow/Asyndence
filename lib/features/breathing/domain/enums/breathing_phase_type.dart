/// The four possible phases within a single breathing cycle.
enum BreathingPhaseType {
  /// Breathing in.
  inhale('Inhale'),

  /// Holding with lungs full.
  holdFull('Hold'),

  /// Breathing out.
  exhale('Exhale'),

  /// Holding with lungs empty.
  holdEmpty('Hold');

  const BreathingPhaseType(this.label);

  /// Human-readable label for display.
  final String label;
}
