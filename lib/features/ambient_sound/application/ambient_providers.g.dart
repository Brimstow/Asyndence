// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ambient_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$ambientSettingsRepositoryHash() =>
    r'3bcde243f6ed8164003927031edfd0ec22233d1d';

/// Provides the [AmbientSettingsRepository].
///
/// Must be overridden in [ProviderScope] with a concrete implementation
/// (e.g. [SharedPreferencesAmbientRepository]). Same pattern as
/// `audioCueServiceProvider`.
///
/// Copied from [ambientSettingsRepository].
@ProviderFor(ambientSettingsRepository)
final ambientSettingsRepositoryProvider =
    Provider<AmbientSettingsRepository>.internal(
  ambientSettingsRepository,
  name: r'ambientSettingsRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$ambientSettingsRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AmbientSettingsRepositoryRef = ProviderRef<AmbientSettingsRepository>;
String _$ambientAudioEngineHash() =>
    r'da17a54d860c066278b00e9560d46096e53c6ec3';

/// Provides the [AmbientAudioEngine].
///
/// Must be overridden in [ProviderScope] with a concrete implementation
/// (e.g. `SoLoudAmbientEngine` for production, `NoopAmbientEngine` for
/// tests).
///
/// Copied from [ambientAudioEngine].
@ProviderFor(ambientAudioEngine)
final ambientAudioEngineProvider = Provider<AmbientAudioEngine>.internal(
  ambientAudioEngine,
  name: r'ambientAudioEngineProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$ambientAudioEngineHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AmbientAudioEngineRef = ProviderRef<AmbientAudioEngine>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
