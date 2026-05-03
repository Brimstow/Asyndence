// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'break_prompt_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$breakPromptDismissCountHash() =>
    r'1bf3114f4f98a7f11c4dd205104ab5ce61ef6d71';

/// Tracks how many times the user has dismissed the break breathing prompt
/// today. After 3 dismissals, stop showing the prompt for the rest of the day.
///
/// Lives in core/providers/ to bridge timer and breathing features without
/// cross-feature imports.
///
/// Copied from [BreakPromptDismissCount].
@ProviderFor(BreakPromptDismissCount)
final breakPromptDismissCountProvider =
    NotifierProvider<BreakPromptDismissCount, int>.internal(
  BreakPromptDismissCount.new,
  name: r'breakPromptDismissCountProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$breakPromptDismissCountHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$BreakPromptDismissCount = Notifier<int>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
