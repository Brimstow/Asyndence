import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/features/timer/data/datasources/local_timer_session_datasource.dart';
import 'package:asyndence/features/timer/data/timer_session_repository_impl.dart';
import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/repositories/timer_session_repository.dart';

part 'timer_session_providers.g.dart';

/// Provides the initialized [LocalTimerSessionDatasource].
///
/// Overridden in main.dart with a pre-initialized instance so the
/// datasource is ready before any provider reads from it.
@Riverpod(keepAlive: true)
LocalTimerSessionDatasource localTimerSessionDatasource(
  LocalTimerSessionDatasourceRef ref,
) {
  throw UnimplementedError(
    'localTimerSessionDatasourceProvider must be overridden in ProviderScope',
  );
}

/// Provides the [TimerSessionRepository] backed by Hive.
@Riverpod(keepAlive: true)
TimerSessionRepository timerSessionRepository(
  TimerSessionRepositoryRef ref,
) {
  final datasource = ref.watch(localTimerSessionDatasourceProvider);
  return TimerSessionRepositoryImpl(datasource);
}

/// All timer sessions, newest first. Refreshable — invalidate after writes.
@riverpod
Future<List<TimerSession>> allTimerSessions(
  AllTimerSessionsRef ref,
) async {
  final repo = ref.watch(timerSessionRepositoryProvider);
  final result = await repo.getAll();
  return result.fold(
    (failure) => <TimerSession>[],
    (sessions) => sessions,
  );
}
