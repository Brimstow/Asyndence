import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/domain/enums/breathing_pattern_type.dart';
import 'package:asyndence/features/recovery/domain/entities/biometric_snapshot.dart';
import 'package:asyndence/features/recovery/domain/entities/recovery_protocol.dart';
import 'package:asyndence/features/recovery/domain/enums/recovery_type.dart';

void main() {
  group('RecoveryProtocol', () {
    test('stores all required fields', () {
      const protocol = RecoveryProtocol(
        type: RecoveryType.shortBreathwork,
        title: 'Test Protocol',
        description: 'A test protocol',
        durationSeconds: 180,
        breathingPattern: BreathingPatternType.boxBreathing,
        breathingCycles: 4,
      );

      expect(protocol.type, RecoveryType.shortBreathwork);
      expect(protocol.title, 'Test Protocol');
      expect(protocol.description, 'A test protocol');
      expect(protocol.durationSeconds, 180);
      expect(protocol.breathingPattern, BreathingPatternType.boxBreathing);
      expect(protocol.breathingCycles, 4);
    });

    test('optional fields default to null', () {
      const protocol = RecoveryProtocol(
        type: RecoveryType.microReset,
        title: 'Quick Reset',
        description: 'A quick reset',
        durationSeconds: 45,
      );

      expect(protocol.breathingPattern, isNull);
      expect(protocol.breathingCycles, isNull);
    });

    test('equality works', () {
      const a = RecoveryProtocol(
        type: RecoveryType.microReset,
        title: 'Quick Reset',
        description: 'A quick reset',
        durationSeconds: 45,
      );
      const b = RecoveryProtocol(
        type: RecoveryType.microReset,
        title: 'Quick Reset',
        description: 'A quick reset',
        durationSeconds: 45,
      );

      expect(a, equals(b));
    });

    test('different fields are not equal', () {
      const a = RecoveryProtocol(
        type: RecoveryType.microReset,
        title: 'Quick Reset',
        description: 'A quick reset',
        durationSeconds: 45,
      );
      const b = RecoveryProtocol(
        type: RecoveryType.fullBreathing,
        title: 'Full Breathing',
        description: 'A full session',
        durationSeconds: 300,
      );

      expect(a, isNot(equals(b)));
    });
  });

  group('BiometricSnapshot', () {
    test('stores all fields', () {
      const snapshot = BiometricSnapshot(
        avgRmssd: 45.0,
        hrvTrend: -0.2,
        sessionDurationMinutes: 90,
      );

      expect(snapshot.avgRmssd, 45.0);
      expect(snapshot.hrvTrend, -0.2);
      expect(snapshot.sessionDurationMinutes, 90);
    });

    test('equality works', () {
      const a = BiometricSnapshot(
        avgRmssd: 45.0,
        hrvTrend: 0.0,
        sessionDurationMinutes: 60,
      );
      const b = BiometricSnapshot(
        avgRmssd: 45.0,
        hrvTrend: 0.0,
        sessionDurationMinutes: 60,
      );

      expect(a, equals(b));
    });
  });

  group('RecoveryType', () {
    test('all values have labels', () {
      for (final type in RecoveryType.values) {
        expect(type.label, isNotEmpty);
      }
    });

    test('all values have duration ranges', () {
      for (final type in RecoveryType.values) {
        expect(type.durationRange, isNotEmpty);
      }
    });
  });
}
