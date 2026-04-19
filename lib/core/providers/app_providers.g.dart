// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$userSettingsHash() => r'cf4f16d198e82fddf3f6d318a1aaf1349a51bdfc';

/// Shared provider for accessing user settings across features.
///
/// This provider acts as a facade to prevent cross-feature imports.
/// Features should import this provider instead of directly importing
/// from the settings feature.
///
/// Example usage:
/// ```dart
/// final settings = ref.watch(userSettingsProvider);
/// ```
///
/// Copied from [userSettings].
@ProviderFor(userSettings)
final userSettingsProvider = AutoDisposeProvider<UserSettings>.internal(
  userSettings,
  name: r'userSettingsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$userSettingsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef UserSettingsRef = AutoDisposeProviderRef<UserSettings>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
