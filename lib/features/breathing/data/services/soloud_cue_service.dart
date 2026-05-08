import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

import 'package:pulse/features/breathing/data/services/audio_cue_service.dart';
import 'package:pulse/features/breathing/domain/enums/breathing_status.dart';

/// [AudioCueService] implementation backed by `flutter_soloud`.
///
/// Uses the SoLoud C++ audio engine via FFI — no platform channels involved,
/// so it avoids the Flutter Windows "non-platform thread" bug that breaks
/// `just_audio` and `audioplayers` on Windows desktop.
///
/// Pre-loads all WAV assets for low-latency playback. All methods are
/// fire-and-forget safe.
class SoloudCueService implements AudioCueService {
  final SoLoud _soloud = SoLoud.instance;
  final Map<String, AudioSource> _sources = {};
  double _volume = 0.7;
  bool _initialized = false;

  static const _assets = {
    'inhale': 'assets/audio/phase_inhale.wav',
    'exhale': 'assets/audio/phase_exhale.wav',
    'hold': 'assets/audio/phase_hold.wav',
    'start': 'assets/audio/session_start.wav',
    'complete': 'assets/audio/session_complete.wav',
    'wind_down': 'assets/audio/wind_down.wav',
  };

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      await _soloud.init();
    } catch (e) {
      debugPrint('SoloudCueService: failed to init SoLoud engine: $e');
      return;
    }

    for (final entry in _assets.entries) {
      try {
        final source = await _soloud.loadAsset(entry.value);
        _sources[entry.key] = source;
      } catch (e) {
        debugPrint('SoloudCueService: failed to load ${entry.key}: $e');
      }
    }

    _initialized = true;
  }

  @override
  Future<void> playPhaseTransition({
    required BreathingStatus from,
    required BreathingStatus to,
  }) async {
    final key = _keyForTransition(to);
    if (key != null) {
      await _play(key);
    }
  }

  @override
  Future<void> playSessionStart() => _play('start');

  @override
  Future<void> playSessionComplete() => _play('complete');

  @override
  Future<void> playWindDownWarning() => _play('wind_down');

  @override
  Future<void> playBytes(Uint8List audioBytes) async {
    try {
      final source = await _soloud.loadMem(
        'tts_${audioBytes.hashCode}',
        audioBytes,
        mode: LoadMode.memory,
      );
      _soloud.play(source, volume: _volume);
    } catch (e) {
      debugPrint('SoloudCueService: failed to play bytes: $e');
    }
  }

  @override
  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    // Volume is applied per play() call; no need to update loaded sources.
  }

  @override
  Future<void> dispose() async {
    for (final source in _sources.values) {
      try {
        await _soloud.disposeSource(source);
      } catch (e) {
        debugPrint('SoloudCueService: failed to dispose source: $e');
      }
    }
    _sources.clear();

    try {
      _soloud.deinit();
    } catch (e) {
      debugPrint('SoloudCueService: failed to deinit SoLoud: $e');
    }

    _initialized = false;
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<void> _play(String key) async {
    try {
      final source = _sources[key];
      if (source == null) return;
      _soloud.play(source, volume: _volume);
    } catch (e) {
      debugPrint('SoloudCueService: failed to play $key: $e');
    }
  }

  String? _keyForTransition(BreathingStatus to) => switch (to) {
        BreathingStatus.inhaling => 'inhale',
        BreathingStatus.exhaling => 'exhale',
        BreathingStatus.holdingFull || BreathingStatus.holdingEmpty => 'hold',
        BreathingStatus.completed => 'complete',
        _ => null,
      };
}
