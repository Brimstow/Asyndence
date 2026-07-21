// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ambient_phase_bridge_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$ambientPhaseBridgeHash() =>
    r'7a61e93e69e8026e3ccc2048ef86c58fe9ea5aa4';

/// Watches the [TimerNotifier] and forwards phase changes to the
/// [AmbientNotifier].
///
/// Lives in `core/providers/` to bridge the timer and ambient_sound
/// features without violating Gate 4 (feature isolation). Same pattern
/// as `breakPhaseBridgeProvider` for the breathing channel.
///
/// Side-effect via `ref.listen` so the dispatch happens outside the
/// build phase (Riverpod-idiomatic). The watch on [timerNotifierProvider]
/// keeps this provider alive as long as something is consuming it.
///
/// Copied from [ambientPhaseBridge].
@ProviderFor(ambientPhaseBridge)
final ambientPhaseBridgeProvider = AutoDisposeProvider<void>.internal(
  ambientPhaseBridge,
  name: r'ambientPhaseBridgeProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$ambientPhaseBridgeHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AmbientPhaseBridgeRef = AutoDisposeProviderRef<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
