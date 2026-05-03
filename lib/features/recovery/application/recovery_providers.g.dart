// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recovery_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$recoveryRepositoryHash() =>
    r'54e590ce1eb42ff08cd615f628f6257ab1b7c6b9';

/// Recovery repository — returns null when the AI recovery service
/// is not configured.
///
/// Override in ProviderScope (main.dart) when InsForge client is available.
///
/// Copied from [recoveryRepository].
@ProviderFor(recoveryRepository)
final recoveryRepositoryProvider = Provider<RecoveryRepository?>.internal(
  recoveryRepository,
  name: r'recoveryRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$recoveryRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef RecoveryRepositoryRef = ProviderRef<RecoveryRepository?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
