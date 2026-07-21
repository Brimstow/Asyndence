import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:asyndence/core/data/insforge/insforge_config.dart';
import 'package:asyndence/core/data/insforge/token_storage.dart';
import 'package:asyndence/features/breathing/data/tts_cache.dart';

/// Fetches voice guidance audio from the InsForge TTS proxy edge function.
///
/// Audio is cached locally by text hash so each phrase is only fetched once.
/// Degradation: all methods return null on failure — callers should fall
/// back to text-only instructions.
///
/// The [provider] parameter selects the backend TTS engine on the proxy:
///   - `"elevenlabs"` (default, back-compat) — ElevenLabs Turbo v2.5
///   - `"cartesia"` — Cartesia Sonic-3.5
///
/// Cache keys are namespaced per provider so swapping providers does not
/// return stale audio of the wrong voice.
class VoiceGuidanceService {
  VoiceGuidanceService({
    required InsForgeConfig config,
    required TokenStorage tokenStorage,
    required http.Client httpClient,
    required TtsCache cache,
    String provider = 'elevenlabs',
    String? voiceId,
  })  : _config = config,
        _tokenStorage = tokenStorage,
        _httpClient = httpClient,
        _cache = cache,
        _provider = provider,
        _voiceId = voiceId;

  final InsForgeConfig _config;
  final TokenStorage _tokenStorage;
  final http.Client _httpClient;
  final TtsCache _cache;
  final String _provider;

  /// Voice identifier passed through to the proxy as `body.voiceId`.
  ///
  /// When non-null, the proxy uses this voice instead of its server-side
  /// fallback. The provider wiring is the single source of truth (see
  /// [voice_providers.dart] kDefaultCartesiaVoiceId) until the user-facing
  /// dropdown lands per docs/specs/voice-selection-tiered.md.
  final String? _voiceId;

  static const _timeout = Duration(seconds: 15);

  /// Cache keys are namespaced per provider AND per voice so swapping the
  /// active voice never replays cached bytes from another voice.
  ///
  /// The Cartesia namespace carries an `-mp3` suffix because the output
  /// format was migrated from streaming WAV (broken on SoLoud) to MP3;
  /// the suffix isolates any stale, unplayable WAV bytes from earlier runs.
  String _cacheKey(String text) {
    final ns = _provider == 'cartesia' ? 'cartesia-mp3' : _provider;
    final voiceTag = _voiceId == null
        ? 'default'
        : _voiceId.substring(0, _voiceId.length < 8 ? _voiceId.length : 8);
    return '$ns:$voiceTag:$text';
  }

  /// Pre-generate and cache audio for a list of breathing instruction phrases.
  ///
  /// Call this when the user starts a breathing exercise to warm the cache.
  /// Returns the number of phrases successfully cached.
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

  /// Fetches TTS audio for [text]. Returns cached audio if available,
  /// otherwise calls the TTS proxy. Returns null on any failure.
  Future<Uint8List?> fetchAudio(String text) async {
    try {
      // Check cache first (namespaced by provider).
      final cached = await _cache.get(_cacheKey(text));
      if (cached != null) return cached;

      final token = await _tokenStorage.getAccessToken();
      if (token == null) return null;

      // InsForge edge functions are exposed at `/functions/<slug>`, not
      // `/api/functions/<slug>`. The `/api/` prefix causes a 404 from the
      // gateway. See docs/specs and prior pitfall note.
      final uri = Uri.parse('${_config.baseUrl}/functions/tts-proxy');
      final request = http.Request('POST', uri)
        ..headers.addAll({
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'apikey': _config.apiKey,
        })
        ..body = jsonEncode({
          'text': text,
          'provider': _provider,
          if (_voiceId != null) 'voiceId': _voiceId,
        });

      final streamedResponse =
          await _httpClient.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) {
        debugPrint(
          'TTS fetch failed [$_provider] (${response.statusCode}): ${response.body}',
        );
        return null;
      }

      final audioBytes = response.bodyBytes;
      if (audioBytes.isEmpty) return null;

      // Cache for future use (namespaced by provider).
      await _cache.put(_cacheKey(text), audioBytes);
      return audioBytes;
    } catch (e) {
      debugPrint('VoiceGuidanceService.fetchAudio [$_provider] error: $e');
      return null;
    }
  }

  /// Clears the local TTS cache.
  Future<void> clearCache() => _cache.clear();

  /// Number of cached TTS entries.
  int get cachedEntryCount => _cache.entryCount;
}
