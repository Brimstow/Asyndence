import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:asyndence/features/breathing/data/tts_cache.dart';
import 'package:asyndence/features/breathing/data/voice_guidance_service.dart';

/// Direct Cartesia Sonic-3.5 TTS client for owner/debug A/B testing.
///
/// Calls the Cartesia HTTP API directly — bypasses the InsForge tts-proxy
/// edge function. Requires `CARTESIA_API_KEY` to be passed as a
/// `--dart-define`:
///
/// ```
/// flutter run --dart-define=CARTESIA_API_KEY=sk_...
/// ```
///
/// Cache keys are namespaced with the `cartesia:` prefix so audio cached
/// by this service does not collide with other providers' caches in
/// [TtsCache].
class CartesiaVoiceGuidanceService implements VoiceGuidanceService {
  CartesiaVoiceGuidanceService({
    required http.Client httpClient,
    required TtsCache cache,
    String? voiceId,
    String modelId = 'sonic-3.5',
  })  : _httpClient = httpClient,
        _cache = cache,
        _voiceId = voiceId ?? _defaultVoiceId,
        _modelId = modelId;

  final http.Client _httpClient;
  final TtsCache _cache;
  final String _voiceId;
  final String _modelId;

  static const _apiKey = String.fromEnvironment('CARTESIA_API_KEY');
  static const _endpoint = 'https://api.cartesia.ai/tts/bytes';
  static const _cartesiaVersion = '2026-03-01';
  static const _timeout = Duration(seconds: 15);

  // Last-resort fallback when no `voiceId` is passed to the constructor.
  // The provider wiring (voice_providers.dart kDefaultCartesiaVoiceId) is
  // the single source of truth for the active default. This constant only
  // protects against accidental construction without an explicit voice and
  // should NEVER be the value users actually hear in production.
  static const _defaultVoiceId = 'dc30854e-e398-4579-9dc8-16f6cb2c19b9';

  // Cache namespace includes a per-voice tag so swapping the active voice
  // never replays cached bytes from a previous voice. History:
  // cartesia: → cartesia-mp3: (WAV→MP3) → cartesia-mp3-v3:<voice8>:.
  static const _cacheNamespace = 'cartesia-mp3-v3';

  String get _voiceTag =>
      _voiceId.length < 8 ? _voiceId : _voiceId.substring(0, 8);
  String _cacheKey(String text) => '$_cacheNamespace:$_voiceTag:$text';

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
      debugPrint(
        'CartesiaVoiceGuidanceService: CARTESIA_API_KEY not set '
        '(pass via --dart-define=CARTESIA_API_KEY=...)',
      );
      return null;
    }

    try {
      final key = _cacheKey(text);
      final cached = await _cache.get(key);
      if (cached != null) {
        debugPrint('CartesiaVoiceGuidanceService: cache hit for "$text"');
        return cached;
      }

      debugPrint(
        'CartesiaVoiceGuidanceService: synthesizing "$text" via $_modelId',
      );

      final response = await _httpClient
          .post(
            Uri.parse(_endpoint),
            headers: {
              'X-API-Key': _apiKey,
              'Cartesia-Version': _cartesiaVersion,
              'Content-Type': 'application/json',
              'Accept': 'audio/mpeg',
            },
            body: jsonEncode({
              'model_id': _modelId,
              'transcript': text,
              'voice': {
                'mode': 'id',
                'id': _voiceId,
              },
              // MP3, not WAV: Cartesia's `/tts/bytes` returns a streaming
              // WAV with the RIFF and `data` chunk-size fields left as
              // 0xFFFFFFFF (the streaming sentinel). Strict decoders such
              // as SoLoud — used by SoloudCueService for in-app playback —
              // reject those files as malformed and produce no audio.
              // MP3 has no length-in-header field, so the streaming bytes
              // are immediately playable end-to-end.
              'output_format': {
                'container': 'mp3',
                'sample_rate': 44100,
                'bit_rate': 128000,
              },
              'language': 'en',
            }),
          )
          .timeout(_timeout);

      debugPrint(
        'CartesiaVoiceGuidanceService: response status=${response.statusCode}, '
        'len=${response.bodyBytes.length}',
      );

      if (response.statusCode != 200) {
        debugPrint(
          'CartesiaVoiceGuidanceService: TTS failed (${response.statusCode}): '
          '${response.body}',
        );
        return null;
      }

      final audioBytes = response.bodyBytes;
      if (audioBytes.isEmpty) {
        debugPrint('CartesiaVoiceGuidanceService: empty audio response');
        return null;
      }

      await _cache.put(key, audioBytes);
      debugPrint(
        'CartesiaVoiceGuidanceService: cached ${audioBytes.length} bytes '
        'for "$text"',
      );
      return audioBytes;
    } catch (e) {
      debugPrint('CartesiaVoiceGuidanceService.fetchAudio error: $e');
      return null;
    }
  }

  @override
  Future<void> clearCache() => _cache.clear();

  @override
  int get cachedEntryCount => _cache.entryCount;
}
