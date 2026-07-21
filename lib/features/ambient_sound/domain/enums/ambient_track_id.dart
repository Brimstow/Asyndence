import 'package:asyndence/features/ambient_sound/domain/enums/ambient_phase.dart';

/// Identifies every ambient track shipped with the app.
///
/// Each enum value carries its own metadata: display name, asset path,
/// the phases it is allowed to play in, and an attribution string.
/// Phase compatibility is encoded at compile time so a track cannot be
/// configured for a phase it was not designed for.
enum AmbientTrackId {
  /// Sentinel value indicating the user has disabled ambient for the phase.
  /// Maps to no asset and is compatible with every phase.
  none(
    displayName: 'None',
    assetFilename: '',
    compatiblePhases: [
      AmbientPhase.windDown,
      AmbientPhase.breathing,
      AmbientPhase.rampUp,
    ],
    attribution: '',
  ),

  /// Brown noise — low-frequency stochastic noise. Wind-down only.
  brownNoise(
    displayName: 'Brown Noise',
    assetFilename: 'brown_noise.ogg',
    compatiblePhases: [AmbientPhase.windDown],
    attribution: 'Generated brown noise (Pixabay License).',
  ),

  /// Forest rain — gentle steady rainfall. Breathing only.
  forestRain(
    displayName: 'Forest Rain',
    assetFilename: 'forest_rain.ogg',
    compatiblePhases: [AmbientPhase.breathing],
    attribution: 'Source: Freesound.org, Creative Commons CC0.',
  ),

  /// River stream — flowing water without splashes. Breathing only.
  riverStream(
    displayName: 'River Stream',
    assetFilename: 'river_stream.ogg',
    compatiblePhases: [AmbientPhase.breathing],
    attribution: 'Source: Freesound.org, Creative Commons CC0.',
  ),

  /// Forest morning — light dawn ambience without dense bird chorus.
  /// Breathing only.
  forestMorning(
    displayName: 'Forest Morning',
    assetFilename: 'forest_morning.ogg',
    compatiblePhases: [AmbientPhase.breathing],
    attribution: 'Source: Freesound.org, Creative Commons CC0.',
  ),

  /// Ocean wave — long-period swells. Breathing only.
  oceanWave(
    displayName: 'Ocean Wave',
    assetFilename: 'ocean_wave.ogg',
    compatiblePhases: [AmbientPhase.breathing],
    attribution: 'Source: Freesound.org, Creative Commons CC0.',
  ),

  /// Dawn chorus — gradual birdsong for sympathetic activation.
  /// Ramp-up only.
  dawnChorus(
    displayName: 'Dawn Chorus',
    assetFilename: 'dawn_chorus.ogg',
    compatiblePhases: [AmbientPhase.rampUp],
    attribution: 'Source: Freesound.org, Creative Commons CC0.',
  );

  const AmbientTrackId({
    required this.displayName,
    required this.assetFilename,
    required this.compatiblePhases,
    required this.attribution,
  });

  /// Human-readable name for picker UI.
  final String displayName;

  /// Bundle filename relative to [AmbientDefaults.assetBasePath].
  /// Empty string when the track is the [none] sentinel.
  final String assetFilename;

  /// Phases this track is allowed to be selected for.
  final List<AmbientPhase> compatiblePhases;

  /// Provenance string for the in-app attribution screen.
  final String attribution;

  /// Whether this is the silent-sentinel value.
  bool get isNone => this == AmbientTrackId.none;

  /// Resolves a persisted enum [name] back to an [AmbientTrackId].
  ///
  /// Returns [fallback] (defaults to [none]) if [name] is null or unknown.
  /// Used by the settings repository when deserialising from storage.
  static AmbientTrackId fromName(
    String? name, {
    AmbientTrackId fallback = AmbientTrackId.none,
  }) {
    if (name == null) return fallback;
    final matched = AmbientTrackId.values.where((t) => t.name == name);
    return matched.isNotEmpty ? matched.first : fallback;
  }
}
