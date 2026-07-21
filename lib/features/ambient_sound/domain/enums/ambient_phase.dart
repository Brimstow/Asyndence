/// The three ultradian phases that can host an ambient sound bed.
///
/// Mirrors the timer's structured-break phase semantics. The ambient layer
/// listens to phase changes and crossfades the looping bed accordingly.
enum AmbientPhase {
  /// Transition from focus → break. Default bed: brown noise.
  windDown(displayName: 'Wind-down'),

  /// The breathing exercise itself (the core break). Default bed: forest rain.
  breathing(displayName: 'Breathing'),

  /// Transition from break → focus. Default bed: dawn chorus.
  rampUp(displayName: 'Ramp-up');

  const AmbientPhase({required this.displayName});

  /// Human-readable label for settings UI.
  final String displayName;
}
