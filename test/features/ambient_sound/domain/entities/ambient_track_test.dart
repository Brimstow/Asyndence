import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/constants/ambient_defaults.dart';
import 'package:asyndence/features/ambient_sound/domain/entities/ambient_track.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_phase.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';

void main() {
  group('AmbientTrack.fromId', () {
    test('resolves a non-silent track to its bundled OGG asset', () {
      final track = AmbientTrack.fromId(AmbientTrackId.forestRain);

      expect(track.id, AmbientTrackId.forestRain);
      expect(track.displayName, AmbientTrackId.forestRain.displayName);
      expect(
        track.assetPath,
        '${AmbientDefaults.assetBasePath}forest_rain.ogg',
      );
      expect(track.compatiblePhases, contains(AmbientPhase.breathing));
      expect(track.attribution, isNotEmpty);
      expect(track.isSilent, isFalse);
    });

    test('resolves the none sentinel to an empty asset path', () {
      final track = AmbientTrack.fromId(AmbientTrackId.none);

      expect(track.id, AmbientTrackId.none);
      expect(track.assetPath, isEmpty);
      expect(track.isSilent, isTrue);
    });

    test('every enum value resolves successfully', () {
      for (final id in AmbientTrackId.values) {
        final track = AmbientTrack.fromId(id);
        expect(track.id, id);
        expect(track.displayName, id.displayName);
      }
    });
  });

  group('isCompatibleWith', () {
    test('returns true for every phase declared on the enum', () {
      for (final id in AmbientTrackId.values) {
        final track = AmbientTrack.fromId(id);
        for (final phase in id.compatiblePhases) {
          expect(track.isCompatibleWith(phase), isTrue);
        }
      }
    });

    test('returns false for phases not declared on the enum', () {
      final brownNoise = AmbientTrack.fromId(AmbientTrackId.brownNoise);
      expect(brownNoise.isCompatibleWith(AmbientPhase.breathing), isFalse);
      expect(brownNoise.isCompatibleWith(AmbientPhase.rampUp), isFalse);
      expect(brownNoise.isCompatibleWith(AmbientPhase.windDown), isTrue);
    });
  });

  group('AmbientTrackId.fromName', () {
    test('returns the matching enum value when name is known', () {
      expect(
        AmbientTrackId.fromName('brownNoise'),
        AmbientTrackId.brownNoise,
      );
      expect(
        AmbientTrackId.fromName('forestRain'),
        AmbientTrackId.forestRain,
      );
    });

    test('returns the fallback for null', () {
      expect(AmbientTrackId.fromName(null), AmbientTrackId.none);
    });

    test('returns the fallback for an unknown name', () {
      expect(
        AmbientTrackId.fromName('whaleSong'),
        AmbientTrackId.none,
      );
    });

    test('uses an explicit fallback when provided', () {
      expect(
        AmbientTrackId.fromName(null, fallback: AmbientTrackId.brownNoise),
        AmbientTrackId.brownNoise,
      );
    });
  });
}
