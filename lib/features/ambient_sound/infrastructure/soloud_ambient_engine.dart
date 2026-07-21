import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:fpdart/fpdart.dart';

import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/ambient_sound/domain/entities/ambient_track.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';
import 'package:asyndence/features/ambient_sound/infrastructure/ambient_audio_engine.dart';

/// `flutter_soloud`-backed [AmbientAudioEngine].
///
/// Holds at most two playback handles at any moment — the outgoing handle
/// (fading down) and the incoming handle (fading up). Sources are cached
/// per [AmbientTrackId] so successive plays don't re-decode the OGG.
///
/// The shared [SoLoud] runtime is also used by the cue / TTS channel, so
/// this engine never calls `deinit()` — only the app-level shutdown does.
class SoLoudAmbientEngine implements AmbientAudioEngine {
  SoLoudAmbientEngine({SoLoud? soloud}) : _soloud = soloud ?? SoLoud.instance;

  final SoLoud _soloud;
  final Map<AmbientTrackId, AudioSource> _sources = {};

  AmbientTrackId _currentTrack = AmbientTrackId.none;
  SoundHandle? _currentHandle;

  bool _initialized = false;

  @override
  Future<Either<Failure, Unit>> initialize() async {
    if (_initialized) return const Right(unit);

    try {
      // The shared runtime may already have been initialised by
      // SoloudCueService at app boot. SoLoud.init() is idempotent in that
      // case (returns immediately when already initialised) but we still
      // guard with try/catch for safety.
      if (!_soloud.isInitialized) {
        await _soloud.init();
      }
      _initialized = true;
      return const Right(unit);
    } on Object catch (e) {
      debugPrint('SoLoudAmbientEngine: initialize failed: $e');
      return Left(AudioEngineFailure(
        operation: 'initialize',
        detail: e.toString(),
      ));
    }
  }

  @override
  Future<Either<Failure, Unit>> playLooping(
    AmbientTrackId trackId, {
    required double initialVolume,
  }) async {
    if (!_initialized) {
      return const Left(AudioEngineFailure(
        operation: 'playLooping',
        detail: 'engine not initialized',
      ));
    }

    // Stop any in-flight handle before starting fresh.
    await _stopCurrent();

    if (trackId == AmbientTrackId.none) {
      _currentTrack = AmbientTrackId.none;
      return const Right(unit);
    }

    final loadResult = await _ensureSourceLoaded(trackId);
    return loadResult.flatMap((source) {
      try {
        final clamped = initialVolume.clamp(0.0, 1.0);
        final handle = _soloud.play(source, volume: clamped, looping: true);
        _currentHandle = handle;
        _currentTrack = trackId;
        return const Right(unit);
      } on Object catch (e) {
        debugPrint('SoLoudAmbientEngine: play failed: $e');
        return Left(AudioPlaybackFailure(
          operation: 'play',
          detail: e.toString(),
        ));
      }
    });
  }

  @override
  Future<Either<Failure, Unit>> crossfadeTo(
    AmbientTrackId trackId, {
    required Duration duration,
    required double targetVolume,
  }) async {
    if (!_initialized) {
      return const Left(AudioEngineFailure(
        operation: 'crossfadeTo',
        detail: 'engine not initialized',
      ));
    }

    // Same track already playing — just retarget the volume gracefully.
    if (trackId == _currentTrack && _currentHandle != null) {
      final clamped = targetVolume.clamp(0.0, 1.0);
      _safeFade(_currentHandle!, clamped, duration);
      return const Right(unit);
    }

    final outgoing = _currentHandle;

    // Fade-out path (target = silence).
    if (trackId == AmbientTrackId.none) {
      if (outgoing != null) {
        _safeFade(outgoing, 0, duration);
        _scheduleStop(outgoing, duration);
      }
      _currentHandle = null;
      _currentTrack = AmbientTrackId.none;
      return const Right(unit);
    }

    // Fade-in path (no current handle).
    final loadResult = await _ensureSourceLoaded(trackId);
    return loadResult.flatMap((source) {
      try {
        final clamped = targetVolume.clamp(0.0, 1.0);
        final incoming = _soloud.play(source, volume: 0, looping: true);
        _safeFade(incoming, clamped, duration);

        if (outgoing != null) {
          _safeFade(outgoing, 0, duration);
          _scheduleStop(outgoing, duration);
        }

        _currentHandle = incoming;
        _currentTrack = trackId;
        return const Right(unit);
      } on Object catch (e) {
        debugPrint('SoLoudAmbientEngine: crossfade failed: $e');
        return Left(AudioPlaybackFailure(
          operation: 'crossfade',
          detail: e.toString(),
        ));
      }
    });
  }

