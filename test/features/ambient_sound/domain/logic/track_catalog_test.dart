import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/ambient_sound/domain/enums/ambient_phase.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';
import 'package:asyndence/features/ambient_sound/domain/logic/track_catalog.dart';

void main() {
  group('tracksForPhase', () {
    test('wind-down returns brown noise plus none sentinel', () {
      final tracks = tracksForPhase(AmbientPhase.windDown);
      final ids = tracks.map((t) => t.id).toSet();

      expect(ids, contains(AmbientTrackId.brownNoise));
      expect(ids, contains(AmbientTrackId.none));
      // Breathing-only tracks must not appear here.
      expect(ids, isNot(contains(AmbientTrackId.forestRain)));
      expect(ids, isNot(contains(AmbientTrackId.oceanWave)));
      // Ramp-up-only tracks must not appear here.
      expect(ids, isNot(contains(AmbientTrackId.dawnChorus)));
    });

    test('breathing returns the four breathing tracks plus none', () {
      final ids =
          tracksForPhase(AmbientPhase.breathing).map((t) => t.id).toSet();

      expect(
        ids,
        containsAll([
          AmbientTrackId.none,
          AmbientTrackId.forestRain,
          AmbientTrackId.riverStream,
          AmbientTrackId.forestMorning,
          AmbientTrackId.oceanWave,
        ]),
      );
      expect(ids, isNot(contains(AmbientTrackId.brownNoise)));
      expect(ids, isNot(contains(AmbientTrackId.dawnChorus)));
    });

    test('ramp-up returns dawn chorus plus none sentinel', () {
      final ids = tracksForPhase(AmbientPhase.rampUp).map((t) => t.id).toSet();

      expect(ids, contains(AmbientTrackId.dawnChorus));
      expect(ids, contains(AmbientTrackId.none));
      expect(ids, isNot(contains(AmbientTrackId.brownNoise)));
      expect(ids, isNot(contains(AmbientTrackId.forestRain)));
    });

    test('every returned track is compatible with the requested phase', () {
      for (final phase in AmbientPhase.values) {
        final tracks = tracksForPhase(phase);
        for (final track in tracks) {
          expect(
            track.compatiblePhases.contains(phase),
            isTrue,
            reason: '${track.id.name} is not compatible with ${phase.name}',
          );
        }
      }
    });
  });

  group('allPlayableTracks', () {
    test('includes every non-none track exactly once', () {
      final ids = allPlayableTracks().map((t) => t.id).toList();
      final expected = AmbientTrackId.values
          .where((id) => id != AmbientTrackId.none)
          .toList();

      expect(ids.toSet(), equals(expected.toSet()));
      expect(ids.length, equals(expected.length));
    });

    test('excludes the none sentinel', () {
      final ids = allPlayableTracks().map((t) => t.id).toSet();
      expect(ids, isNot(contains(AmbientTrackId.none)));
    });

    test('every entry has a non-empty asset path', () {
      for (final track in allPlayableTracks()) {
        expect(track.assetPath, isNotEmpty);
        expect(track.assetPath, endsWith('.ogg'));
      }
    });
  });
}
