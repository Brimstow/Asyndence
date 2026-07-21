/// Identifies the built-in breathing patterns and custom user patterns.
enum BreathingPatternType {
  /// Equal-phase breathing: 4s inhale, 4s hold, 4s exhale, 4s hold.
  boxBreathing(
    displayName: 'Box Breathing',
    shortDescription: '4-4-4-4 equal phases for calm focus',
    attribution: 'Popularized by former Navy SEAL Commander Mark Divine '
        'and used by Navy SEALs, first responders, and athletes. '
        'Rooted in Sama Vritti pranayama (equal fluctuation breathing) '
        'from the yogic tradition.',
  ),

  /// Extended exhale: 4s inhale, 7s hold, 8s exhale.
  breathing478(
    displayName: '4-7-8 Breathing',
    shortDescription: '4-7-8 extended exhale for deep relaxation',
    attribution:
        'Developed by Dr. Andrew Weil, integrative medicine physician. '
        'Based on the ancient yogic practice of pranayama, '
        'specifically the ratio-based breathing techniques.',
  ),

  /// Slow balanced breathing at ~6 breaths/min for HRV optimization.
  resonanceBreathing(
    displayName: 'Resonance Breathing',
    shortDescription: '5-5 balanced breathing for HRV optimization',
    attribution: 'Based on resonance frequency breathing research by '
        'Dr. Paul Lehrer and Dr. Richard Gevirtz. '
        'Breathing at ~6 breaths/min stimulates the baroreflex '
        'and maximizes heart rate variability.',
  ),

  /// Reduced-volume nasal breathing for CO2 tolerance.
  nasalReduced(
    displayName: 'Nasal Reduced Breathing',
    shortDescription: 'Light nasal breathing for CO2 tolerance',
    attribution: 'Based on the Buteyko Breathing Method developed by '
        'Dr. Konstantin Buteyko in the 1950s. Emphasizes gentle, '
        'reduced-volume nasal breathing to improve CO2 tolerance '
        'and respiratory efficiency.',
  ),

  /// Wim Hof Method: 30 power breaths, open-ended retention, recovery breath.
  wimHofMethod(
    displayName: 'Wim Hof Method',
    shortDescription: '30 power breaths, open retention, recovery — 3 rounds',
    attribution: 'Developed by Wim Hof, "The Iceman." Involves controlled '
        'hyperventilation followed by breath retention on empty lungs '
        'and a recovery breath. Rooted in Tummo (inner fire) meditation '
        'from Tibetan Buddhist practice.',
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

  /// Resolves a persisted [name] string back to a [BreathingPatternType].
  ///
  /// Returns [fallback] (defaults to [boxBreathing]) if no match is found.
  static BreathingPatternType fromName(
    String? name, {
    BreathingPatternType fallback = BreathingPatternType.boxBreathing,
  }) {
    if (name == null) return fallback;
    final matched = BreathingPatternType.values.where((t) => t.name == name);
    return matched.isNotEmpty ? matched.first : fallback;
  }
}