  @override
  Future<void> setVolume(double volume) async {
    final clamped = volume.clamp(0.0, 1.0);
    final handle = _currentHandle;
    if (handle == null) return;
    try {
      _soloud.setVolume(handle, clamped);
    } on Object catch (e) {
      debugPrint('SoLoudAmbientEngine: setVolume failed: $e');
    }
  }

  @override
  Future<void> pause() async {
    final handle = _currentHandle;
    if (handle == null) return;
    try {
      _soloud.setPause(handle, true);
    } on Object catch (e) {
      debugPrint('SoLoudAmbientEngine: pause failed: $e');
    }
  }

  @override
  Future<void> resume() async {
    final handle = _currentHandle;
    if (handle == null) return;
    try {
      _soloud.setPause(handle, false);
    } on Object catch (e) {
      debugPrint('SoLoudAmbientEngine: resume failed: $e');
    }
  }

  @override
  Future<Either<Failure, Unit>> fadeOutAndStop({
    required Duration duration,
  }) async {
    final handle = _currentHandle;
    if (handle == null) {
      _currentTrack = AmbientTrackId.none;
      return const Right(unit);
    }
    try {
      _safeFade(handle, 0, duration);
      _scheduleStop(handle, duration);
      _currentHandle = null;
      _currentTrack = AmbientTrackId.none;
      return const Right(unit);
    } on Object catch (e) {
      debugPrint('SoLoudAmbientEngine: fadeOutAndStop failed: $e');
      return Left(AudioPlaybackFailure(
        operation: 'fadeOutAndStop',
        detail: e.toString(),
      ));
    }
  }

  @override
  Future<void> dispose() async {
    await _stopCurrent();
    for (final source in _sources.values) {
      try {
        await _soloud.disposeSource(source);
      } on Object catch (e) {
        debugPrint('SoLoudAmbientEngine: disposeSource failed: $e');
      }
    }
    _sources.clear();
    // Intentionally NOT calling _soloud.deinit() — the runtime is shared
    // with SoloudCueService.
    _initialized = false;
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<Either<Failure, AudioSource>> _ensureSourceLoaded(
    AmbientTrackId trackId,
  ) async {
    final cached = _sources[trackId];
    if (cached != null) return Right(cached);

    final track = AmbientTrack.fromId(trackId);
    if (track.assetPath.isEmpty) {
      return Left(AssetLoadFailure(
        assetPath: '<empty>',
        detail: 'Track ${trackId.name} has no asset path',
      ));
    }

    try {
      final source = await _soloud.loadAsset(track.assetPath);
      _sources[trackId] = source;
      return Right(source);
    } on Object catch (e) {
      debugPrint(
        'SoLoudAmbientEngine: loadAsset failed for ${track.assetPath}: $e',
      );
      return Left(AssetLoadFailure(
        assetPath: track.assetPath,
        detail: e.toString(),
      ));
    }
  }

  Future<void> _stopCurrent() async {
    final handle = _currentHandle;
    _currentHandle = null;
    if (handle == null) return;
    try {
      await _soloud.stop(handle);
    } on Object catch (e) {
      debugPrint('SoLoudAmbientEngine: stop failed: $e');
    }
  }

  void _safeFade(SoundHandle handle, double target, Duration duration) {
    try {
      _soloud.fadeVolume(handle, target, duration);
    } on Object catch (e) {
      debugPrint('SoLoudAmbientEngine: fadeVolume failed: $e');
    }
  }

  /// Stops [handle] after [duration] elapses (i.e. once the fade-out has
  /// completed). Wrapped in try/catch because the handle may already be
  /// invalid by then.
  void _scheduleStop(SoundHandle handle, Duration duration) {
    Timer(duration, () async {
      try {
        if (_soloud.isInitialized && _soloud.getIsValidVoiceHandle(handle)) {
          await _soloud.stop(handle);
        }
      } on Object catch (e) {
        debugPrint('SoLoudAmbientEngine: scheduled stop failed: $e');
      }
    });
  }
}
