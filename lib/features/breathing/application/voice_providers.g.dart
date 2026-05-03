// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$voiceGuidanceServiceHash() =>
    r'9aabb1886dd099d306c1843a10a08dcf9dbe5ee1';

/// Provides the [VoiceGuidanceService] instance.
///
/// Returns null when TTS is not configured (e.g. no auth, no ElevenLabs key).
/// Must be overridden in ProviderScope (main.dart) when service is initialized.
///
/// Copied from [voiceGuidanceService].
@ProviderFor(voiceGuidanceService)
final voiceGuidanceServiceProvider = Provider<VoiceGuidanceService?>.internal(
  voiceGuidanceService,
  name: r'voiceGuidanceServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$voiceGuidanceServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef VoiceGuidanceServiceRef = ProviderRef<VoiceGuidanceService?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
