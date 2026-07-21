import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';

/// Calculate the current day streak from a list of timer sessions.
///
/// A streak is the number of consecutive calendar days (walking back from
/// [today]) that have at least one completed session. Abandoned and
/// in-progress sessions do not count.
///
/// If today has no completed session but yesterday does, the streak starts
/// from yesterday (the user still has time to extend it today).
///
/// The [today] parameter enables deterministic testing without mocking
/// DateTime.now().
int calculateCurrentStreak(
  List<TimerSession> sessions, {
  DateTime? today,
}) {
  final now = today ?? DateTime.now();
  final todayDate = DateTime.utc(now.year, now.month, now.day);

  // Collect unique dates (midnight UTC) that have completed sessions.
  final completedDates = <DateTime>{};
  for (final session in sessions) {
    if (session.outcome == SessionOutcome.completed) {
      final d = session.startTime;
      completedDates.add(DateTime.utc(d.year, d.month, d.day));
    }
  }

  if (completedDates.isEmpty) return 0;

  // Determine the starting point: today if it has a session, else yesterday.
  var current = todayDate;
  if (!completedDates.contains(current)) {
    current = current.subtract(const Duration(days: 1));
    if (!completedDates.contains(current)) return 0;
  }

  // Walk backward through consecutive days.
  var streak = 0;
  while (completedDates.contains(current)) {
    streak++;
    current = current.subtract(const Duration(days: 1));
  }

  return streak;
}

/// Count sessions per day for the last [days] calendar days.
///
/// Returns a map of midnight-UTC dates to session counts (all outcomes).
/// Days with no sessions are included with count 0.
Map<DateTime, int> sessionsPerDay(
  List<TimerSession> sessions, {
  int days = 14,
  DateTime? today,
}) {
  final now = today ?? DateTime.now();
  final todayDate = DateTime.utc(now.year, now.month, now.day);

  // Initialize all days to 0.
  final result = <DateTime, int>{};
  for (var i = days - 1; i >= 0; i--) {
    result[todayDate.subtract(Duration(days: i))] = 0;
  }

  // Count sessions per day.
  for (final session in sessions) {
    final d = session.startTime;
    final date = DateTime.utc(d.year, d.month, d.day);
    if (result.containsKey(date)) {
      result[date] = result[date]! + 1;
    }
  }

  return result;
}
