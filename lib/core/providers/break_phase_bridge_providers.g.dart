// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'break_phase_bridge_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$breakPhaseBridgeHash() => r'27565178c2023f4769d21e6f6d7441ddaeb3f03e';

/// Watches the [BreathingNotifier] and dispatches [phaseComplete] to the
/// [TimerNotifier] when a structured breathing exercise finishes.
///
/// Only active when the timer is in [TimerStatus.breakTime] with
/// [BreakPhase.breathing] — the structured break sub-phase where the
/// breathing exercise runs automatically.
///
/// Lives in core/providers/ to bridge timer and breathing features without
/// cross-feature imports (Gate 4 compliance).
///
/// Uses [Ref.listen] on [breathingNotifierProvider] so the side-effect
/// (calling [phaseComplete]) runs outside the build phase, which is
/// Riverpod's recommended pattern for provider-to-provider mutations.
///
/// Copied from [breakPhaseBridge].
@ProviderFor(breakPhaseBridge)
final breakPhaseBridgeProvider = AutoDisposeProvider<void>.internal(
  breakPhaseBridge,
  name: r'breakPhaseBridgeProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$breakPhaseBridgeHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BreakPhaseBridgeRef = AutoDisposeProviderRef<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
