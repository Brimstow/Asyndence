import 'package:fpdart/fpdart.dart';

import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';

/// Contract for the ambient audio channel.
///
/// Implementations own a single logical "now playing" slot. Crossfades are
/// performed inside the engine because they require holding two playback
/// handles and ramping per-handle volume — leaking those concepts to a
/// controller would violate dependency direction.
///
/// All methods that can fail return [Either]. Pure side-effect methods
/// ([setVolume], [pause], [resume], [dispose]) return [Future<void>] because
/// callers always treat them as fire-and-forget.
abstract interface class AmbientAudioEngine {
  /// Initialises the underlying audio runtime. Must be called once before
  /// any playback method. Safe to call repeatedly — subsequent calls are
  /// no-ops.
  Future<Either<Failure, Unit>> initialize();

  /// Starts looping playback of [trackId] from silence at [initialVolume].
  ///
  /// If a track is already playing it is stopped abruptly — for smooth
  /// transitions use [crossfadeTo] instead.
  ///
  /// [AmbientTrackId.none] is a valid input; implementations must treat it
  /// as "stop all playback" without raising an error.
  Future<Either<Failure, Unit>> playLooping(
    AmbientTrackId trackId, {
    required double initialVolume,
  });

  /// Crossfades from the currently playing track to [trackId] over
  /// [duration]. The current handle fades out while the new handle fades
  /// in; both are alive during the overlap window.
  ///
  /// If nothing is currently playing, behaves like [playLooping] with a
  /// fade-in.
  ///
  /// Passing [AmbientTrackId.none] fades out the current track to zero and
  /// stops it.
  Future<Either<Failure, Unit>> crossfadeTo(
    AmbientTrackId trackId, {
    required Duration duration,
    required double targetVolume,
  });

  /// Sets the live volume for the currently playing handle. No-op when
  /// nothing is playing. Volume is clamped to [0.0, 1.0].
  Future<void> setVolume(double volume);

  /// Pauses the current handle, preserving its position. Pairs with
  /// [resume]. Safe to call when nothing is playing.
  Future<void> pause();

  /// Resumes a previously paused handle.
  Future<void> resume();

  /// Fades the current handle to silence over [duration] and stops it.
  /// Used at session end. Safe to call when nothing is playing.
  Future<Either<Failure, Unit>> fadeOutAndStop({required Duration duration});

  /// Releases all engine-owned resources for this channel. Does NOT shut
  /// down the shared SoLoud runtime — the cue channel may still need it.
  Future<void> dispose();
}
