// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_stats_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$sessionsTodayHash() => r'b9b0a6ddff1d42688c5c58cce92cbabdebde34de';

/// Number of sessions started today (all outcomes).
///
/// Copied from [sessionsToday].
@ProviderFor(sessionsToday)
final sessionsTodayProvider = AutoDisposeProvider<int>.internal(
  sessionsToday,
  name: r'sessionsTodayProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$sessionsTodayHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SessionsTodayRef = AutoDisposeProviderRef<int>;
String _$sessionsThisWeekHash() => r'bb0ce6341cad26002171216f9c4d4c20e6a6b212';

/// Number of sessions started this calendar week (Monday–Sunday).
///
/// Copied from [sessionsThisWeek].
@ProviderFor(sessionsThisWeek)
final sessionsThisWeekProvider = AutoDisposeProvider<int>.internal(
  sessionsThisWeek,
  name: r'sessionsThisWeekProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$sessionsThisWeekHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SessionsThisWeekRef = AutoDisposeProviderRef<int>;
String _$currentStreakHash() => r'07841bb4f0a9eb6e38a8e7d8af0ce9d214161a6b';

/// Current consecutive-day streak of completed sessions.
///
/// Copied from [currentStreak].
@ProviderFor(currentStreak)
final currentStreakProvider = AutoDisposeProvider<int>.internal(
  currentStreak,
  name: r'currentStreakProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$currentStreakHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CurrentStreakRef = AutoDisposeProviderRef<int>;
String _$totalSessionsHash() => r'a769ebc0b00ba61215745b2736761600c520f317';

/// Total number of sessions (all time, all outcomes).
///
/// Copied from [totalSessions].
@ProviderFor(totalSessions)
final totalSessionsProvider = AutoDisposeProvider<int>.internal(
  totalSessions,
  name: r'totalSessionsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$totalSessionsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TotalSessionsRef = AutoDisposeProviderRef<int>;
String _$averageFocusMinutesHash() =>
    r'3047c52b348b1007edcf0568ce6f307ad3d3f544';

/// Average focus duration in minutes for completed sessions.
///
/// Copied from [averageFocusMinutes].
@ProviderFor(averageFocusMinutes)
final averageFocusMinutesProvider = AutoDisposeProvider<double>.internal(
  averageFocusMinutes,
  name: r'averageFocusMinutesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$averageFocusMinutesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AverageFocusMinutesRef = AutoDisposeProviderRef<double>;
String _$completionRateHash() => r'2c702e00fa5de9ec908161efa3d02a08da03d4fe';

/// Completion rate as a percentage (0–100).
///
/// Copied from [completionRate].
@ProviderFor(completionRate)
final completionRateProvider = AutoDisposeProvider<double>.internal(
  completionRate,
  name: r'completionRateProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$completionRateHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CompletionRateRef = AutoDisposeProviderRef<double>;
String _$dailyFocusMinutesHash() => r'4eddf9291f2b8fd6e0c9a7b224dfba285bb24c9c';

/// Daily focus data for the bar chart.
///
/// Copied from [dailyFocusMinutes].
@ProviderFor(dailyFocusMinutes)
final dailyFocusMinutesProvider =
    AutoDisposeProvider<List<DailyFocusData>>.internal(
  dailyFocusMinutes,
  name: r'dailyFocusMinutesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dailyFocusMinutesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DailyFocusMinutesRef = AutoDisposeProviderRef<List<DailyFocusData>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
