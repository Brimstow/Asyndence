import 'package:flutter_test/flutter_test.dart';
import 'package:asyndence/features/biometric/domain/value_objects/hrv_metrics.dart';

void main() {
  group('HrvMetrics', () {
    test('creates instance with all metrics', () {
      final metrics = HrvMetrics(
        rmssd: 45.0,
        sdnn: 62.0,
        pnn50: 25.0,
        meanHr: 72.0,
        lfPower: 500.0,
        hfPower: 800.0,
        lfHfRatio: 0.625,
        totalPower: 1300.0,
        rrCount: 120,
        calculatedAt: DateTime(2024, 1, 1, 10, 0),
      );

      expect(metrics.rmssd, 45.0);
      expect(metrics.sdnn, 62.0);
      expect(metrics.pnn50, 25.0);
      expect(metrics.meanHr, 72.0);
      expect(metrics.lfPower, 500.0);
      expect(metrics.hfPower, 800.0);
      expect(metrics.lfHfRatio, 0.625);
      expect(metrics.totalPower, 1300.0);
      expect(metrics.rrCount, 120);
    });

    test('creates instance with minimal metrics', () {
      final metrics = HrvMetrics(
        rmssd: 45.0,
        calculatedAt: DateTime(2024, 1, 1, 10, 0),
      );

      expect(metrics.rmssd, 45.0);
      expect(metrics.sdnn, isNull);
      expect(metrics.pnn50, isNull);
      expect(metrics.meanHr, isNull);
    });

    group('hasRmssd', () {
      test('returns true when RMSSD is present and positive', () {
        final metrics = HrvMetrics(
          rmssd: 45.0,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(metrics.hasRmssd, isTrue);
      });

      test('returns false when RMSSD is null', () {
        final metrics = HrvMetrics(
          rmssd: null,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(metrics.hasRmssd, isFalse);
      });

      test('returns false when RMSSD is zero', () {
        final metrics = HrvMetrics(
          rmssd: 0.0,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(metrics.hasRmssd, isFalse);
      });

      test('returns false when RMSSD is negative', () {
        final metrics = HrvMetrics(
          rmssd: -5.0,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(metrics.hasRmssd, isFalse);
      });
    });

    group('hasSdnn', () {
      test('returns true when SDNN is present and positive', () {
        final metrics = HrvMetrics(
          sdnn: 62.0,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(metrics.hasSdnn, isTrue);
      });

      test('returns false when SDNN is null', () {
        final metrics = HrvMetrics(
          sdnn: null,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(metrics.hasSdnn, isFalse);
      });
    });

    group('isValid', () {
      test('returns true with valid RMSSD and sufficient RR count', () {
        final metrics = HrvMetrics(
          rmssd: 45.0,
          rrCount: 30,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(metrics.isValid, isTrue);
      });

      test('returns true with valid SDNN and sufficient RR count', () {
        final metrics = HrvMetrics(
          sdnn: 62.0,
          rrCount: 30,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(metrics.isValid, isTrue);
      });

      test('returns false with insufficient RR count', () {
        final metrics = HrvMetrics(
          rmssd: 45.0,
          rrCount: 29,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(metrics.isValid, isFalse);
      });

      test('returns false with no RMSSD or SDNN', () {
        final metrics = HrvMetrics(
          rrCount: 50,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(metrics.isValid, isFalse);
      });

      test('returns false with null RR count', () {
        final metrics = HrvMetrics(
          rmssd: 45.0,
          rrCount: null,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(metrics.isValid, isFalse);
      });
    });

    group('qualityScore', () {
      test('returns 0.0 for invalid metrics', () {
        final metrics = HrvMetrics(
          rmssd: null,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(metrics.qualityScore, 0.0);
      });

      test('returns higher score with more complete metrics', () {
        final minimalMetrics = HrvMetrics(
          rmssd: 45.0,
          rrCount: 30,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        final completeMetrics = HrvMetrics(
          rmssd: 45.0,
          sdnn: 62.0,
          lfPower: 500.0,
          hfPower: 800.0,
          rrCount: 120,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(
          completeMetrics.qualityScore,
          greaterThan(minimalMetrics.qualityScore),
        );
      });

      test('returns higher score with more RR intervals', () {
        final lowRrMetrics = HrvMetrics(
          rmssd: 45.0,
          rrCount: 30,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        final highRrMetrics = HrvMetrics(
          rmssd: 45.0,
          rrCount: 120,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(
          highRrMetrics.qualityScore,
          greaterThan(lowRrMetrics.qualityScore),
        );
      });

      test('quality score is between 0.0 and 1.0', () {
        final metrics = HrvMetrics(
          rmssd: 45.0,
          sdnn: 62.0,
          lfPower: 500.0,
          hfPower: 800.0,
          rrCount: 120,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(metrics.qualityScore, greaterThanOrEqualTo(0.0));
        expect(metrics.qualityScore, lessThanOrEqualTo(1.0));
      });
    });

    group('JSON serialization', () {
      test('serializes to JSON correctly', () {
        final metrics = HrvMetrics(
          rmssd: 45.0,
          sdnn: 62.0,
          pnn50: 25.0,
          meanHr: 72.0,
          rrCount: 120,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        final json = metrics.toJson();

        expect(json['rmssd'], 45.0);
        expect(json['sdnn'], 62.0);
        expect(json['pnn50'], 25.0);
        expect(json['meanHr'], 72.0);
        expect(json['rrCount'], 120);
        expect(json['calculatedAt'], isNotNull);
      });

      test('deserializes from JSON correctly', () {
        final json = {
          'rmssd': 45.0,
          'sdnn': 62.0,
          'pnn50': 25.0,
          'meanHr': 72.0,
          'rrCount': 120,
          'calculatedAt': '2024-01-01T10:00:00.000',
        };

        final metrics = HrvMetrics.fromJson(json);

        expect(metrics.rmssd, 45.0);
        expect(metrics.sdnn, 62.0);
        expect(metrics.pnn50, 25.0);
        expect(metrics.meanHr, 72.0);
        expect(metrics.rrCount, 120);
      });

      test('handles null values in JSON', () {
        final json = {
          'rmssd': 45.0,
          'sdnn': null,
          'pnn50': null,
          'calculatedAt': '2024-01-01T10:00:00.000',
        };

        final metrics = HrvMetrics.fromJson(json);

        expect(metrics.rmssd, 45.0);
        expect(metrics.sdnn, isNull);
        expect(metrics.pnn50, isNull);
      });
    });

    group('equality', () {
      test('two instances with same values are equal', () {
        final metrics1 = HrvMetrics(
          rmssd: 45.0,
          sdnn: 62.0,
          rrCount: 120,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        final metrics2 = HrvMetrics(
          rmssd: 45.0,
          sdnn: 62.0,
          rrCount: 120,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(metrics1, equals(metrics2));
      });

      test('two instances with different values are not equal', () {
        final metrics1 = HrvMetrics(
          rmssd: 45.0,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        final metrics2 = HrvMetrics(
          rmssd: 50.0,
          calculatedAt: DateTime(2024, 1, 1, 10, 0),
        );

        expect(metrics1, isNot(equals(metrics2)));
      });
    });
  });
}

