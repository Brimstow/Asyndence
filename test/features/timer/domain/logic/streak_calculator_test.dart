import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';
import 'package:asyndence/features/timer/domain/logic/streak_calculator.dart';

void main() {
  final baseDate = DateTime(2025, 5, 10);

  TimerSession makeSession({
    required DateTime day,
    SessionOutcome outcome = SessionOutcome.completed,
  }) =>
      TimerSession(
        id: 'id-${day.toIso8601String()}',
        startTime: day.add(const Duration(hours: 10)),
        endTime: day.add(const Duration(hours: 11, minutes: 30)),
        focusDurationSeconds: 5400,
        breakDurationSeconds: 1200,
        completedCycles: 3,
        outcome: outcome,
        createdAt: day,
        updatedAt: day,
      );

  group('calculateCurrentStreak', () {
    test('returns 0 for empty list', () {
      expect(calculateCurrentStreak([], today: baseDate), 0);
    });

    test('returns 1 when only today has a completed session', () {
      final sessions = [makeSession(day: baseDate)];
      expect(calculateCurrentStreak(sessions, today: baseDate), 1);
    });

    test('counts consecutive days backward from today', () {
      final sessions = [
        makeSession(day: baseDate),
        makeSession(day: baseDate.subtract(const Duration(days: 1))),
        makeSession(day: baseDate.subtract(const Duration(days: 2))),
      ];
      expect(calculateCurrentStreak(sessions, today: baseDate), 3);
    });

    test('streak starts from yesterday if today has no session', () {
      final sessions = [
        makeSession(day: baseDate.subtract(const Duration(days: 1))),
        makeSession(day: baseDate.subtract(const Duration(days: 2))),
      ];
      expect(calculateCurrentStreak(sessions, today: baseDate), 2);
    });

    test('returns 0 when neither today nor yesterday has a session', () {
      final sessions = [
        makeSession(day: baseDate.subtract(const Duration(days: 3))),
      ];
      expect(calculateCurrentStreak(sessions, today: baseDate), 0);
    });

    test('breaks streak on gap day', () {
      final sessions = [
        makeSession(day: baseDate),
        makeSession(day: baseDate.subtract(const Duration(days: 1))),
        // gap at day-2
        makeSession(day: baseDate.subtract(const Duration(days: 3))),
      ];
      expect(calculateCurrentStreak(sessions, today: baseDate), 2);
    });

    test('ignores abandoned sessions', () {
      final sessions = [
        makeSession(day: baseDate, outcome: SessionOutcome.abandoned),
      ];
      expect(calculateCurrentStreak(sessions, today: baseDate), 0);
    });

    test('ignores in-progress sessions', () {
      final sessions = [
        makeSession(day: baseDate, outcome: SessionOutcome.inProgress),
      ];
      expect(calculateCurrentStreak(sessions, today: baseDate), 0);
    });

    test('multiple sessions on the same day count as one day', () {
      final sessions = [
        makeSession(day: baseDate),
        makeSession(day: baseDate),
        makeSession(day: baseDate.subtract(const Duration(days: 1))),
      ];
      expect(calculateCurrentStreak(sessions, today: baseDate), 2);
    });
  });

  group('sessionsPerDay', () {
    test('returns map with correct number of days', () {
      final result = sessionsPerDay([], days: 7, today: baseDate);
      expect(result.length, 7);
    });

    test('all days are zero when no sessions', () {
      final result = sessionsPerDay([], days: 7, today: baseDate);
      for (final count in result.values) {
        expect(count, 0);
      }
    });

    test('counts all outcomes (not just completed)', () {
      final sessions = [
        makeSession(day: baseDate, outcome: SessionOutcome.completed),
        makeSession(day: baseDate, outcome: SessionOutcome.abandoned),
      ];
      final result = sessionsPerDay(sessions, days: 14, today: baseDate);
      final todayKey =
          DateTime.utc(baseDate.year, baseDate.month, baseDate.day);
      expect(result[todayKey], 2);
    });

    test('ignores sessions outside the date range', () {
      final old = baseDate.subtract(const Duration(days: 30));
      final sessions = [makeSession(day: old)];
      final result = sessionsPerDay(sessions, days: 14, today: baseDate);

      for (final count in result.values) {
        expect(count, 0);
      }
    });

    test('dates are sorted oldest to newest', () {
      final result = sessionsPerDay([], days: 7, today: baseDate);
      final dates = result.keys.toList();
      for (var i = 1; i < dates.length; i++) {
        expect(dates[i].isAfter(dates[i - 1]), isTrue);
      }
    });
  });
}
