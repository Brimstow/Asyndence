import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import 'package:pulse/features/breathing/data/tts_cache.dart';
import 'package:pulse/features/breathing/data/voice_guidance_service.dart';

/// Local Piper TTS client for offline voice guidance.
///
/// Calls the Piper executable directly — no network, no API keys, no
/// subscription. Intended for debug/local use and as a fallback.
///
/// Requires Piper binary and a voice model (ONNX) to be available at the
/// paths provided to the constructor.
class PiperVoiceGuidanceService implements VoiceGuidanceService {
  PiperVoiceGuidanceService({
    required String piperExePath,
    required String modelPath,
    required TtsCache cache,
    double lengthScale = 1.0,
  })  : _piperExePath = piperExePath,
        _modelPath = modelPath,
        _cache = cache,
        _lengthScale = lengthScale;

  final String _piperExePath;
  final String _modelPath;
  final TtsCache _cache;
  final double _lengthScale;

  static const _timeout = Duration(seconds: 10);

  @override
  Future<int> preloadPhrases(List<String> phrases) async {
    var cached = 0;
    for (final phrase in phrases) {
      if (_cache.contains(phrase)) {
        cached++;
        continue;
      }
      final audio = await fetchAudio(phrase);
      if (audio != null) cached++;
    }
    return cached;
  }

  @override
  Future<Uint8List?> fetchAudio(String text) async {
    try {
      final cached = await _cache.get(text);
      if (cached != null) {
        debugPrint('PiperVoiceGuidanceService: cache hit for "$text"');
        return cached;
      }

      debugPrint('PiperVoiceGuidanceService: synthesizing "$text"');

      if (!File(_piperExePath).existsSync()) {
        debugPrint(
            'PiperVoiceGuidanceService: piper.exe not found at $_piperExePath');
        return null;
      }
      if (!File(_modelPath).existsSync()) {
        debugPrint('PiperVoiceGuidanceService: model not found at $_modelPath');
        return null;
      }

      final tempDir = Directory.systemTemp.createTempSync('pulse_piper_');
      final outputPath = '${tempDir.path}${Platform.pathSeparator}out.wav';

      final process = await Process.start(
        _piperExePath,
        [
          '--model',
          _modelPath,
          '--output_file',
          outputPath,
          '--length_scale',
          '$_lengthScale',
        ],
        runInShell: false,
      );

      process.stdin.writeln(text);
      await process.stdin.close();

      final exitCode = await process.exitCode.timeout(_timeout);

      if (exitCode != 0) {
        final stderr = await process.stderr
            .transform(const SystemEncoding().decoder)
            .join();
        debugPrint(
            'PiperVoiceGuidanceService: piper exited with $exitCode, stderr: $stderr');
        tempDir.deleteSync(recursive: true);
        return null;
      }

      final outputFile = File(outputPath);
      if (!outputFile.existsSync()) {
        debugPrint('PiperVoiceGuidanceService: output file not created');
        tempDir.deleteSync(recursive: true);
        return null;
      }

      final audioBytes = await outputFile.readAsBytes();
      tempDir.deleteSync(recursive: true);

      if (audioBytes.isEmpty) {
        debugPrint('PiperVoiceGuidanceService: empty audio output');
        return null;
      }

      await _cache.put(text, audioBytes);
      debugPrint(
        'PiperVoiceGuidanceService: cached ${audioBytes.length} bytes for "$text"',
      );
      return audioBytes;
    } catch (e) {
      debugPrint('PiperVoiceGuidanceService.fetchAudio error: $e');
      return null;
    }
  }

  @override
  Future<void> clearCache() => _cache.clear();

  @override
  int get cachedEntryCount => _cache.entryCount;
}
