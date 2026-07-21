import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'package:asyndence/core/constants/ambient_defaults.dart';
import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/ambient_sound/application/ambient_notifier.dart';
import 'package:asyndence/features/ambient_sound/application/ambient_providers.dart';
import 'package:asyndence/features/ambient_sound/domain/entities/ambient_settings.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_phase.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';
import 'package:asyndence/features/ambient_sound/domain/repositories/ambient_settings_repository.dart';
import 'package:asyndence/features/ambient_sound/infrastructure/ambient_audio_engine.dart';
import 'package:asyndence/features/ambient_sound/infrastructure/noop_ambient_engine.dart';

/// In-memory repository for tests. Mirrors successful SharedPrefs round-trips
/// without touching platform channels.
class _InMemoryAmbientRepository implements AmbientSettingsRepository {
  _InMemoryAmbientRepository([AmbientSettings? seed]) : _stored = seed;

  AmbientSettings? _stored;
  int saveCount = 0;

  @override
  Future<Either<Failure, AmbientSettings>> load() async =>
      Right(_stored ?? AmbientSettings.defaults());

  @override
  Future<Either<Failure, Unit>> save(AmbientSettings settings) async {
    _stored = settings;
    saveCount++;
    return const Right(unit);
  }
}

/// Recording engine that wraps [NoopAmbientEngine] and counts every call so
/// tests can assert exact invocation patterns (e.g. crossfade-once semantics).
class _RecordingAmbientEngine implements AmbientAudioEngine {
  final NoopAmbientEngine _inner = NoopAmbientEngine();

  int crossfadeCount = 0;
  int playCount = 0;
  int pauseCount = 0;
  int resumeCount = 0;
  int setVolumeCount = 0;
  int fadeOutCount = 0;
  int disposeCount = 0;

  AmbientTrackId get lastRequestedTrack => _inner.lastRequestedTrack;
  double get currentVolume => _inner.currentVolume;
  bool get isPaused => _inner.isPaused;
  bool get isInitialized => _inner.isInitialized;

  @override
  Future<Either<Failure, Unit>> initialize() => _inner.initialize();

  @override
  Future<Either<Failure, Unit>> playLooping(
    AmbientTrackId trackId, {
    required double initialVolume,
  }) {
    playCount++;
    return _inner.playLooping(trackId, initialVolume: initialVolume);
  }

  @override
  Future<Either<Failure, Unit>> crossfadeTo(
    AmbientTrackId trackId, {
    required Duration duration,
    required double targetVolume,
  }) {
    crossfadeCount++;
    return _inner.crossfadeTo(
      trackId,
      duration: duration,
      targetVolume: targetVolume,
    );
  }

  @override
  Future<void> setVolume(double volume) {
    setVolumeCount++;
    return _inner.setVolume(volume);
  }

  @override
  Future<void> pause() {
    pauseCount++;
    return _inner.pause();
  }

  @override
  Future<void> resume() {
    resumeCount++;
    return _inner.resume();
  }

  @override
  Future<Either<Failure, Unit>> fadeOutAndStop({
    required Duration duration,
  }) {
    fadeOutCount++;
    return _inner.fadeOutAndStop(duration: duration);
  }

  @override
  Future<void> dispose() {
    disposeCount++;
    return _inner.dispose();
  }
}

ProviderContainer _buildContainer({
  required _RecordingAmbientEngine engine,
  required AmbientSettingsRepository repository,
}) =>
    ProviderContainer(overrides: [
      ambientAudioEngineProvider.overrideWithValue(engine),
      ambientSettingsRepositoryProvider.overrideWithValue(repository),
    ]);

