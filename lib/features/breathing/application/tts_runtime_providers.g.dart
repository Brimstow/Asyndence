// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tts_runtime_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$ttsHttpClientHash() => r'3d9692c4eeebf26d160d7618eff0b9fc9df1b664';

/// Shared HTTP client used by all TTS service implementations.
///
/// MUST be overridden in `main.dart` with the app-wide `http.Client`
/// instance. The default throws to fail loudly if a consumer reads it
/// before the override is installed.
///
/// Copied from [ttsHttpClient].
@ProviderFor(ttsHttpClient)
final ttsHttpClientProvider = Provider<http.Client>.internal(
  ttsHttpClient,
  name: r'ttsHttpClientProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$ttsHttpClientHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TtsHttpClientRef = ProviderRef<http.Client>;
String _$ttsCacheHash() => r'bcb6d2563116f314689132f4d9024271136a287a';

/// Shared on-disk TTS audio cache.
///
/// MUST be overridden in `main.dart` with an instance whose
/// `initialize()` has already completed.
///
/// Copied from [ttsCache].
@ProviderFor(ttsCache)
final ttsCacheProvider = Provider<TtsCache>.internal(
  ttsCache,
  name: r'ttsCacheProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$ttsCacheHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TtsCacheRef = ProviderRef<TtsCache>;
String _$piperPathsHash() => r'fda11b8940a2366489420d6c0d4caded708f311f';

/// Filesystem paths to the Piper executable and voice model.
///
/// MUST be overridden in `main.dart` based on platform/asset extraction.
/// Used only when the selected TTS provider is `piper`.
///
/// Copied from [piperPaths].
@ProviderFor(piperPaths)
final piperPathsProvider =
    Provider<({String exePath, String modelPath})>.internal(
  piperPaths,
  name: r'piperPathsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$piperPathsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PiperPathsRef = ProviderRef<({String exePath, String modelPath})>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
