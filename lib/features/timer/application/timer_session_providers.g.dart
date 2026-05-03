// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timer_session_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$localTimerSessionDatasourceHash() =>
    r'f2a071331040103782b93b3828d7cc8fdc7fe3e9';

/// Provides the initialized [LocalTimerSessionDatasource].
///
/// Overridden in main.dart with a pre-initialized instance so the
/// datasource is ready before any provider reads from it.
///
/// Copied from [localTimerSessionDatasource].
@ProviderFor(localTimerSessionDatasource)
final localTimerSessionDatasourceProvider =
    Provider<LocalTimerSessionDatasource>.internal(
  localTimerSessionDatasource,
  name: r'localTimerSessionDatasourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$localTimerSessionDatasourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef LocalTimerSessionDatasourceRef
    = ProviderRef<LocalTimerSessionDatasource>;
String _$timerSessionRepositoryHash() =>
    r'fc72c6551c63159aba4bb354ceb20a74cc316474';

/// Provides the [TimerSessionRepository] backed by Hive.
///
/// Copied from [timerSessionRepository].
@ProviderFor(timerSessionRepository)
final timerSessionRepositoryProvider =
    Provider<TimerSessionRepository>.internal(
  timerSessionRepository,
  name: r'timerSessionRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$timerSessionRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TimerSessionRepositoryRef = ProviderRef<TimerSessionRepository>;
String _$allTimerSessionsHash() => r'e14e780979d7dba2d2c406e7aa66c76fb8084a81';

/// All timer sessions, newest first. Refreshable — invalidate after writes.
///
/// Copied from [allTimerSessions].
@ProviderFor(allTimerSessions)
final allTimerSessionsProvider =
    AutoDisposeFutureProvider<List<TimerSession>>.internal(
  allTimerSessions,
  name: r'allTimerSessionsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$allTimerSessionsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AllTimerSessionsRef = AutoDisposeFutureProviderRef<List<TimerSession>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
