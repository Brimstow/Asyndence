import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';

import 'package:asyndence/core/data/insforge/insforge_config.dart';
import 'package:asyndence/core/data/insforge/token_storage.dart';
import 'package:asyndence/features/breathing/data/tts_cache.dart';
import 'package:asyndence/features/breathing/data/voice_guidance_service.dart';

class MockTokenStorage extends Mock implements TokenStorage {}

void main() {
  late MockTokenStorage tokenStorage;
  late TtsCache cache;
  late Directory tempDir;
  const config = InsForgeConfig(
    baseUrl: 'https://test.insforge.app',
    apiKey: 'test-key',
  );

  setUp(() async {
    tokenStorage = MockTokenStorage();
    when(() => tokenStorage.getAccessToken())
        .thenAnswer((_) async => 'test-token');
    tempDir = await Directory.systemTemp.createTemp('voice_test_');
    cache = TtsCache(cacheDir: tempDir);
    await cache.initialize();
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  VoiceGuidanceService createService(http.Client client) =>
      VoiceGuidanceService(
        config: config,
        tokenStorage: tokenStorage,
        httpClient: client,
        cache: cache,
      );

  group('VoiceGuidanceService', () {
    test('fetchAudio returns audio bytes on success', () async {
      final audioBytes = Uint8List.fromList([0xFF, 0xFB, 0x90, 0x00]);
      final client = MockClient(
        (_) async => http.Response.bytes(audioBytes, 200),
      );

      final service = createService(client);
      final result = await service.fetchAudio('Breathe in');

      expect(result, isNotNull);
      expect(result, audioBytes);
    });

    test('fetchAudio caches audio on first fetch', () async {
      final audioBytes = Uint8List.fromList([0xFF, 0xFB, 0x90, 0x00]);
      var callCount = 0;
      final client = MockClient((_) async {
        callCount++;
        return http.Response.bytes(audioBytes, 200);
      });

      final service = createService(client);

      // First fetch — hits server.
      await service.fetchAudio('Breathe in');
      expect(callCount, 1);

      // Second fetch — from cache.
      final cached = await service.fetchAudio('Breathe in');
      expect(callCount, 1); // No additional server call.
      expect(cached, audioBytes);
    });

    test('fetchAudio returns null on 500', () async {
      final client = MockClient(
        (_) async => http.Response('error', 500),
      );

      final service = createService(client);
      final result = await service.fetchAudio('Breathe in');

      expect(result, isNull);
    });

    test('fetchAudio returns null on empty response', () async {
      final client = MockClient(
        (_) async => http.Response.bytes(Uint8List(0), 200),
      );

      final service = createService(client);
      final result = await service.fetchAudio('Breathe in');

      expect(result, isNull);
    });

    test('fetchAudio returns null when no token', () async {
      when(() => tokenStorage.getAccessToken()).thenAnswer((_) async => null);
      final client = MockClient(
        (_) async => http.Response('', 200),
      );

      final service = createService(client);
      final result = await service.fetchAudio('Breathe in');

      expect(result, isNull);
    });

    test('fetchAudio sends correct request', () async {
      http.BaseRequest? capturedRequest;
      final client = MockClient((request) async {
        capturedRequest = request;
        return http.Response.bytes(Uint8List.fromList([1, 2, 3]), 200);
      });

      final service = createService(client);
      await service.fetchAudio('Hold');

      expect(capturedRequest, isNotNull);
      expect(capturedRequest!.url.toString(),
          'https://test.insforge.app/functions/tts-proxy');
      expect(capturedRequest!.headers['Authorization'], 'Bearer test-token');
      expect(capturedRequest!.headers['apikey'], 'test-key');

      final body = jsonDecode((capturedRequest as http.Request).body)
          as Map<String, dynamic>;
      expect(body['text'], 'Hold');
    });

    test('preloadPhrases caches multiple phrases', () async {
      final client = MockClient(
        (_) async => http.Response.bytes(Uint8List.fromList([1, 2, 3]), 200),
      );

      final service = createService(client);
      final count = await service.preloadPhrases([
        'Breathe in',
        'Hold',
        'Breathe out',
      ]);

      expect(count, 3);
      expect(service.cachedEntryCount, 3);
    });

    test('preloadPhrases skips already cached phrases', () async {
      // Pre-cache one phrase using the same provider-namespaced key the
      // service uses internally ('<provider>:<voiceTag>:<text>'). Default
      // provider is 'elevenlabs', default voice tag is 'default'.
      // See VoiceGuidanceService._cacheKey.
      await cache.put('elevenlabs:default:Hold', Uint8List.fromList([10, 20]));

      var serverCalls = 0;
      final client = MockClient((_) async {
        serverCalls++;
        return http.Response.bytes(Uint8List.fromList([1, 2, 3]), 200);
      });

      final service = createService(client);
      await service.preloadPhrases(['Breathe in', 'Hold', 'Breathe out']);

      expect(serverCalls, 2); // Only 2 uncached phrases hit server.
    });

    test('clearCache removes all cached entries', () async {
      await cache.put('a', Uint8List.fromList([1]));
      await cache.put('b', Uint8List.fromList([2]));

      final client = MockClient((_) async => http.Response('', 200));
      final service = createService(client);

      await service.clearCache();
      expect(service.cachedEntryCount, 0);
    });
  });
}
