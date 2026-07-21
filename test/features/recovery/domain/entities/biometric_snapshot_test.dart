import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/recovery/domain/entities/biometric_snapshot.dart';

void main() {
  group('BiometricSnapshot', () {
    test('creates with required fields', () {
      const snapshot = BiometricSnapshot(
        avgRmssd: 45.0,
        hrvTrend: -0.15,
        sessionDurationMinutes: 25,
      );

      expect(snapshot.avgRmssd, 45.0);
      expect(snapshot.hrvTrend, -0.15);
      expect(snapshot.sessionDurationMinutes, 25);
    });

    test('equality based on all fields', () {
      const a = BiometricSnapshot(
        avgRmssd: 45.0,
        hrvTrend: 0.1,
        sessionDurationMinutes: 25,
      );
      const b = BiometricSnapshot(
        avgRmssd: 45.0,
        hrvTrend: 0.1,
        sessionDurationMinutes: 25,
      );
      const c = BiometricSnapshot(
        avgRmssd: 50.0,
        hrvTrend: 0.1,
        sessionDurationMinutes: 25,
      );

      expect(a, b);
      expect(a, isNot(c));
    });

    test('copyWith changes specific fields', () {
      const original = BiometricSnapshot(
        avgRmssd: 45.0,
        hrvTrend: 0.0,
        sessionDurationMinutes: 25,
      );

      final modified = original.copyWith(hrvTrend: -0.5);

      expect(modified.avgRmssd, 45.0);
      expect(modified.hrvTrend, -0.5);
      expect(modified.sessionDurationMinutes, 25);
    });
  });
}
