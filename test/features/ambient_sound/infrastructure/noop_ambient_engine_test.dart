import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';
import 'package:asyndence/features/ambient_sound/infrastructure/noop_ambient_engine.dart';

void main() {
  late NoopAmbientEngine engine;

  setUp(() {
    engine = NoopAmbientEngine();
  });

  group('initialize', () {
    test('marks the engine initialised', () async {
      expect(engine.isInitialized, isFalse);
      final result = await engine.initialize();
      expect(result, equals(const Right<Object, Unit>(unit)));
      expect(engine.isInitialized, isTrue);
    });

    test('is idempotent', () async {
      await engine.initialize();
      final result = await engine.initialize();
      expect(result.isRight(), isTrue);
      expect(engine.isInitialized, isTrue);
    });
  });

  group('playLooping', () {
    test('records the requested track and volume', () async {
      await engine.initialize();
      final result = await engine.playLooping(
        AmbientTrackId.brownNoise,
        initialVolume: 0.4,
      );
      expect(result.isRight(), isTrue);
      expect(engine.lastRequestedTrack, AmbientTrackId.brownNoise);
      expect(engine.currentVolume, 0.4);
    });

    test('clamps volume to [0, 1]', () async {
      await engine.initialize();
      await engine.playLooping(AmbientTrackId.forestRain, initialVolume: 1.5);
      expect(engine.currentVolume, 1.0);
      await engine.playLooping(AmbientTrackId.forestRain, initialVolume: -0.3);
      expect(engine.currentVolume, 0.0);
    });

    test('clears the paused flag', () async {
      await engine.initialize();
      await engine.pause();
      expect(engine.isPaused, isTrue);
      await engine.playLooping(
        AmbientTrackId.forestRain,
        initialVolume: 0.5,
      );
      expect(engine.isPaused, isFalse);
    });
  });

  group('crossfadeTo', () {
    test('updates the track and target volume', () async {
      await engine.initialize();
      await engine.playLooping(
        AmbientTrackId.brownNoise,
        initialVolume: 0.5,
      );
      final result = await engine.crossfadeTo(
        AmbientTrackId.forestRain,
        duration: const Duration(seconds: 3),
        targetVolume: 0.7,
      );
      expect(result.isRight(), isTrue);
      expect(engine.lastRequestedTrack, AmbientTrackId.forestRain);
      expect(engine.currentVolume, 0.7);
    });
  });

  group('pause / resume / setVolume', () {
    test('pause sets, resume clears the flag', () async {
      await engine.initialize();
      await engine.pause();
      expect(engine.isPaused, isTrue);
      await engine.resume();
      expect(engine.isPaused, isFalse);
    });

    test('setVolume clamps and applies', () async {
      await engine.initialize();
      await engine.setVolume(0.3);
      expect(engine.currentVolume, 0.3);
      await engine.setVolume(2.0);
      expect(engine.currentVolume, 1.0);
    });
  });

  group('fadeOutAndStop', () {
    test('clears the current track', () async {
      await engine.initialize();
      await engine.playLooping(
        AmbientTrackId.brownNoise,
        initialVolume: 0.5,
      );
      final result = await engine.fadeOutAndStop(
        duration: const Duration(seconds: 2),
      );
      expect(result.isRight(), isTrue);
      expect(engine.lastRequestedTrack, AmbientTrackId.none);
      expect(engine.currentVolume, 0.0);
    });
  });

  group('dispose', () {
    test('resets all state', () async {
      await engine.initialize();
      await engine.playLooping(
        AmbientTrackId.forestRain,
        initialVolume: 0.5,
      );
      await engine.dispose();
      expect(engine.isInitialized, isFalse);
      expect(engine.lastRequestedTrack, AmbientTrackId.none);
      expect(engine.currentVolume, 0.0);
      expect(engine.isPaused, isFalse);
    });
  });
}
