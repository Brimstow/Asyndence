// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recovery_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$recoveryNotifierHash() => r'16f2949c939cb74bf2a806f4b9d096b6ec396781';

/// Orchestrates recovery recommendation logic:
///
/// 1. Check entitlement: Bio tier → AI path, Pro → heuristic path
/// 2. If Bio + has biometric snapshot → call AI service via InsForge
/// 3. If AI fails → fall back to heuristic [selectRecovery]
/// 4. Always returns a [RecoveryProtocol] (never null once loaded)
///
/// Also exposes [adaptiveBreakMultiplier] for D7.3 break timing.
///
/// Copied from [RecoveryNotifier].
@ProviderFor(RecoveryNotifier)
final recoveryNotifierProvider =
    NotifierProvider<RecoveryNotifier, AsyncValue<RecoveryResult>>.internal(
  RecoveryNotifier.new,
  name: r'recoveryNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$recoveryNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$RecoveryNotifier = Notifier<AsyncValue<RecoveryResult>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
