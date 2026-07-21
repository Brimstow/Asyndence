import 'dart:typed_data';

import 'package:asyndence/features/breathing/data/services/audio_cue_service.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';

/// No-op [AudioCueService] for tests and environments without audio.
class NoopAudioCueService implements AudioCueService {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> playPhaseTransition({
    required BreathingStatus from,
    required BreathingStatus to,
  }) async {}

  @override
  Future<void> playSessionStart() async {}

  @override
  Future<void> playSessionComplete() async {}

  @override
  Future<void> playWindDownWarning() async {}

  @override
  Future<void> playBytes(Uint8List audioBytes) async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> dispose() async {}
}
