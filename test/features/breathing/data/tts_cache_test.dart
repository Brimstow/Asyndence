import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/breathing/data/tts_cache.dart';

void main() {
  late TtsCache cache;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('tts_cache_test_');
    cache = TtsCache(cacheDir: tempDir);
    await cache.initialize();
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('TtsCache', () {
    test('returns null for uncached text', () async {
      final result = await cache.get('hello world');
      expect(result, isNull);
    });

    test('contains returns false for uncached text', () {
      expect(cache.contains('hello world'), false);
    });

    test('stores and retrieves audio bytes', () async {
      final audio = Uint8List.fromList([1, 2, 3, 4, 5]);
      await cache.put('hello world', audio);

      final result = await cache.get('hello world');
      expect(result, isNotNull);
      expect(result, audio);
    });

    test('contains returns true for cached text', () async {
      await cache.put('test phrase', Uint8List.fromList([10, 20]));
      expect(cache.contains('test phrase'), true);
    });

    test('different texts produce different cache entries', () async {
      final audio1 = Uint8List.fromList([1, 2, 3]);
      final audio2 = Uint8List.fromList([4, 5, 6]);

      await cache.put('phrase one', audio1);
      await cache.put('phrase two', audio2);

      expect(await cache.get('phrase one'), audio1);
      expect(await cache.get('phrase two'), audio2);
      expect(cache.entryCount, 2);
    });

    test('entryCount tracks cached items', () async {
      expect(cache.entryCount, 0);

      await cache.put('a', Uint8List.fromList([1]));
      expect(cache.entryCount, 1);

      await cache.put('b', Uint8List.fromList([2]));
      expect(cache.entryCount, 2);
    });

    test('clear removes all entries', () async {
      await cache.put('a', Uint8List.fromList([1]));
      await cache.put('b', Uint8List.fromList([2]));
      expect(cache.entryCount, 2);

      await cache.clear();
      expect(cache.entryCount, 0);
      expect(await cache.get('a'), isNull);
    });

    test('overwriting same text updates the cached bytes', () async {
      await cache.put('text', Uint8List.fromList([1, 2, 3]));
      await cache.put('text', Uint8List.fromList([4, 5, 6]));

      final result = await cache.get('text');
      expect(result, Uint8List.fromList([4, 5, 6]));
      expect(cache.entryCount, 1);
    });

    test('cache survives re-initialization', () async {
      await cache.put('persist', Uint8List.fromList([42]));

      // Create new cache pointing to same directory.
      final cache2 = TtsCache(cacheDir: tempDir);
      await cache2.initialize();

      expect(await cache2.get('persist'), Uint8List.fromList([42]));
    });
  });
}
