import 'package:flutter_test/flutter_test.dart';

import 'package:pulse/features/recovery/application/recovery_notifier.dart';
import 'package:pulse/features/recovery/domain/entities/biometric_snapshot.dart';

void main() {
  group('computeAdaptiveMultiplier', () {
    test('crashed HRV (trend < -0.3) returns 1.5', () {
      const snapshot = BiometricSnapshot(
        avgRmssd: 20,
        hrvTrend: -0.5,
        sessionDurationMinutes: 25,
      );
      expect(computeAdaptiveMultiplier(snapshot), 1.5);
    });

    test('declining HRV (trend -0.3 to -0.1) returns 1.25', () {
      const snapshot = BiometricSnapshot(
        avgRmssd: 30,
        hrvTrend: -0.2,
        sessionDurationMinutes: 25,
      );
      expect(computeAdaptiveMultiplier(snapshot), 1.25);
    });

    test('boundary at -0.3 returns 1.5', () {
      const snapshot = BiometricSnapshot(
        avgRmssd: 30,
        hrvTrend: -0.31,
        sessionDurationMinutes: 25,
      );
      expect(computeAdaptiveMultiplier(snapshot), 1.5);
    });

    test('stable HRV (trend -0.1 to +0.1) returns 1.0', () {
      const snapshot = BiometricSnapshot(
        avgRmssd: 45,
        hrvTrend: 0.0,
        sessionDurationMinutes: 25,
      );
      expect(computeAdaptiveMultiplier(snapshot), 1.0);
    });

    test('boundary at exactly -0.1 returns 1.0', () {
      const snapshot = BiometricSnapshot(
        avgRmssd: 45,
        hrvTrend: -0.1,
        sessionDurationMinutes: 25,
      );
      expect(computeAdaptiveMultiplier(snapshot), 1.0);
    });

    test('rising HRV (trend +0.1 to +0.3) returns 0.85', () {
      const snapshot = BiometricSnapshot(
        avgRmssd: 55,
        hrvTrend: 0.2,
        sessionDurationMinutes: 25,
      );
      expect(computeAdaptiveMultiplier(snapshot), 0.85);
    });

    test('boundary at exactly +0.1 returns 1.0', () {
      const snapshot = BiometricSnapshot(
        avgRmssd: 55,
        hrvTrend: 0.1,
        sessionDurationMinutes: 25,
      );
      expect(computeAdaptiveMultiplier(snapshot), 1.0);
    });

    test('strongly rising HRV (trend > +0.3) returns 0.75', () {
      const snapshot = BiometricSnapshot(
        avgRmssd: 70,
        hrvTrend: 0.5,
        sessionDurationMinutes: 25,
      );
      expect(computeAdaptiveMultiplier(snapshot), 0.75);
    });

    test('boundary at exactly +0.3 returns 0.85', () {
      const snapshot = BiometricSnapshot(
        avgRmssd: 60,
        hrvTrend: 0.3,
        sessionDurationMinutes: 25,
      );
      expect(computeAdaptiveMultiplier(snapshot), 0.85);
    });

    test('extreme negative trend returns 1.5', () {
      const snapshot = BiometricSnapshot(
        avgRmssd: 10,
        hrvTrend: -1.0,
        sessionDurationMinutes: 50,
      );
      expect(computeAdaptiveMultiplier(snapshot), 1.5);
    });

    test('extreme positive trend returns 0.75', () {
      const snapshot = BiometricSnapshot(
        avgRmssd: 90,
        hrvTrend: 1.0,
        sessionDurationMinutes: 15,
      );
      expect(computeAdaptiveMultiplier(snapshot), 0.75);
    });

    test('does not depend on avgRmssd value', () {
      const lowRmssd = BiometricSnapshot(
        avgRmssd: 10,
        hrvTrend: 0.0,
        sessionDurationMinutes: 25,
      );
      const highRmssd = BiometricSnapshot(
        avgRmssd: 100,
        hrvTrend: 0.0,
        sessionDurationMinutes: 25,
      );
      expect(computeAdaptiveMultiplier(lowRmssd),
          computeAdaptiveMultiplier(highRmssd));
    });

    test('does not depend on session duration', () {
      const short = BiometricSnapshot(
        avgRmssd: 45,
        hrvTrend: -0.2,
        sessionDurationMinutes: 5,
      );
      const long = BiometricSnapshot(
        avgRmssd: 45,
        hrvTrend: -0.2,
        sessionDurationMinutes: 90,
      );
      expect(
          computeAdaptiveMultiplier(short), computeAdaptiveMultiplier(long));
    });
  });
}
