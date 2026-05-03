import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

/// Caches TTS audio bytes on disk, keyed by the SHA-256 hash of the text.
///
/// Cache entries are stored as `.mp3` files in a dedicated subdirectory.
/// No expiry policy — the cache grows until explicitly cleared.
class TtsCache {
  TtsCache({Directory? cacheDir}) : _overrideDir = cacheDir;

  final Directory? _overrideDir;
  Directory? _dir;

  /// Initialize the cache directory. Must be called before other methods.
  Future<void> initialize() async {
    if (_overrideDir != null) {
      _dir = _overrideDir;
    } else {
      final appDir = await getApplicationSupportDirectory();
      _dir = Directory('${appDir.path}${Platform.pathSeparator}tts_cache');
    }
    if (!_dir!.existsSync()) {
      _dir!.createSync(recursive: true);
    }
  }

  /// Returns cached audio bytes for [text], or null if not cached.
  Future<Uint8List?> get(String text) async {
    final file = _fileFor(text);
    if (file.existsSync()) {
      return file.readAsBytes();
    }
    return null;
  }

  /// Stores [audioBytes] for [text] in the cache.
  Future<void> put(String text, Uint8List audioBytes) async {
    final file = _fileFor(text);
    await file.writeAsBytes(audioBytes, flush: true);
  }

  /// Whether audio for [text] is already cached.
  bool contains(String text) => _fileFor(text).existsSync();

  /// Removes all cached TTS files.
  Future<void> clear() async {
    if (_dir != null && _dir!.existsSync()) {
      await _dir!.delete(recursive: true);
      _dir!.createSync(recursive: true);
    }
  }

  /// Number of cached entries.
  int get entryCount {
    if (_dir == null || !_dir!.existsSync()) return 0;
    return _dir!
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.mp3'))
        .length;
  }

  File _fileFor(String text) {
    final hash = sha256.convert(utf8.encode(text)).toString();
    return File('${_dir!.path}${Platform.pathSeparator}$hash.mp3');
  }
}
