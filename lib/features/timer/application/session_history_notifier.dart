import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/features/timer/application/timer_session_providers.dart';
import 'package:asyndence/features/timer/domain/entities/timer_session.dart';

part 'session_history_notifier.freezed.dart';
part 'session_history_notifier.g.dart';

/// Filter preset for the session history list.
enum DateFilter { allTime, thisWeek, thisMonth }

/// State for the session history page.
@freezed
class SessionHistoryState with _$SessionHistoryState {
  const factory SessionHistoryState({
    @Default([]) List<TimerSession> sessions,
    @Default(DateFilter.allTime) DateFilter filter,
    @Default(false) bool isLoading,
  }) = _SessionHistoryState;
}

/// Manages filtered session list for the history page.
@riverpod
class SessionHistoryNotifier extends _$SessionHistoryNotifier {
  @override
  SessionHistoryState build() {
    final allSessions =
        ref.watch(allTimerSessionsProvider).valueOrNull ?? <TimerSession>[];
    return SessionHistoryState(
        sessions: _applyFilter(allSessions, DateFilter.allTime));
  }

  void setFilter(DateFilter filter) {
    final allSessions =
        ref.read(allTimerSessionsProvider).valueOrNull ?? <TimerSession>[];
    state = state.copyWith(
      filter: filter,
      sessions: _applyFilter(allSessions, filter),
    );
  }

  /// Delete all sessions from local storage and refresh the list.
  Future<void> clearAll() async {
    state = state.copyWith(isLoading: true);
    final repo = ref.read(timerSessionRepositoryProvider);
    final result = await repo.deleteAll();
    result.fold(
      (failure) => state = state.copyWith(isLoading: false),
      (_) {
        ref.invalidate(allTimerSessionsProvider);
        state = state.copyWith(
          isLoading: false,
          sessions: [],
        );
      },
    );
  }

  List<TimerSession> _applyFilter(
    List<TimerSession> sessions,
    DateFilter filter,
  ) {
    final now = DateTime.now();
    return switch (filter) {
      DateFilter.allTime => sessions,
      DateFilter.thisWeek => sessions.where((s) {
          final weekStart = DateTime(now.year, now.month, now.day)
              .subtract(Duration(days: now.weekday - 1));
          return !s.startTime.isBefore(weekStart);
        }).toList(),
      DateFilter.thisMonth => sessions.where((s) {
          final monthStart = DateTime(now.year, now.month);
          return !s.startTime.isBefore(monthStart);
        }).toList(),
    };
  }
}
