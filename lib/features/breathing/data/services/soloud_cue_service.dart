import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:path_provider/path_provider.dart';

import 'package:asyndence/features/breathing/data/services/audio_cue_service.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';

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
    if (audioBytes.isEmpty) {
      debugPrint('SoloudCueService.playBytes: empty buffer, skipping');
      return;
    }
    if (!_initialized) {
      debugPrint(
        'SoloudCueService.playBytes: engine not initialized, skipping',
      );
      return;
    }

    // Why disk + loadFile instead of loadMem:
    // flutter_soloud's `loadMem` decodes via dr_mp3 directly from the buffer
    // and chokes on TTS MP3 streams that carry an ID3v2 header — Cartesia
    // and ElevenLabs both produce these. The same bytes play cleanly through
    // Windows MediaFoundation, ffmpeg, and SoLoud's own `loadFile` path.
    // See flutter_soloud issues #174 / #181 / #218. Writing the bytes to a
    // temp file with the correct extension and using `loadFile` is the
    // maintainer-recommended workaround and the format the engine is most
    // robust on.
    File? tempFile;
    try {
      final ext = _detectAudioExtension(audioBytes);
      final dir = await getTemporaryDirectory();
      final ttsDir = Directory(
        '${dir.path}${Platform.pathSeparator}asyndence_tts',
      );
      if (!ttsDir.existsSync()) {
        ttsDir.createSync(recursive: true);
      }
      final fname =
          'tts_${DateTime.now().microsecondsSinceEpoch}_${audioBytes.length}$ext';
      tempFile = File('${ttsDir.path}${Platform.pathSeparator}$fname');
      await tempFile.writeAsBytes(audioBytes, flush: true);

      debugPrint(
        'SoloudCueService.playBytes: bytes=${audioBytes.length} '
        'detected=$ext path=${tempFile.path}',
      );

      final source = await _soloud.loadFile(
        tempFile.path,
        mode: LoadMode.memory,
        autoDispose: true,
      );
      final handle = _soloud.play(source, volume: _volume);
      debugPrint(
        'SoloudCueService.playBytes: playing handle=${handle.id} '
        'volume=$_volume',
      );

      // Schedule temp-file cleanup ~60s out — long enough for any phrase
      // we use to finish playing. SoLoud holds the decoded PCM in memory
      // (LoadMode.memory) so deleting the source file after start is safe.
      final fileToClean = tempFile;
      tempFile = null; // ownership transferred to the cleanup timer
      Timer(const Duration(seconds: 60), () {
        try {
          if (fileToClean.existsSync()) {
            fileToClean.deleteSync();
          }
        } catch (e) {
          debugPrint(
            'SoloudCueService.playBytes: temp cleanup failed: $e',
          );
        }
      });
    } catch (e, st) {
      debugPrint('SoloudCueService.playBytes: failed: $e\n$st');
      if (tempFile != null && tempFile.existsSync()) {
        try {
          tempFile.deleteSync();
        } catch (_) {}
      }
    }
  }

  /// Sniff the file format from the leading magic bytes and return the
  /// matching extension. Falls back to `.bin` so callers always get a path.
  ///
  /// Recognised: MP3 (ID3v2 / MPEG frame sync), WAV (RIFF), OGG (OggS),
  /// FLAC (fLaC).
  String _detectAudioExtension(Uint8List bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0x49 &&
        bytes[1] == 0x44 &&
        bytes[2] == 0x33) {
      return '.mp3'; // ID3v2 — what Cartesia / ElevenLabs return
    }
    if (bytes.length >= 2 && bytes[0] == 0xFF && (bytes[1] & 0xE0) == 0xE0) {
      return '.mp3'; // raw MPEG frame sync
    }
    if (bytes.length >= 4 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46) {
      return '.wav'; // RIFF — Piper local TTS
    }
    if (bytes.length >= 4 &&
        bytes[0] == 0x4F &&
        bytes[1] == 0x67 &&
        bytes[2] == 0x67 &&
        bytes[3] == 0x53) {
      return '.ogg'; // OggS
    }
    if (bytes.length >= 4 &&
        bytes[0] == 0x66 &&
        bytes[1] == 0x4C &&
        bytes[2] == 0x61 &&
        bytes[3] == 0x43) {
      return '.flac';
    }
    return '.bin';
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