void main() {
  late _RecordingAmbientEngine engine;
  late _InMemoryAmbientRepository repo;
  late ProviderContainer container;

  setUp(() {
    engine = _RecordingAmbientEngine();
    repo = _InMemoryAmbientRepository();
    container = _buildContainer(engine: engine, repository: repo);
  });

  tearDown(() {
    container.dispose();
  });

  group('initial state', () {
    test('starts with defaults and not initialised', () {
      final state = container.read(ambientNotifierProvider);
      expect(state.settings, AmbientSettings.defaults());
      expect(state.currentlyPlaying, AmbientTrackId.none);
      expect(state.isInitialized, isFalse);
      expect(state.activePhase, isNull);
      expect(state.lastError, isNull);
    });
  });

  group('initialize', () {
    test('loads persisted settings and marks initialised', () async {
      final saved = AmbientSettings.defaults().copyWith(ambientVolume: 0.25);
      repo = _InMemoryAmbientRepository(saved);
      container.dispose();
      container = _buildContainer(engine: engine, repository: repo);

      await container.read(ambientNotifierProvider.notifier).initialize();
      final state = container.read(ambientNotifierProvider);

      expect(state.isInitialized, isTrue);
      expect(state.settings.ambientVolume, 0.25);
      expect(engine.isInitialized, isTrue);
    });

    test('is idempotent', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();
      await notifier.initialize();
      // Engine.initialize is called only on the first invocation; after that
      // the early-return guard skips repeated work.
      expect(engine.isInitialized, isTrue);
    });
  });

  group('onPhaseChanged — Critical assertion: crossfades exactly once', () {
    test('triggers crossfadeTo exactly once per phase change', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();

      await notifier.onPhaseChanged(AmbientPhase.breathing);

      expect(engine.crossfadeCount, 1);
      expect(
        engine.lastRequestedTrack,
        AmbientDefaults.defaultBreathingTrack,
      );
      expect(
        container.read(ambientNotifierProvider).currentlyPlaying,
        AmbientDefaults.defaultBreathingTrack,
      );
    });

    test('no-ops when crossfading to the already-playing track', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();

      await notifier.onPhaseChanged(AmbientPhase.breathing);
      expect(engine.crossfadeCount, 1);

      // Same phase, same track → must short-circuit.
      await notifier.onPhaseChanged(AmbientPhase.breathing);
      expect(engine.crossfadeCount, 1);
    });

    test('passing null fades out and clears the active phase', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();
      await notifier.onPhaseChanged(AmbientPhase.breathing);

      await notifier.onPhaseChanged(null);

      expect(engine.fadeOutCount, 1);
      final state = container.read(ambientNotifierProvider);
      expect(state.activePhase, isNull);
      expect(state.currentlyPlaying, AmbientTrackId.none);
    });
  });

  group('setTrackForPhase — Critical assertion: track-change crossfades once',
      () {
    test('crossfades exactly once when switching the active phase track',
        () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();
      await notifier.onPhaseChanged(AmbientPhase.breathing);
      final crossfadesAfterPhaseChange = engine.crossfadeCount;

      await notifier.setTrackForPhase(
        AmbientPhase.breathing,
        AmbientTrackId.oceanWave,
      );

      expect(engine.crossfadeCount, crossfadesAfterPhaseChange + 1);
      expect(engine.lastRequestedTrack, AmbientTrackId.oceanWave);
    });

    test('does NOT crossfade when changing a non-active phase track', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();
      await notifier.onPhaseChanged(AmbientPhase.breathing);
      final crossfadesBefore = engine.crossfadeCount;

      // Active phase is breathing — change wind-down track in advance.
      await notifier.setTrackForPhase(
        AmbientPhase.windDown,
        AmbientTrackId.brownNoise,
      );

      expect(engine.crossfadeCount, crossfadesBefore);
    });

    test('rejects incompatible track / phase combinations', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();

      // brownNoise is windDown-only — assigning to breathing must be ignored.
      await notifier.setTrackForPhase(
        AmbientPhase.breathing,
        AmbientTrackId.brownNoise,
      );

      expect(
        container.read(ambientNotifierProvider).settings.breathingTrack,
        AmbientDefaults.defaultBreathingTrack,
      );
    });
  });

  group('pause / resume — Critical assertion: same engine retained', () {
    test('pause then resume hits the engine exactly once each', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();
      await notifier.onPhaseChanged(AmbientPhase.breathing);

      await notifier.pauseAll();
      expect(engine.pauseCount, 1);
      expect(engine.isPaused, isTrue);

      await notifier.resumeAll();
      expect(engine.resumeCount, 1);
      expect(engine.isPaused, isFalse);

      // The currently-playing track survives — same handle is implied.
      expect(
        container.read(ambientNotifierProvider).currentlyPlaying,
        AmbientDefaults.defaultBreathingTrack,
      );
    });
  });

  group('AmbientTrackId.none — Critical assertion: never plays', () {
    test('disabling fades out without scheduling play', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();
      await notifier.onPhaseChanged(AmbientPhase.breathing);
      final crossfadesBefore = engine.crossfadeCount;

      await notifier.setEnabled(false);

      expect(engine.fadeOutCount, 1);
      // Disabling MUST NOT trigger another crossfade.
      expect(engine.crossfadeCount, crossfadesBefore);
      expect(
        container.read(ambientNotifierProvider).currentlyPlaying,
        AmbientTrackId.none,
      );
    });

    test('phase change while disabled never calls real engine', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();
      await notifier.setEnabled(false);
      final crossfadesBefore = engine.crossfadeCount;

      await notifier.onPhaseChanged(AmbientPhase.breathing);

      // settings.trackFor(phase) returns AmbientTrackId.none when disabled,
      // matching currentlyPlaying — so _crossfadeTo short-circuits.
      expect(engine.crossfadeCount, crossfadesBefore);
    });
  });

  group('volume controls — Critical assertion: voice ≠ ambient', () {
    test('setVoiceVolume does NOT touch the ambient engine', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();
      final volumeCallsBefore = engine.setVolumeCount;

      await notifier.setVoiceVolume(0.3);

      expect(engine.setVolumeCount, volumeCallsBefore);
      expect(
        container.read(ambientNotifierProvider).settings.voiceVolume,
        0.3,
      );
    });

    test('setAmbientVolume forwards to engine when enabled', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();

      await notifier.setAmbientVolume(0.7);

      expect(engine.setVolumeCount, 1);
      expect(engine.currentVolume, 0.7);
    });

    test('setAmbientVolume skips engine when disabled', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();
      await notifier.setEnabled(false);
      final volumeCallsBefore = engine.setVolumeCount;

      await notifier.setAmbientVolume(0.7);

      expect(engine.setVolumeCount, volumeCallsBefore);
      expect(
        container.read(ambientNotifierProvider).settings.ambientVolume,
        0.7,
      );
    });

    test('volumes clamp to [0, 1]', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();

      await notifier.setVoiceVolume(2.0);
      await notifier.setAmbientVolume(-0.5);

      final settings = container.read(ambientNotifierProvider).settings;
      expect(settings.voiceVolume, 1.0);
      expect(settings.ambientVolume, 0.0);
    });
  });

  group('persistence — Critical assertion: survives container recreation', () {
    test('mutations are persisted to the repository', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();

      await notifier.setAmbientVolume(0.42);
      await notifier.setTrackForPhase(
        AmbientPhase.windDown,
        AmbientTrackId.brownNoise,
      );

      expect(repo.saveCount, greaterThanOrEqualTo(2));
    });

    test('settings reload across a fresh ProviderContainer', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();
      await notifier.setAmbientVolume(0.33);

      // Recreate container — repo (and its in-memory store) is reused.
      container.dispose();
      final freshEngine = _RecordingAmbientEngine();
      container = _buildContainer(engine: freshEngine, repository: repo);

      await container.read(ambientNotifierProvider.notifier).initialize();

      expect(
        container.read(ambientNotifierProvider).settings.ambientVolume,
        0.33,
      );
    });
  });

  group('endSession', () {
    test('fades out and clears active phase', () async {
      final notifier = container.read(ambientNotifierProvider.notifier);
      await notifier.initialize();
      await notifier.onPhaseChanged(AmbientPhase.breathing);

      await notifier.endSession();

      expect(engine.fadeOutCount, 1);
      final state = container.read(ambientNotifierProvider);
      expect(state.activePhase, isNull);
      expect(state.currentlyPlaying, AmbientTrackId.none);
    });
  });
}
