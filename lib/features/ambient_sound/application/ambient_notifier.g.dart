// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ambient_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$ambientNotifierHash() => r'1b0f3c8fb3a4dff3a82248587dfdea88df26cf54';

/// Coordinator for the ambient audio channel.
///
/// Bridges the engine ([AmbientAudioEngine]) and persistence
/// ([AmbientSettingsRepository]) without leaking either into the UI.
/// All mutating methods are idempotent and persist on every successful
/// state change so the user's last-used choices survive restarts.
///
/// The notifier is `keepAlive` because the audio channel must outlive
/// any single screen — pausing during navigation would defeat the point.
///
/// Copied from [AmbientNotifier].
@ProviderFor(AmbientNotifier)
final ambientNotifierProvider =
    NotifierProvider<AmbientNotifier, AmbientState>.internal(
  AmbientNotifier.new,
  name: r'ambientNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$ambientNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$AmbientNotifier = Notifier<AmbientState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
