// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'breathing_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$breathingNotifierHash() => r'9ec2098929c668ab5bc2cee53001be19761ea94b';

/// Riverpod Notifier that bridges the pure breathing reducer to Flutter.
///
/// Responsibilities:
/// 1. Manage the periodic ticker using a wall-clock anchor to prevent drift
/// 2. Delegate all state-machine transitions to [breathingReducer]
/// 3. Expose clean methods for the presentation layer
/// 4. Detect phase transitions for audio/visual cue side effects
///
/// The notifier does NOT contain business logic — it's plumbing only.
///
/// Copied from [BreathingNotifier].
@ProviderFor(BreathingNotifier)
final breathingNotifierProvider =
    NotifierProvider<BreathingNotifier, BreathingState>.internal(
  BreathingNotifier.new,
  name: r'breathingNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$breathingNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$BreathingNotifier = Notifier<BreathingState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
