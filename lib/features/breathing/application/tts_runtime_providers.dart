import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/features/breathing/data/tts_cache.dart';

part 'tts_runtime_providers.g.dart';

/// Shared HTTP client used by all TTS service implementations.
///
/// MUST be overridden in `main.dart` with the app-wide `http.Client`
/// instance. The default throws to fail loudly if a consumer reads it
/// before the override is installed.
@Riverpod(keepAlive: true)
http.Client ttsHttpClient(TtsHttpClientRef ref) =>
    throw UnimplementedError('ttsHttpClientProvider must be overridden');

/// Shared on-disk TTS audio cache.
///
/// MUST be overridden in `main.dart` with an instance whose
/// `initialize()` has already completed.
@Riverpod(keepAlive: true)
TtsCache ttsCache(TtsCacheRef ref) =>
    throw UnimplementedError('ttsCacheProvider must be overridden');

/// Filesystem paths to the Piper executable and voice model.
///
/// MUST be overridden in `main.dart` based on platform/asset extraction.
/// Used only when the selected TTS provider is `piper`.
@Riverpod(keepAlive: true)
({String exePath, String modelPath}) piperPaths(PiperPathsRef ref) =>
    throw UnimplementedError('piperPathsProvider must be overridden');
