// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$biometricErrorNotifierHash() =>
    r'4d9ccb6b755bde57ef51ec8337aaf90df1ff3f81';

/// Notifier for biometric-related errors.
///
/// Provides a centralized way to handle and display errors from
/// biometric operations without using print statements.
///
/// Copied from [BiometricErrorNotifier].
@ProviderFor(BiometricErrorNotifier)
final biometricErrorNotifierProvider =
    AutoDisposeNotifierProvider<BiometricErrorNotifier, Failure?>.internal(
      BiometricErrorNotifier.new,
      name: r'biometricErrorNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$biometricErrorNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$BiometricErrorNotifier = AutoDisposeNotifier<Failure?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
