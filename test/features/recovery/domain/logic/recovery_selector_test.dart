import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/domain/enums/breathing_pattern_type.dart';
import 'package:asyndence/features/recovery/domain/entities/biometric_snapshot.dart';
import 'package:asyndence/features/recovery/domain/enums/recovery_type.dart';
import 'package:asyndence/features/recovery/domain/logic/recovery_selector.dart';

void main() {
  group('selectRecovery - without biometrics', () {
    group('first break (sessionCount == 0)', () {
      test('returns microReset regardless of hour', () {
        for (final hour in [0, 6, 12, 18, 23]) {
          final result = selectRecovery(hour: hour, sessionCount: 0);
          expect(result.type, RecoveryType.microReset,
              reason: 'hour=$hour should be microReset');
        }
      });

      test('has short duration', () {
        final result = selectRecovery(hour: 10, sessionCount: 0);
        expect(result.durationSeconds, lessThanOrEqualTo(60));
      });

      test('has no breathing pattern', () {
        final result = selectRecovery(hour: 10, sessionCount: 0);
        expect(result.breathingPattern, isNull);
      });
    });

    group('morning (5-11)', () {
      test('recommends resonance breathing', () {
        final result = selectRecovery(hour: 8, sessionCount: 1);
        expect(
            result.breathingPattern, BreathingPatternType.resonanceBreathing);
      });

      test('works at boundary hour 5', () {
        final result = selectRecovery(hour: 5, sessionCount: 1);
        expect(
            result.breathingPattern, BreathingPatternType.resonanceBreathing);
      });

      test('works at boundary hour 11', () {
        final result = selectRecovery(hour: 11, sessionCount: 2);
        expect(
            result.breathingPattern, BreathingPatternType.resonanceBreathing);
      });
    });

    group('afternoon (12-16)', () {
      test('recommends box breathing', () {
        final result = selectRecovery(hour: 14, sessionCount: 1);
        expect(result.breathingPattern, BreathingPatternType.boxBreathing);
      });

      test('works at boundary hour 12', () {
        final result = selectRecovery(hour: 12, sessionCount: 1);
        expect(result.breathingPattern, BreathingPatternType.boxBreathing);
      });

      test('works at boundary hour 16', () {
        final result = selectRecovery(hour: 16, sessionCount: 2);
        expect(result.breathingPattern, BreathingPatternType.boxBreathing);
      });

      test('3+ sessions upgrades to fullBreathing', () {
        final result = selectRecovery(hour: 14, sessionCount: 3);
        expect(result.type, RecoveryType.fullBreathing);
        expect(result.durationSeconds, greaterThanOrEqualTo(300));
      });
    });

    group('evening (17-21)', () {
      test('recommends 4-7-8 breathing', () {
        final result = selectRecovery(hour: 19, sessionCount: 1);
        expect(result.breathingPattern, BreathingPatternType.breathing478);
      });

      test('works at boundary hour 17', () {
        final result = selectRecovery(hour: 17, sessionCount: 1);
        expect(result.breathingPattern, BreathingPatternType.breathing478);
      });

      test('works at boundary hour 21', () {
        final result = selectRecovery(hour: 21, sessionCount: 2);
        expect(result.breathingPattern, BreathingPatternType.breathing478);
      });

      test('is fullBreathing type', () {
        final result = selectRecovery(hour: 19, sessionCount: 1);
        expect(result.type, RecoveryType.fullBreathing);
      });
    });

    group('late night (22-4)', () {
      test('recommends 4-7-8 breathing at hour 22', () {
        final result = selectRecovery(hour: 22, sessionCount: 1);
        expect(result.breathingPattern, BreathingPatternType.breathing478);
      });

      test('recommends 4-7-8 breathing at hour 0', () {
        final result = selectRecovery(hour: 0, sessionCount: 1);
        expect(result.breathingPattern, BreathingPatternType.breathing478);
      });

      test('recommends 4-7-8 breathing at hour 3', () {
        final result = selectRecovery(hour: 3, sessionCount: 2);
        expect(result.breathingPattern, BreathingPatternType.breathing478);
      });

      test('is shortBreathwork type', () {
        final result = selectRecovery(hour: 23, sessionCount: 1);
        expect(result.type, RecoveryType.shortBreathwork);
      });

      test('duration is 3 min', () {
        final result = selectRecovery(hour: 1, sessionCount: 1);
        expect(result.durationSeconds, 180);
      });
    });

    group('heavy usage (4+ sessions)', () {
      test('recommends resonance breathing', () {
        final result = selectRecovery(hour: 14, sessionCount: 4);
        expect(
            result.breathingPattern, BreathingPatternType.resonanceBreathing);
      });

      test('overrides time-of-day at any hour', () {
        for (final hour in [6, 14, 19, 23]) {
          final result = selectRecovery(hour: hour, sessionCount: 5);
          expect(
              result.breathingPattern, BreathingPatternType.resonanceBreathing,
              reason: 'hour=$hour with 5 sessions should be resonance');
        }
      });

      test('is shortBreathwork type (keep it brief)', () {
        final result = selectRecovery(hour: 10, sessionCount: 4);
        expect(result.type, RecoveryType.shortBreathwork);
      });

      test('duration is 2 min', () {
        final result = selectRecovery(hour: 10, sessionCount: 4);
        expect(result.durationSeconds, 120);
      });
    });

    group('edge cases', () {
      test('hour 23 is late night', () {
        final result = selectRecovery(hour: 23, sessionCount: 1);
        expect(result.breathingPattern, BreathingPatternType.breathing478);
      });

      test('hour 4 is late night', () {
        final result = selectRecovery(hour: 4, sessionCount: 1);
        expect(result.breathingPattern, BreathingPatternType.breathing478);
      });

      test('every result has non-empty title and description', () {
        for (var hour = 0; hour < 24; hour++) {
          for (final count in [0, 1, 3, 5]) {
            final result = selectRecovery(hour: hour, sessionCount: count);
            expect(result.title, isNotEmpty,
                reason: 'hour=$hour, count=$count');
            expect(result.description, isNotEmpty,
                reason: 'hour=$hour, count=$count');
          }
        }
      });

      test('every result has positive durationSeconds', () {
        for (var hour = 0; hour < 24; hour++) {
          for (final count in [0, 1, 3, 5]) {
            final result = selectRecovery(hour: hour, sessionCount: count);
            expect(result.durationSeconds, greaterThan(0),
                reason: 'hour=$hour, count=$count');
          }
        }
      });
    });
  });

  group('selectRecovery - with biometrics', () {
    test('declining HRV recommends 4-7-8', () {
      final result = selectRecovery(
        hour: 10,
        sessionCount: 2,
        snapshot: const BiometricSnapshot(
          avgRmssd: 30.0,
          hrvTrend: -0.5,
          sessionDurationMinutes: 90,
        ),
      );
      expect(result.breathingPattern, BreathingPatternType.breathing478);
      expect(result.type, RecoveryType.fullBreathing);
    });

    test('improving HRV recommends microReset', () {
      final result = selectRecovery(
        hour: 10,
        sessionCount: 2,
        snapshot: const BiometricSnapshot(
          avgRmssd: 60.0,
          hrvTrend: 0.5,
          sessionDurationMinutes: 90,
        ),
      );
      expect(result.type, RecoveryType.microReset);
    });

    test('stable HRV recommends resonance', () {
      final result = selectRecovery(
        hour: 10,
        sessionCount: 2,
        snapshot: const BiometricSnapshot(
          avgRmssd: 45.0,
          hrvTrend: 0.0,
          sessionDurationMinutes: 90,
        ),
      );
      expect(result.breathingPattern, BreathingPatternType.resonanceBreathing);
      expect(result.type, RecoveryType.shortBreathwork);
    });

    test('biometric path overrides heuristic', () {
      // Evening normally → 4-7-8, but improving HRV → microReset.
      final result = selectRecovery(
        hour: 19,
        sessionCount: 2,
        snapshot: const BiometricSnapshot(
          avgRmssd: 65.0,
          hrvTrend: 0.3,
          sessionDurationMinutes: 60,
        ),
      );
      expect(result.type, RecoveryType.microReset);
    });

    test('trend boundary -0.1 is stable (not declining)', () {
      final result = selectRecovery(
        hour: 10,
        sessionCount: 1,
        snapshot: const BiometricSnapshot(
          avgRmssd: 40.0,
          hrvTrend: -0.1,
          sessionDurationMinutes: 45,
        ),
      );
      // -0.1 is not < -0.1, so falls through to stable.
      expect(result.type, RecoveryType.shortBreathwork);
    });

    test('trend boundary +0.1 is stable (not improving)', () {
      final result = selectRecovery(
        hour: 10,
        sessionCount: 1,
        snapshot: const BiometricSnapshot(
          avgRmssd: 40.0,
          hrvTrend: 0.1,
          sessionDurationMinutes: 45,
        ),
      );
      // 0.1 is not > 0.1, so falls through to stable.
      expect(result.type, RecoveryType.shortBreathwork);
    });
  });
}
