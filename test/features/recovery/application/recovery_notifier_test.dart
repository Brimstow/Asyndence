import 'package:flutter_test/flutter_test.dart';

import 'package:pulse/features/recovery/application/recovery_notifier.dart';
import 'package:pulse/features/recovery/domain/entities/biometric_snapshot.dart';

void main() {
  group('computeAdaptiveMultiplier', () {
    BiometricSnapshot snap({required double hrvTrend}) => BiometricSnapshot(
          avgRmssd: 50.0,
          hrvTrend: hrvTrend,
          sessionDurationMinutes: 25,
        );

    // ── Crashed HRV (trend < -0.3) → 1.5 ──
    test('returns 1.5 when HRV trend is strongly declining (< -0.3)', () {
      expect(computeAdaptiveMultiplier(snap(hrvTrend: -0.5)), 1.5);
      expect(computeAdaptiveMultiplier(snap(hrvTrend: -1.0)), 1.5);
    });

    test('returns 1.5 at boundary trend = -0.31', () {
      expect(computeAdaptiveMultiplier(snap(hrvTrend: -0.31)), 1.5);
    });

    // ── Declining HRV (-0.3 ≤ trend < -0.1) → 1.25 ──
    test('returns 1.25 when HRV trend is moderately declining', () {
      expect(computeAdaptiveMultiplier(snap(hrvTrend: -0.2)), 1.25);
      expect(computeAdaptiveMultiplier(snap(hrvTrend: -0.15)), 1.25);
    });

    test('returns 1.25 at boundary trend = -0.3 (not < -0.3)', () {
      expect(computeAdaptiveMultiplier(snap(hrvTrend: -0.3)), 1.25);
    });

    test('returns 1.25 at boundary trend = -0.11', () {
      expect(computeAdaptiveMultiplier(snap(hrvTrend: -0.11)), 1.25);
    });

    // ── Stable HRV (-0.1 ≤ trend ≤ 0.1) → 1.0 ──
    test('returns 1.0 when HRV trend is stable', () {
      expect(computeAdaptiveMultiplier(snap(hrvTrend: 0.0)), 1.0);
      expect(computeAdaptiveMultiplier(snap(hrvTrend: 0.05)), 1.0);
      expect(computeAdaptiveMultiplier(snap(hrvTrend: -0.05)), 1.0);
    });

    test('returns 1.0 at boundary trend = -0.1 (not < -0.1)', () {
      expect(computeAdaptiveMultiplier(snap(hrvTrend: -0.1)), 1.0);
    });

    test('returns 1.0 at boundary trend = 0.1 (≤ 0.1)', () {
      expect(computeAdaptiveMultiplier(snap(hrvTrend: 0.1)), 1.0);
    });

    // ── Rising HRV (0.1 < trend ≤ 0.3) → 0.85 ──
    test('returns 0.85 when HRV trend is moderately improving', () {
      expect(computeAdaptiveMultiplier(snap(hrvTrend: 0.2)), 0.85);
      expect(computeAdaptiveMultiplier(snap(hrvTrend: 0.15)), 0.85);
    });

    test('returns 0.85 at boundary trend = 0.11', () {
      expect(computeAdaptiveMultiplier(snap(hrvTrend: 0.11)), 0.85);
    });

    test('returns 0.85 at boundary trend = 0.3 (≤ 0.3)', () {
      expect(computeAdaptiveMultiplier(snap(hrvTrend: 0.3)), 0.85);
    });

    // ── Strongly rising HRV (trend > 0.3) → 0.75 ──
    test('returns 0.75 when HRV trend is strongly improving (> 0.3)', () {
      expect(computeAdaptiveMultiplier(snap(hrvTrend: 0.5)), 0.75);
      expect(computeAdaptiveMultiplier(snap(hrvTrend: 1.0)), 0.75);
    });

    test('returns 0.75 at boundary trend = 0.31', () {
      expect(computeAdaptiveMultiplier(snap(hrvTrend: 0.31)), 0.75);
    });

    // ── avgRmssd and sessionDurationMinutes don't affect result ──
    test('result depends only on hrvTrend, not avgRmssd', () {
      final low = BiometricSnapshot(
          avgRmssd: 10.0, hrvTrend: 0.0, sessionDurationMinutes: 25);
      final high = BiometricSnapshot(
          avgRmssd: 200.0, hrvTrend: 0.0, sessionDurationMinutes: 25);
      expect(computeAdaptiveMultiplier(low),
          computeAdaptiveMultiplier(high));
    });
  });
}
