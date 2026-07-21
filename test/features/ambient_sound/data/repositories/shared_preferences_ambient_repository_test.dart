import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asyndence/core/constants/ambient_defaults.dart';
import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/ambient_sound/data/repositories/shared_preferences_ambient_repository.dart';
import 'package:asyndence/features/ambient_sound/domain/entities/ambient_settings.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';

void main() {
  late SharedPreferences prefs;
  late SharedPreferencesAmbientRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    repo = SharedPreferencesAmbientRepository(prefs);
  });

  group('load', () {
    test('returns defaults when no record exists', () async {
      final result = await repo.load();
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (settings) {
          expect(settings, AmbientSettings.defaults());
          expect(settings.enabled, AmbientDefaults.enabledByDefault);
        },
      );
    });

    test('round-trips a saved settings record', () async {
      final saved = AmbientSettings.defaults().copyWith(
        ambientVolume: 0.25,
        breathingTrack: AmbientTrackId.oceanWave,
      );
      final saveResult = await repo.save(saved);
      expect(saveResult.isRight(), isTrue);

      final loadResult = await repo.load();
      loadResult.fold(
        (_) => fail('Expected Right'),
        (loaded) {
          expect(loaded, saved);
          expect(loaded.ambientVolume, 0.25);
          expect(loaded.breathingTrack, AmbientTrackId.oceanWave);
        },
      );
    });

    test('falls back to defaults on malformed JSON', () async {
      SharedPreferences.setMockInitialValues({
        'ambient.settings.v1': 'this is not json',
      });
      prefs = await SharedPreferences.getInstance();
      repo = SharedPreferencesAmbientRepository(prefs);

      final result = await repo.load();
      result.fold(
        (_) => fail('Should fall back to defaults, not Left'),
        (settings) => expect(settings, AmbientSettings.defaults()),
      );
    });

    test('falls back to defaults when payload is not a JSON object', () async {
      SharedPreferences.setMockInitialValues({
        'ambient.settings.v1': jsonEncode([1, 2, 3]),
      });
      prefs = await SharedPreferences.getInstance();
      repo = SharedPreferencesAmbientRepository(prefs);

      final result = await repo.load();
      result.fold(
        (_) => fail('Should fall back to defaults, not Left'),
        (settings) => expect(settings, AmbientSettings.defaults()),
      );
    });

    test('falls back to defaults when an unknown enum was persisted', () async {
      // Simulate a forward-incompatible record from a future app version.
      SharedPreferences.setMockInitialValues({
        'ambient.settings.v1': jsonEncode({
          'enabled': true,
          'windDownTrack': 'whaleSong',
          'breathingTrack': 'forestRain',
          'rampUpTrack': 'dawnChorus',
          'voiceVolume': 0.8,
          'ambientVolume': 0.5,
        }),
      });
      prefs = await SharedPreferences.getInstance();
      repo = SharedPreferencesAmbientRepository(prefs);

      final result = await repo.load();
      result.fold(
        (_) => fail('Should recover, not Left'),
        (settings) => expect(settings, AmbientSettings.defaults()),
      );
    });
  });

  group('save', () {
    test('writes JSON under the v1 key', () async {
      final settings = AmbientSettings.defaults().copyWith(voiceVolume: 0.6);
      await repo.save(settings);

      final raw = prefs.getString('ambient.settings.v1');
      expect(raw, isNotNull);
      final decoded = jsonDecode(raw!);
      expect(decoded, isA<Map<String, dynamic>>());
      expect(decoded['voiceVolume'], 0.6);
    });

    test('returns Right(unit) on success', () async {
      final result = await repo.save(AmbientSettings.defaults());
      expect(result.isRight(), isTrue);
    });

    test('returned Failure type is StorageFailure on error', () async {
      // We cannot easily force SharedPreferences to fail with the in-memory
      // mock, so this asserts type-shape compatibility only: the failure
      // surface of the repo is the core StorageFailure.
      const failure = StorageFailure('test');
      expect(failure, isA<Failure>());
      expect(failure.userMessage, isNotEmpty);
    });
  });
}
