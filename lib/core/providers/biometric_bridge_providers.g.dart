// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'biometric_bridge_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$currentBiometricSnapshotHash() =>
    r'75a9ad7a5e68d14c0b3135fd8fab41eb7588cb71';

/// Builds a [BiometricSnapshot] from the current HRV reading buffer.
///
/// Lives in core/providers/ to bridge biometric data into the recovery
/// domain without cross-feature imports (Gate 4 compliant).
///
/// Returns null if fewer than 5 readings are available or if
/// no valid RMSSD data exists.
///
/// Copied from [currentBiometricSnapshot].
@ProviderFor(currentBiometricSnapshot)
final currentBiometricSnapshotProvider =
    AutoDisposeProvider<BiometricSnapshot?>.internal(
  currentBiometricSnapshot,
  name: r'currentBiometricSnapshotProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$currentBiometricSnapshotHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CurrentBiometricSnapshotRef
    = AutoDisposeProviderRef<BiometricSnapshot?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
