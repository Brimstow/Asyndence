import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/constants/ambient_defaults.dart';
import 'package:asyndence/features/ambient_sound/domain/entities/ambient_settings.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_phase.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';

void main() {
  group('AmbientSettings.defaults()', () {
    test('matches AmbientDefaults values exactly (DRY guarantee)', () {
      final settings = AmbientSettings.defaults();

      expect(settings.enabled, AmbientDefaults.enabledByDefault);
      expect(settings.windDownTrack, AmbientDefaults.defaultWindDownTrack);
      expect(settings.breathingTrack, AmbientDefaults.defaultBreathingTrack);
      expect(settings.rampUpTrack, AmbientDefaults.defaultRampUpTrack);
      expect(settings.voiceVolume, AmbientDefaults.defaultVoiceVolume);
      expect(settings.ambientVolume, AmbientDefaults.defaultAmbientVolume);
    });

    test('default tracks are compatible with their phases', () {
      final settings = AmbientSettings.defaults();
      expect(
        settings.windDownTrack.compatiblePhases,
        contains(AmbientPhase.windDown),
      );
      expect(
        settings.breathingTrack.compatiblePhases,
        contains(AmbientPhase.breathing),
      );
      expect(
        settings.rampUpTrack.compatiblePhases,
        contains(AmbientPhase.rampUp),
      );
    });
  });

  group('trackFor', () {
    test('returns the configured track per phase when enabled', () {
      const settings = AmbientSettings(
        enabled: true,
        windDownTrack: AmbientTrackId.brownNoise,
        breathingTrack: AmbientTrackId.oceanWave,
        rampUpTrack: AmbientTrackId.dawnChorus,
        voiceVolume: 0.8,
        ambientVolume: 0.5,
      );

      expect(
        settings.trackFor(AmbientPhase.windDown),
        AmbientTrackId.brownNoise,
      );
      expect(
        settings.trackFor(AmbientPhase.breathing),
        AmbientTrackId.oceanWave,
      );
      expect(
        settings.trackFor(AmbientPhase.rampUp),
        AmbientTrackId.dawnChorus,
      );
    });

    test('always returns none when master flag is disabled', () {
      const settings = AmbientSettings(
        enabled: false,
        windDownTrack: AmbientTrackId.brownNoise,
        breathingTrack: AmbientTrackId.forestRain,
        rampUpTrack: AmbientTrackId.dawnChorus,
        voiceVolume: 0.8,
        ambientVolume: 0.5,
      );

      for (final phase in AmbientPhase.values) {
        expect(settings.trackFor(phase), AmbientTrackId.none);
      }
    });
  });

  group('withTrackForPhase', () {
    test('applies a compatible track to the requested phase', () {
      final settings = AmbientSettings.defaults();
      final updated = settings.withTrackForPhase(
        AmbientPhase.breathing,
        AmbientTrackId.oceanWave,
      );

      expect(updated.breathingTrack, AmbientTrackId.oceanWave);
      // Other phases unchanged.
      expect(updated.windDownTrack, settings.windDownTrack);
      expect(updated.rampUpTrack, settings.rampUpTrack);
    });

    test('rejects an incompatible track and returns settings unchanged', () {
      final settings = AmbientSettings.defaults();
      // brownNoise is wind-down only; assigning to breathing must be ignored.
      final updated = settings.withTrackForPhase(
        AmbientPhase.breathing,
        AmbientTrackId.brownNoise,
      );

      expect(updated, equals(settings));
    });

    test('always allows the none sentinel for any phase', () {
      final settings = AmbientSettings.defaults();
      for (final phase in AmbientPhase.values) {
        final updated = settings.withTrackForPhase(phase, AmbientTrackId.none);
        expect(updated.trackFor(phase), AmbientTrackId.none);
      }
    });
  });

  group('JSON round-trip', () {
    test('defaults serialise and deserialise without loss', () {
      final original = AmbientSettings.defaults();
      final restored = AmbientSettings.fromJson(original.toJson());
      expect(restored, equals(original));
    });

    test('non-default values survive a round-trip', () {
      const original = AmbientSettings(
        enabled: false,
        windDownTrack: AmbientTrackId.none,
        breathingTrack: AmbientTrackId.riverStream,
        rampUpTrack: AmbientTrackId.dawnChorus,
        voiceVolume: 0.42,
        ambientVolume: 0.17,
      );
      final restored = AmbientSettings.fromJson(original.toJson());
      expect(restored, equals(original));
    });
  });
}
