/// Identifies the built-in breathing patterns and custom user patterns.
enum BreathingPatternType {
  /// Equal-phase breathing: 4s inhale, 4s hold, 4s exhale, 4s hold.
  boxBreathing(
    displayName: 'Box Breathing',
    shortDescription: '4-4-4-4 equal phases for calm focus',
    attribution: 'Used by Navy SEALs and first responders. '
        'Based on Sama Vritti pranayama (equal fluctuation breathing).',
  ),

  /// Extended exhale: 4s inhale, 7s hold, 8s exhale.
  breathing478(
    displayName: '4-7-8 Breathing',
    shortDescription: '4-7-8 extended exhale for deep relaxation',
    attribution: 'Popularized by Dr. Andrew Weil. '
        'Derived from pranayama tradition.',
  ),

  /// Slow balanced breathing at ~6 breaths/min for HRV optimization.
  resonanceBreathing(
    displayName: 'Resonance Breathing',
    shortDescription: '5-5 balanced breathing for HRV optimization',
    attribution: 'Based on resonance frequency breathing research. '
        'Breathing at ~6 breaths/min maximizes heart rate variability.',
  ),

  /// Reduced-volume nasal breathing for CO2 tolerance.
  nasalReduced(
    displayName: 'Nasal Reduced Breathing',
    shortDescription: 'Light nasal breathing for CO2 tolerance',
    attribution: 'Based on Buteyko breathing principles. '
        'Gentle reduced-volume breathing through the nose.',
  ),

  /// User-defined custom pattern.
  custom(
    displayName: 'Custom',
    shortDescription: 'Your own breathing pattern',
    attribution: '',
  );

  const BreathingPatternType({
    required this.displayName,
    required this.shortDescription,
    required this.attribution,
  });

  /// Human-readable name for display.
  final String displayName;

  /// One-line description of the pattern.
  final String shortDescription;

  /// Attribution text crediting the technique origin.
  final String attribution;
}
