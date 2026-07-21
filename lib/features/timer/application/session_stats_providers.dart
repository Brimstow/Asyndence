import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/features/timer/application/timer_session_providers.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';
import 'package:asyndence/features/timer/domain/logic/streak_calculator.dart';

part 'session_stats_providers.g.dart';

/// Number of sessions started today (all outcomes).
@riverpod
int sessionsToday(SessionsTodayRef ref) {
  final sessions = ref.watch(allTimerSessionsProvider).valueOrNull ?? [];
  final now = DateTime.now();
  final todayStart = DateTime(now.year, now.month, now.day);
  return sessions.where((s) => !s.startTime.isBefore(todayStart)).length;
}

/// Number of sessions started this calendar week (Monday–Sunday).
@riverpod
int sessionsThisWeek(SessionsThisWeekRef ref) {
  final sessions = ref.watch(allTimerSessionsProvider).valueOrNull ?? [];
  final now = DateTime.now();
  final weekday = now.weekday; // 1=Mon, 7=Sun
  final weekStart = DateTime(now.year, now.month, now.day)
      .subtract(Duration(days: weekday - 1));
  return sessions.where((s) => !s.startTime.isBefore(weekStart)).length;
}

/// Current consecutive-day streak of completed sessions.
@riverpod
int currentStreak(CurrentStreakRef ref) {
  final sessions = ref.watch(allTimerSessionsProvider).valueOrNull ?? [];
  return calculateCurrentStreak(sessions);
}

/// Total number of sessions (all time, all outcomes).
@riverpod
int totalSessions(TotalSessionsRef ref) {
  final sessions = ref.watch(allTimerSessionsProvider).valueOrNull ?? [];
  return sessions.length;
}

/// Average focus duration in minutes for completed sessions.
@riverpod
double averageFocusMinutes(AverageFocusMinutesRef ref) {
  final sessions = ref.watch(allTimerSessionsProvider).valueOrNull ?? [];
  final completed =
      sessions.where((s) => s.outcome == SessionOutcome.completed).toList();
  if (completed.isEmpty) return 0;
  final totalSeconds =
      completed.fold<int>(0, (sum, s) => sum + s.focusDurationSeconds);
  return totalSeconds / completed.length / 60;
}

/// Completion rate as a percentage (0–100).
@riverpod
double completionRate(CompletionRateRef ref) {
  final sessions = ref.watch(allTimerSessionsProvider).valueOrNull ?? [];
  // Only count finished sessions (not in-progress).
  final finished =
      sessions.where((s) => s.outcome != SessionOutcome.inProgress).toList();
  if (finished.isEmpty) return 0;
  final completed =
      finished.where((s) => s.outcome == SessionOutcome.completed).length;
  return completed / finished.length * 100;
}

/// Daily focus data for the bar chart.
@riverpod
List<DailyFocusData> dailyFocusMinutes(DailyFocusMinutesRef ref) {
  final sessions = ref.watch(allTimerSessionsProvider).valueOrNull ?? [];
  final perDay = sessionsPerDay(sessions, days: 14);

  // Also compute total focus minutes per day for the chart.
  final now = DateTime.now();
  final todayDate = DateTime.utc(now.year, now.month, now.day);
  final result = <DailyFocusData>[];

  for (var i = 13; i >= 0; i--) {
    final date = todayDate.subtract(Duration(days: i));
    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));

    final daySessions = sessions.where((s) {
      final t = s.startTime;
      final localDate = DateTime(t.year, t.month, t.day);
      return localDate == dayStart ||
          (!t.isBefore(dayStart) && t.isBefore(dayEnd));
    });

    final totalMinutes = daySessions.fold<int>(
      0,
      (sum, s) => sum + (s.duration.inMinutes),
    );

    result.add(DailyFocusData(
      date: date,
      minutes: totalMinutes,
      sessionCount: perDay[date] ?? 0,
    ));
  }

  return result;
}

/// Data point for the daily focus bar chart.
class DailyFocusData {
  const DailyFocusData({
    required this.date,
    required this.minutes,
    required this.sessionCount,
  });

  final DateTime date;
  final int minutes;
  final int sessionCount;
}
