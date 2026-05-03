import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:pulse/core/data/insforge/insforge_config.dart';
import 'package:pulse/core/data/insforge/token_storage.dart';
import 'package:pulse/features/breathing/data/tts_cache.dart';

/// Fetches voice guidance audio from the InsForge TTS proxy edge function.
///
/// Audio is cached locally by text hash so each phrase is only fetched once.
/// Degradation: all methods return null on failure — callers should fall
/// back to text-only instructions.
class VoiceGuidanceService {
  VoiceGuidanceService({
    required InsForgeConfig config,
    required TokenStorage tokenStorage,
    required http.Client httpClient,
    required TtsCache cache,
  })  : _config = config,
        _tokenStorage = tokenStorage,
        _httpClient = httpClient,
        _cache = cache;

  final InsForgeConfig _config;
  final TokenStorage _tokenStorage;
  final http.Client _httpClient;
  final TtsCache _cache;

  static const _timeout = Duration(seconds: 15);

  /// Pre-generate and cache audio for a list of breathing instruction phrases.
  ///
  /// Call this when the user starts a breathing exercise to warm the cache.
  /// Returns the number of phrases successfully cached.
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

  /// Fetches TTS audio for [text]. Returns cached audio if available,
  /// otherwise calls the TTS proxy. Returns null on any failure.
  Future<Uint8List?> fetchAudio(String text) async {
    try {
      // Check cache first.
      final cached = await _cache.get(text);
      if (cached != null) return cached;

      final token = await _tokenStorage.getAccessToken();
      if (token == null) return null;

      final uri = Uri.parse('${_config.baseUrl}/api/functions/tts-proxy');
      final request = http.Request('POST', uri)
        ..headers.addAll({
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'apikey': _config.apiKey,
        })
        ..body = jsonEncode({'text': text});

      final streamedResponse =
          await _httpClient.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) {
        debugPrint(
          'TTS fetch failed (${response.statusCode}): ${response.body}',
        );
        return null;
      }

      final audioBytes = response.bodyBytes;
      if (audioBytes.isEmpty) return null;

      // Cache for future use.
      await _cache.put(text, audioBytes);
      return audioBytes;
    } catch (e) {
      debugPrint('VoiceGuidanceService.fetchAudio error: $e');
      return null;
    }
  }

  /// Clears the local TTS cache.
  Future<void> clearCache() => _cache.clear();

  /// Number of cached TTS entries.
  int get cachedEntryCount => _cache.entryCount;
}
