// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'breathing_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$selectedBreathingPatternHash() =>
    r'6786a0d6290d917188c6dcd712baced2e7a0b929';

/// Builds the [BreathingPattern] for the currently selected type.
///
/// This is a derived provider — always reflects the latest selection.
///
/// Copied from [selectedBreathingPattern].
@ProviderFor(selectedBreathingPattern)
final selectedBreathingPatternProvider =
    AutoDisposeProvider<BreathingPattern>.internal(
  selectedBreathingPattern,
  name: r'selectedBreathingPatternProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$selectedBreathingPatternHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SelectedBreathingPatternRef = AutoDisposeProviderRef<BreathingPattern>;
String _$isBreathingActiveHash() => r'0cf0f32137aa23c55c8cae16df1a8f8831999e8c';

/// Whether a breathing exercise is currently active (running, not paused).
///
/// Copied from [isBreathingActive].
@ProviderFor(isBreathingActive)
final isBreathingActiveProvider = AutoDisposeProvider<bool>.internal(
  isBreathingActive,
  name: r'isBreathingActiveProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$isBreathingActiveHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef IsBreathingActiveRef = AutoDisposeProviderRef<bool>;
String _$isBreathingInProgressHash() =>
    r'e0e5d85117b1d1505a1b9273b14c44151f4e40cd';

/// Whether a breathing exercise is in progress (active or paused).
///
/// Copied from [isBreathingInProgress].
@ProviderFor(isBreathingInProgress)
final isBreathingInProgressProvider = AutoDisposeProvider<bool>.internal(
  isBreathingInProgress,
  name: r'isBreathingInProgressProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$isBreathingInProgressHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef IsBreathingInProgressRef = AutoDisposeProviderRef<bool>;
String _$availableBreathingPatternsHash() =>
    r'4810693cc12fecd1d3c794c687bc0c8f0798413f';

/// All available breathing patterns for display in the pattern selector.
///
/// Personal-use patterns (e.g. WHM) are included only when
/// [UserSettings.enablePersonalPatterns] is true or in debug builds.
///
/// Copied from [availableBreathingPatterns].
@ProviderFor(availableBreathingPatterns)
final availableBreathingPatternsProvider =
    AutoDisposeProvider<List<BreathingPattern>>.internal(
  availableBreathingPatterns,
  name: r'availableBreathingPatternsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$availableBreathingPatternsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AvailableBreathingPatternsRef
    = AutoDisposeProviderRef<List<BreathingPattern>>;
String _$selectedBreathingPatternTypeHash() =>
    r'b802cf60c5140180f3cfd3c6208cd06438229b7c';

/// The currently selected breathing pattern type.
///
/// Defaults to [BreathingPatternType.boxBreathing]. Updated when the user
/// picks a different technique in the pattern selector UI.
///
/// Copied from [SelectedBreathingPatternType].
@ProviderFor(SelectedBreathingPatternType)
final selectedBreathingPatternTypeProvider = NotifierProvider<
    SelectedBreathingPatternType, BreathingPatternType>.internal(
  SelectedBreathingPatternType.new,
  name: r'selectedBreathingPatternTypeProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$selectedBreathingPatternTypeHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$SelectedBreathingPatternType = Notifier<BreathingPatternType>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
