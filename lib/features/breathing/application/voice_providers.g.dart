// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$voiceGuidanceServiceHash() =>
    r'391c995ab6249d4a1806f4d2d410b87648ae7d34';

/// Builds the active [VoiceGuidanceService] based on the user-selected
/// `ttsProvider` field of `UserSettings`.
///
/// Rebuilds automatically when the user changes the TTS provider in
/// settings — the provider does `ref.watch(userSettingsProvider.select(...))`,
/// so any change to the `ttsProvider` field invalidates this provider and
/// the next `ref.read` returns the new service instance.
///
/// In **production** builds, always returns the proxy-routed
/// [VoiceGuidanceService] (default backend = ElevenLabs on the proxy).
///
/// In **debug** builds, switches between five backends per the
/// settings selection:
///   - `piper`           local subprocess (default)
///   - `elevenlabs`      direct ElevenLabs cloud (debug only — key in binary)
///   - `cartesia`        direct Cartesia Sonic-3.5 cloud (debug only)
///   - `cartesia-proxy`  Cartesia routed through the InsForge tts-proxy
///   - `kokoro`          on-device ONNX (stub — see kokoro spec)
///
/// Runtime dependencies (`ttsCacheProvider`, `ttsHttpClientProvider`,
/// `piperPathsProvider`) MUST be overridden in `main.dart`.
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
