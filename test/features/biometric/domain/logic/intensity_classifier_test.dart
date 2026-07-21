import 'package:flutter_test/flutter_test.dart';
import 'package:asyndence/features/biometric/domain/entities/hrv_reading.dart';
import 'package:asyndence/features/biometric/domain/enums/intensity_level.dart';
import 'package:asyndence/features/biometric/domain/logic/intensity_classifier.dart';
import 'package:asyndence/features/biometric/domain/value_objects/hrv_metrics.dart';

void main() {
  group('classifyIntensity', () {
    test('returns stable with insufficient data (< 3 readings)', () {
      final readings = [
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 0)),
        _createReading(rmssd: 52.0, timestamp: DateTime(2024, 1, 1, 10, 5)),
      ];

      final result = classifyIntensity(readings);

      expect(result, IntensityLevel.stable);
    });

    test('returns stable with no valid readings', () {
      final readings = [
        _createReading(rmssd: null, timestamp: DateTime(2024, 1, 1, 10, 0)),
        _createReading(rmssd: null, timestamp: DateTime(2024, 1, 1, 10, 5)),
        _createReading(rmssd: null, timestamp: DateTime(2024, 1, 1, 10, 10)),
      ];

      final result = classifyIntensity(readings);

      expect(result, IntensityLevel.stable);
    });

    test('classifies as crashed when HRV drops > 20% from baseline', () {
      final readings = [
        // Baseline: avg = 50ms
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 0)),
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 5)),
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 10)),
        // Recent: avg = 38ms (24% drop)
        _createReading(rmssd: 38.0, timestamp: DateTime(2024, 1, 1, 10, 15)),
        _createReading(rmssd: 38.0, timestamp: DateTime(2024, 1, 1, 10, 20)),
        _createReading(rmssd: 38.0, timestamp: DateTime(2024, 1, 1, 10, 25)),
      ];

      final result = classifyIntensity(readings);

      expect(result, IntensityLevel.crashed);
    });

    test('classifies as declining when HRV drops 10-20% from baseline', () {
      final readings = [
        // Baseline: avg = 50ms
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 0)),
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 5)),
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 10)),
        // Recent: avg = 43ms (14% drop)
        _createReading(rmssd: 43.0, timestamp: DateTime(2024, 1, 1, 10, 15)),
        _createReading(rmssd: 43.0, timestamp: DateTime(2024, 1, 1, 10, 20)),
        _createReading(rmssd: 43.0, timestamp: DateTime(2024, 1, 1, 10, 25)),
      ];

      final result = classifyIntensity(readings);

      expect(result, IntensityLevel.declining);
    });

    test('classifies as stable when HRV changes within ±10% of baseline', () {
      final readings = [
        // Baseline: avg = 50ms
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 0)),
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 5)),
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 10)),
        // Recent: avg = 48ms (4% drop)
        _createReading(rmssd: 48.0, timestamp: DateTime(2024, 1, 1, 10, 15)),
        _createReading(rmssd: 48.0, timestamp: DateTime(2024, 1, 1, 10, 20)),
        _createReading(rmssd: 48.0, timestamp: DateTime(2024, 1, 1, 10, 25)),
      ];

      final result = classifyIntensity(readings);

      expect(result, IntensityLevel.stable);
    });

    test('classifies as rising when HRV increases > 10% from baseline', () {
      final readings = [
        // Baseline: avg = 50ms
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 0)),
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 5)),
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 10)),
        // Recent: avg = 58ms (16% increase)
        _createReading(rmssd: 58.0, timestamp: DateTime(2024, 1, 1, 10, 15)),
        _createReading(rmssd: 58.0, timestamp: DateTime(2024, 1, 1, 10, 20)),
        _createReading(rmssd: 58.0, timestamp: DateTime(2024, 1, 1, 10, 25)),
      ];

      final result = classifyIntensity(readings);

      expect(result, IntensityLevel.rising);
    });

    test('handles readings with mixed timestamps correctly', () {
      final readings = [
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 10)),
        _createReading(
          rmssd: 50.0,
          timestamp: DateTime(2024, 1, 1, 10, 0),
        ), // Out of order
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 5)),
        _createReading(rmssd: 60.0, timestamp: DateTime(2024, 1, 1, 10, 15)),
        _createReading(rmssd: 60.0, timestamp: DateTime(2024, 1, 1, 10, 20)),
        _createReading(rmssd: 60.0, timestamp: DateTime(2024, 1, 1, 10, 25)),
      ];

      final result = classifyIntensity(readings);

      // Should sort by timestamp and classify correctly
      expect(result, IntensityLevel.rising);
    });
  });

  group('calculateAverageRmssd', () {
    test('returns null with no readings', () {
      final result = calculateAverageRmssd([]);
      expect(result, isNull);
    });

    test('returns null with no valid readings', () {
      final readings = [
        _createReading(rmssd: null, timestamp: DateTime(2024, 1, 1, 10, 0)),
        _createReading(rmssd: null, timestamp: DateTime(2024, 1, 1, 10, 5)),
      ];

      final result = calculateAverageRmssd(readings);
      expect(result, isNull);
    });

    test('calculates average correctly with valid readings', () {
      final readings = [
        _createReading(rmssd: 40.0, timestamp: DateTime(2024, 1, 1, 10, 0)),
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 5)),
        _createReading(rmssd: 60.0, timestamp: DateTime(2024, 1, 1, 10, 10)),
      ];

      final result = calculateAverageRmssd(readings);
      expect(result, 50.0);
    });

    test('ignores invalid readings in calculation', () {
      final readings = [
        _createReading(rmssd: 40.0, timestamp: DateTime(2024, 1, 1, 10, 0)),
        _createReading(rmssd: null, timestamp: DateTime(2024, 1, 1, 10, 5)),
        _createReading(rmssd: 60.0, timestamp: DateTime(2024, 1, 1, 10, 10)),
      ];

      final result = calculateAverageRmssd(readings);
      expect(result, 50.0); // (40 + 60) / 2
    });
  });

  group('calculateHrvTrendSlope', () {
    test('returns null with insufficient data (< 2 readings)', () {
      final readings = [
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 0)),
      ];

      final result = calculateHrvTrendSlope(readings);
      expect(result, isNull);
    });

    test('returns null with no valid readings', () {
      final readings = [
        _createReading(rmssd: null, timestamp: DateTime(2024, 1, 1, 10, 0)),
        _createReading(rmssd: null, timestamp: DateTime(2024, 1, 1, 10, 5)),
      ];

      final result = calculateHrvTrendSlope(readings);
      expect(result, isNull);
    });

    test('calculates positive slope for improving HRV', () {
      final readings = [
        _createReading(rmssd: 40.0, timestamp: DateTime(2024, 1, 1, 10, 0)),
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 5)),
        _createReading(rmssd: 60.0, timestamp: DateTime(2024, 1, 1, 10, 10)),
      ];

      final result = calculateHrvTrendSlope(readings);
      expect(result, greaterThan(0));
    });

    test('calculates negative slope for declining HRV', () {
      final readings = [
        _createReading(rmssd: 60.0, timestamp: DateTime(2024, 1, 1, 10, 0)),
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 5)),
        _createReading(rmssd: 40.0, timestamp: DateTime(2024, 1, 1, 10, 10)),
      ];

      final result = calculateHrvTrendSlope(readings);
      expect(result, lessThan(0));
    });

    test('calculates near-zero slope for stable HRV', () {
      final readings = [
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 0)),
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 5)),
        _createReading(rmssd: 50.0, timestamp: DateTime(2024, 1, 1, 10, 10)),
      ];

      final result = calculateHrvTrendSlope(readings);
      expect(result, closeTo(0, 0.01));
    });
  });
}

// Helper function to create test readings
HrvReading _createReading({
  required double? rmssd,
  required DateTime timestamp,
}) => HrvReading(
  id: 'test-${timestamp.millisecondsSinceEpoch}',
  metrics: HrvMetrics(
    rmssd: rmssd,
    sdnn: rmssd != null ? rmssd * 1.2 : null,
    rrCount: rmssd != null
        ? 50
        : null, // Minimum 30 required for valid readings
    calculatedAt: timestamp,
  ),
  timestamp: timestamp,
  createdAt: timestamp,
  updatedAt: timestamp,
);

