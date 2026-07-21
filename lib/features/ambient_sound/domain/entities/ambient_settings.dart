import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:asyndence/core/constants/ambient_defaults.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_phase.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';

part 'ambient_settings.freezed.dart';
part 'ambient_settings.g.dart';

/// Persisted user preferences for the ambient sound layer.
///
/// Stored as JSON under the `ambient.settings.v1` key in SharedPreferences.
/// All defaults are sourced from [AmbientDefaults] (DRY — Gate 1).
@freezed
abstract class AmbientSettings with _$AmbientSettings {
  const factory AmbientSettings({
    /// Master enable flag. When false, no ambient is played in any phase.
    @Default(AmbientDefaults.enabledByDefault) bool enabled,

    /// Track to play during the wind-down phase.
    @Default(AmbientDefaults.defaultWindDownTrack) AmbientTrackId windDownTrack,

    /// Track to play during the breathing phase.
    @Default(AmbientDefaults.defaultBreathingTrack)
    AmbientTrackId breathingTrack,

    /// Track to play during the ramp-up phase.
    @Default(AmbientDefaults.defaultRampUpTrack) AmbientTrackId rampUpTrack,

    /// Voice channel volume (0.0 – 1.0).
    @Default(AmbientDefaults.defaultVoiceVolume) double voiceVolume,

    /// Ambient channel volume (0.0 – 1.0).
    @Default(AmbientDefaults.defaultAmbientVolume) double ambientVolume,
  }) = _AmbientSettings;

  const AmbientSettings._();

  /// Default settings for a fresh install / reset-to-defaults action.
  factory AmbientSettings.defaults() => const AmbientSettings();

  factory AmbientSettings.fromJson(Map<String, dynamic> json) =>
      _$AmbientSettingsFromJson(json);

  /// Returns the configured track for [phase], or [AmbientTrackId.none]
  /// when the master flag is disabled.
  AmbientTrackId trackFor(AmbientPhase phase) {
    if (!enabled) return AmbientTrackId.none;
    return switch (phase) {
      AmbientPhase.windDown => windDownTrack,
      AmbientPhase.breathing => breathingTrack,
      AmbientPhase.rampUp => rampUpTrack,
    };
  }

  /// Returns a copy with [track] applied to [phase], rejecting incompatible
  /// pairs by returning the existing settings unchanged.
  AmbientSettings withTrackForPhase(AmbientPhase phase, AmbientTrackId track) {
    // [AmbientTrackId.none] is universally compatible.
    if (!track.isNone && !track.compatiblePhases.contains(phase)) {
      return this;
    }
    return switch (phase) {
      AmbientPhase.windDown => copyWith(windDownTrack: track),
      AmbientPhase.breathing => copyWith(breathingTrack: track),
      AmbientPhase.rampUp => copyWith(rampUpTrack: track),
    };
  }
}
