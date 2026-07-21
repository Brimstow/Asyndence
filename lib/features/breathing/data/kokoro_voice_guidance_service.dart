import 'package:flutter/foundation.dart';

import 'package:asyndence/features/breathing/data/tts_cache.dart';
import 'package:asyndence/features/breathing/data/voice_guidance_service.dart';

/// On-device Kokoro 82M v1.0 ONNX TTS — **stub implementation**.
///
/// This is the wiring scaffold for the Kokoro-on-device voice path. The
/// real ONNX inference is intentionally not implemented yet because it
/// requires:
///
/// 1. Adding `onnxruntime_v2: ^1.23.2+1` to `pubspec.yaml`.
/// 2. Bumping iOS deployment target to 16.0 and macOS to 14.0.
/// 3. Adding `-keep class ai.onnxruntime.** { *; }` to Android proguard rules.
/// 4. A G2P (text → phoneme) pipeline (Dart port of `misaki`, OR pre-baked
///    phoneme arrays for the fixed Asyndence cue vocabulary shipped as assets).
/// 5. A model-download service for `model_q8f16.onnx` (86 MB) hosted on
///    Insforge storage with sha256 verification on first launch.
/// 6. Plumbing of CoreML (iOS) / NNAPI (Android) / DirectML (Windows)
///    execution providers via `sessionOptions.appendDefaultProviders()`.
///
/// Tracked separately in `docs/specs/kokoro-on-device-tts.md`.
///
/// Until that lands, [fetchAudio] returns `null` so the breathing flow
/// falls back to text-only / silent operation. The class still implements
/// the full [VoiceGuidanceService] surface so the provider dropdown wiring,
/// settings persistence, and provider switch in `main.dart` can be exercised
/// end-to-end today.
///
/// Cache keys are namespaced with the `kokoro:` prefix so once the real
/// implementation lands, audio cached by this service is isolated from
/// the other providers in [TtsCache].
class KokoroVoiceGuidanceService implements VoiceGuidanceService {
  KokoroVoiceGuidanceService({
    required TtsCache cache,
    String? modelPath,
  })  : _cache = cache,
        _modelPath = modelPath;

  // ignore: unused_field — reserved for the real ONNX implementation.
  final TtsCache _cache;
  // ignore: unused_field — reserved for the real ONNX implementation.
  final String? _modelPath;

  static const _cachePrefix = 'kokoro:';

  // ignore: unused_element — reserved for the real ONNX implementation.
  String _cacheKey(String text) => '$_cachePrefix$text';

  @override
  Future<int> preloadPhrases(List<String> phrases) async {
    debugPrint(
      'KokoroVoiceGuidanceService: stub — preload skipped '
      '(${phrases.length} phrases)',
    );
    return 0;
  }

  @override
  Future<Uint8List?> fetchAudio(String text) async {
    debugPrint(
      'KokoroVoiceGuidanceService: stub — returning null for "$text". '
      'See docs/specs/four-way-tts-coexistence.md for integration plan.',
    );
    return null;
  }

  @override
  Future<void> clearCache() => _cache.clear();

  @override
  int get cachedEntryCount => _cache.entryCount;
}
