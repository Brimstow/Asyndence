import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:asyndence/features/breathing/data/tts_cache.dart';
import 'package:asyndence/features/breathing/data/voice_guidance_service.dart';

/// Direct ElevenLabs TTS client for owner/debug use.
///
/// Bypasses the InsForge tts-proxy edge function and calls ElevenLabs
/// directly — no user authentication required. Intended for app owner
/// local testing only. Never use in production builds.
///
/// Requires `ELEVENLABS_API_KEY` to be passed as a `--dart-define`:
/// ```
/// flutter run --dart-define=ELEVENLABS_API_KEY=sk_...
/// ```
class OwnerVoiceGuidanceService implements VoiceGuidanceService {
  OwnerVoiceGuidanceService({
    required http.Client httpClient,
    required TtsCache cache,
  })  : _httpClient = httpClient,
        _cache = cache;

  final http.Client _httpClient;
  final TtsCache _cache;

  static const _apiKey = String.fromEnvironment('ELEVENLABS_API_KEY');
  static const _voiceId = '21m00Tcm4TlvDq8ikWAM'; // Rachel — calm, clear
  static const _timeout = Duration(seconds: 15);
  static const _cachePrefix = 'elevenlabs-direct:';

  String _cacheKey(String text) => '$_cachePrefix$text';

  @override
  Future<int> preloadPhrases(List<String> phrases) async {
    var cached = 0;
    for (final phrase in phrases) {
      if (_cache.contains(_cacheKey(phrase))) {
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
    if (_apiKey.isEmpty) {
      debugPrint('OwnerVoiceGuidanceService: ELEVENLABS_API_KEY not set');
      return null;
    }

    final key = _cacheKey(text);
    try {
      final cached = await _cache.get(key);
      if (cached != null) {
        debugPrint('OwnerVoiceGuidanceService: cache hit for "$text"');
        return cached;
      }

      debugPrint(
          'OwnerVoiceGuidanceService: calling ElevenLabs directly for "$text"');

      final uri = Uri.parse(
        'https://api.elevenlabs.io/v1/text-to-speech/$_voiceId',
      );
      final response = await _httpClient
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'xi-api-key': _apiKey,
              'Accept': 'audio/mpeg',
            },
            body: jsonEncode({
              'text': text,
              'model_id': 'eleven_turbo_v2_5',
              'voice_settings': {
                'stability': 0.75,
                'similarity_boost': 0.75,
                'style': 0.3,
              },
            }),
          )
          .timeout(_timeout);

      debugPrint(
        'OwnerVoiceGuidanceService: response status=${response.statusCode}, len=${response.bodyBytes.length}',
      );

      if (response.statusCode != 200) {
        debugPrint(
          'OwnerVoiceGuidanceService: TTS failed (${response.statusCode}): ${response.body}',
        );
        return null;
      }

      final audioBytes = response.bodyBytes;
      if (audioBytes.isEmpty) {
        debugPrint('OwnerVoiceGuidanceService: empty audio response');
        return null;
      }

      await _cache.put(key, audioBytes);
      debugPrint(
        'OwnerVoiceGuidanceService: cached ${audioBytes.length} bytes for "$text"',
      );
      return audioBytes;
    } catch (e) {
      debugPrint('OwnerVoiceGuidanceService.fetchAudio error: $e');
      return null;
    }
  }

  @override
  Future<void> clearCache() => _cache.clear();

  @override
  int get cachedEntryCount => _cache.entryCount;
}
