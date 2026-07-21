import 'package:fpdart/fpdart.dart';

import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';
import 'package:asyndence/features/ambient_sound/infrastructure/ambient_audio_engine.dart';

/// No-op [AmbientAudioEngine] for tests, headless environments, and any
/// platform where the SoLoud runtime is unavailable.
///
/// Tracks the last requested track and volume in memory so unit tests can
/// assert call patterns without bringing up audio hardware.
class NoopAmbientEngine implements AmbientAudioEngine {
  AmbientTrackId _lastRequested = AmbientTrackId.none;
  double _volume = 0;
  bool _paused = false;
  bool _initialized = false;

  /// Last track passed to [playLooping] or [crossfadeTo]. Defaults to
  /// [AmbientTrackId.none] before any playback.
  AmbientTrackId get lastRequestedTrack => _lastRequested;

  /// Last value passed to [setVolume] / [playLooping] / [crossfadeTo].
  double get currentVolume => _volume;

  /// Whether [pause] has been called since the last [resume].
  bool get isPaused => _paused;

  /// Whether [initialize] has been called.
  bool get isInitialized => _initialized;

  @override
  Future<Either<Failure, Unit>> initialize() async {
    _initialized = true;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> playLooping(
    AmbientTrackId trackId, {
    required double initialVolume,
  }) async {
    _lastRequested = trackId;
    _volume = initialVolume.clamp(0.0, 1.0);
    _paused = false;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> crossfadeTo(
    AmbientTrackId trackId, {
    required Duration duration,
    required double targetVolume,
  }) async {
    _lastRequested = trackId;
    _volume = targetVolume.clamp(0.0, 1.0);
    _paused = false;
    return const Right(unit);
  }

  @override
  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
  }

  @override
  Future<void> pause() async {
    _paused = true;
  }

  @override
  Future<void> resume() async {
    _paused = false;
  }

  @override
  Future<Either<Failure, Unit>> fadeOutAndStop({
    required Duration duration,
  }) async {
    _lastRequested = AmbientTrackId.none;
    _volume = 0;
    return const Right(unit);
  }

  @override
  Future<void> dispose() async {
    _initialized = false;
    _lastRequested = AmbientTrackId.none;
    _volume = 0;
    _paused = false;
  }
}
