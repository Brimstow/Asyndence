import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';

/// Single source of truth for ambient sound layer configuration.
///
/// Domain logic, settings defaults, infrastructure, and UI all reference
/// these values. No literal duration / default-track / asset-path string
/// should appear anywhere outside this file (DRY — Gate 1).
abstract final class AmbientDefaults {
  // --- Lifecycle durations -------------------------------------------------

  /// Crossfade duration when ambient track changes (phase transition or
  /// user-driven track switch). Tunable — adjust here only.
  static const int crossfadeDurationMs = 3000;

  /// Fade-out duration when the ultradian session completes.
  static const int sessionEndFadeMs = 2500;

  // --- Channel volumes (0.0 – 1.0) -----------------------------------------

  /// Default voice channel volume (TTS + cue chimes).
  static const double defaultVoiceVolume = 0.8;

  /// Default ambient channel volume (looping background).
  static const double defaultAmbientVolume = 0.5;

  // --- Per-phase default tracks --------------------------------------------

  /// Default ambient track for the wind-down phase.
  static const AmbientTrackId defaultWindDownTrack = AmbientTrackId.brownNoise;

  /// Default ambient track for the breathing phase.
  static const AmbientTrackId defaultBreathingTrack = AmbientTrackId.forestRain;

  /// Default ambient track for the ramp-up phase.
  /// Working default; pending research on optimal sympathetic-activation audio.
  static const AmbientTrackId defaultRampUpTrack = AmbientTrackId.dawnChorus;

  // --- Feature flag --------------------------------------------------------

  /// Whether the ambient layer is enabled by default for new users.
  /// `true` so the feature is discoverable on first run.
  static const bool enabledByDefault = true;

  // --- Asset paths ---------------------------------------------------------

  /// Base directory for bundled ambient OGG assets.
  static const String assetBasePath = 'assets/audio/ambient/';
}
