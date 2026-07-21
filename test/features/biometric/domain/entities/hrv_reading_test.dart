import 'package:flutter_test/flutter_test.dart';
import 'package:asyndence/features/biometric/domain/entities/hrv_reading.dart';
import 'package:asyndence/features/biometric/domain/enums/biometric_data_source_type.dart';
import 'package:asyndence/features/biometric/domain/value_objects/hrv_metrics.dart';

void main() {
  HrvReading readingFrom(BiometricDataSourceType source) {
    final now = DateTime(2026);
    return HrvReading(
      id: 'reading-${source.name}',
      metrics: HrvMetrics(calculatedAt: now),
      timestamp: now,
      dataSource: source,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('HrvReading data source', () {
    test('identifies mock readings', () {
      final reading = readingFrom(BiometricDataSourceType.mock);

      expect(reading.isMockData, isTrue);
      expect(reading.isRealData, isFalse);
    });

    test('identifies BLE readings as real', () {
      final reading = readingFrom(BiometricDataSourceType.ble);

      expect(reading.isMockData, isFalse);
      expect(reading.isRealData, isTrue);
    });

    test('identifies health platform readings as real', () {
      final reading = readingFrom(BiometricDataSourceType.health);

      expect(reading.isMockData, isFalse);
      expect(reading.isRealData, isTrue);
    });
  });
}
