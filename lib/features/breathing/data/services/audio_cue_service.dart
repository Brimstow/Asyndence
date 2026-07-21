import 'dart:typed_data';

import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';

/// Abstract interface for playing audio cues during breathing exercises.
///
/// Implementations must be safe to call from synchronous code (fire-and-forget).
/// All methods are no-throw — failures are logged, never propagated.
abstract class AudioCueService {
  /// Pre-load all audio assets. Call once during app initialization.
  Future<void> initialize();

  /// Play the appropriate cue for a phase transition.
  ///
  /// [from] is the previous status, [to] is the new status.
  /// Implementations decide which sound to play based on the transition.
  Future<void> playPhaseTransition({
    required BreathingStatus from,
    required BreathingStatus to,
  });

  /// Play the session start cue.
  Future<void> playSessionStart();

  /// Play the session complete cue.
  Future<void> playSessionComplete();

  /// Play the wind-down warning cue (approaching break).
  Future<void> playWindDownWarning();

  /// Play raw audio bytes (e.g. TTS MP3 from [VoiceGuidanceService]).
  ///
  /// Used for voice guidance playback. Fire-and-forget safe.
  Future<void> playBytes(Uint8List audioBytes);

  /// Set the playback volume (0.0 = mute, 1.0 = full).
  Future<void> setVolume(double volume);

  /// Release all audio resources.
  Future<void> dispose();
}
