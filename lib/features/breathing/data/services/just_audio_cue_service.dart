// `StreamAudioSource`/`StreamAudioResponse` are flagged experimental upstream
// (just_audio). They are stable in practice and used only by the dormant
// just_audio cue path on desktop (SoLoud is the active cue path). Suppress
// until upstream promotes them out of @experimental.
// ignore_for_file: experimental_member_use

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import 'package:asyndence/features/breathing/data/services/audio_cue_service.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';

/// [AudioCueService] implementation backed by `just_audio`.
///
/// Pre-loads all WAV assets into a pool of [AudioPlayer] instances for
/// low-latency playback. All methods are fire-and-forget safe.
class JustAudioCueService implements AudioCueService {
  final Map<String, AudioPlayer> _players = {};
  AudioPlayer? _bytesPlayer;
  double _volume = 0.7;
  bool _initialized = false;

  static const _assetPrefix = 'assets/audio';
  static const _assets = {
    'inhale': '$_assetPrefix/phase_inhale.wav',
    'exhale': '$_assetPrefix/phase_exhale.wav',
    'hold': '$_assetPrefix/phase_hold.wav',
    'start': '$_assetPrefix/session_start.wav',
    'complete': '$_assetPrefix/session_complete.wav',
    'wind_down': '$_assetPrefix/wind_down.wav',
  };

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    for (final entry in _assets.entries) {
      try {
        final player = AudioPlayer();
        await player.setAsset(entry.value);
        await player.setVolume(_volume);
        _players[entry.key] = player;
      } catch (e) {
        debugPrint('JustAudioCueService: failed to load ${entry.key}: $e');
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
      _bytesPlayer ??= AudioPlayer();
      await _bytesPlayer!.setAudioSource(
        BytesAudioSource(audioBytes, contentType: 'audio/mpeg'),
      );
      await _bytesPlayer!.setVolume(_volume);
      await _bytesPlayer!.play();
    } catch (e) {
      debugPrint('JustAudioCueService: failed to play bytes: $e');
    }
  }

  @override
  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    for (final player in _players.values) {
      try {
        await player.setVolume(_volume);
      } catch (e) {
        debugPrint('JustAudioCueService: failed to set volume: $e');
      }
    }
  }

  @override
  Future<void> dispose() async {
    for (final player in _players.values) {
      try {
        await player.dispose();
      } catch (e) {
        debugPrint('JustAudioCueService: failed to dispose player: $e');
      }
    }
    _players.clear();
    try {
      await _bytesPlayer?.dispose();
    } catch (e) {
      debugPrint('JustAudioCueService: failed to dispose bytes player: $e');
    }
    _bytesPlayer = null;
    _initialized = false;
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<void> _play(String key) async {
    try {
      final player = _players[key];
      if (player == null) return;

      await player.seek(Duration.zero);
      await player.play();
    } catch (e) {
      debugPrint('JustAudioCueService: failed to play $key: $e');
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

/// Custom [StreamAudioSource] for playing raw audio bytes via just_audio.
///
/// Used by [JustAudioCueService.playBytes] for TTS voice guidance playback.
class BytesAudioSource extends StreamAudioSource {
  BytesAudioSource(this._bytes, {String contentType = 'audio/mpeg'})
      : _contentType = contentType;

  final Uint8List _bytes;
  final String _contentType;

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    final s = start ?? 0;
    final e = end ?? _bytes.length;
    return StreamAudioResponse(
      sourceLength: _bytes.length,
      contentLength: e - s,
      offset: s,
      stream: Stream.value(_bytes.sublist(s, e)),
      contentType: _contentType,
    );
  }
}
