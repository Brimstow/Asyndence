import 'package:flutter_test/flutter_test.dart';
import 'package:asyndence/features/biometric/data/models/hrv_reading_model.dart';
import 'package:asyndence/features/biometric/domain/entities/hrv_reading.dart';
import 'package:asyndence/features/biometric/domain/enums/biometric_data_source_type.dart';
import 'package:asyndence/features/biometric/domain/value_objects/hrv_metrics.dart';

void main() {
  group('HrvReadingModel', () {
    final timestamp = DateTime(2026, 5, 2, 11, 0);
    final calc = DateTime(2026, 5, 2, 11, 0, 5);
    final created = DateTime(2026, 5, 2, 10, 59);
    final updated = DateTime(2026, 5, 2, 11, 1);

    HrvMetrics fullMetrics() => HrvMetrics(
          rmssd: 42.5,
          sdnn: 55.0,
          pnn50: 12.0,
          meanHr: 64.0,
          lfPower: 1200.0,
          hfPower: 800.0,
          lfHfRatio: 1.5,
          totalPower: 2200.0,
          rrCount: 75,
          calculatedAt: calc,
        );

    HrvReading buildReading({
      HrvMetrics? metrics,
      String? sessionId = 'session-1',
      String? deviceId = 'ble-device',
      BiometricDataSourceType source = BiometricDataSourceType.ble,
      bool synced = false,
      DateTime? serverUpdatedAt,
      DateTime? syncedAt,
    }) =>
        HrvReading(
          id: 'reading-1',
          timestamp: timestamp,
          metrics: metrics ?? fullMetrics(),
          sessionId: sessionId,
          deviceId: deviceId,
          dataSource: source,
          synced: synced,
          createdAt: created,
          updatedAt: updated,
          serverUpdatedAt: serverUpdatedAt,
          syncedAt: syncedAt,
        );

    test('fromDomain flattens every HRV metric field', () {
      final model = HrvReadingModel.fromDomain(buildReading());

      expect(model.id, 'reading-1');
      expect(model.timestamp, timestamp);
      expect(model.rmssd, 42.5);
      expect(model.sdnn, 55.0);
      expect(model.pnn50, 12.0);
      expect(model.meanHr, 64.0);
      expect(model.lfPower, 1200.0);
      expect(model.hfPower, 800.0);
      expect(model.lfHfRatio, 1.5);
      expect(model.totalPower, 2200.0);
      expect(model.rrCount, 75);
      expect(model.calculatedAt, calc);
      expect(model.sessionId, 'session-1');
      expect(model.deviceId, 'ble-device');
      expect(model.synced, false);
      expect(model.createdAt, created);
      expect(model.updatedAt, updated);
      expect(model.dataSource, 'ble');
    });

    test('round-trip preserves metrics, source, and sync metadata', () {
      final reading = buildReading(
        source: BiometricDataSourceType.health,
        synced: true,
        serverUpdatedAt: updated,
        syncedAt: updated,
      );

      final restored = HrvReadingModel.fromDomain(reading).toDomain();

      expect(restored.id, reading.id);
      expect(restored.timestamp, reading.timestamp);
      expect(restored.sessionId, reading.sessionId);
      expect(restored.deviceId, reading.deviceId);
      expect(restored.dataSource, BiometricDataSourceType.health);
      expect(restored.synced, true);
      expect(restored.createdAt, created);
      expect(restored.updatedAt, updated);
      expect(restored.serverUpdatedAt, updated);
      expect(restored.syncedAt, updated);

      expect(restored.metrics.rmssd, 42.5);
      expect(restored.metrics.sdnn, 55.0);
      expect(restored.metrics.pnn50, 12.0);
      expect(restored.metrics.meanHr, 64.0);
      expect(restored.metrics.lfPower, 1200.0);
      expect(restored.metrics.hfPower, 800.0);
      expect(restored.metrics.lfHfRatio, 1.5);
      expect(restored.metrics.totalPower, 2200.0);
      expect(restored.metrics.rrCount, 75);
      expect(restored.metrics.calculatedAt, calc);
    });

    test('every BiometricDataSourceType round-trips by name', () {
      for (final src in BiometricDataSourceType.values) {
        final model = HrvReadingModel.fromDomain(buildReading(source: src));
        expect(model.dataSource, src.name);
        expect(model.toDomain().dataSource, src);
      }
    });

    test('toDomain falls back to mock when deviceId is "mock_device"', () {
      final model = HrvReadingModel(
        id: 'r-mock',
        timestamp: timestamp,
        calculatedAt: calc,
        synced: false,
        createdAt: created,
        updatedAt: updated,
        dataSource: 'legacy_unrecognized',
        deviceId: 'mock_device',
      );

      expect(model.toDomain().dataSource, BiometricDataSourceType.mock);
    });

    test('toDomain falls back to health when deviceId is "health_platform"',
        () {
      final model = HrvReadingModel(
        id: 'r-health',
        timestamp: timestamp,
        calculatedAt: calc,
        synced: false,
        createdAt: created,
        updatedAt: updated,
        dataSource: 'legacy_unrecognized',
        deviceId: 'health_platform',
      );

      expect(model.toDomain().dataSource, BiometricDataSourceType.health);
    });

    test('toDomain returns unknown for unrecognized dataSource and deviceId',
        () {
      final model = HrvReadingModel(
        id: 'r-unknown',
        timestamp: timestamp,
        calculatedAt: calc,
        synced: false,
        createdAt: created,
        updatedAt: updated,
        dataSource: 'legacy_unrecognized',
        deviceId: 'some-other-device',
      );

      expect(model.toDomain().dataSource, BiometricDataSourceType.unknown);
    });

    test('toDomain returns unknown when dataSource and deviceId are null', () {
      final model = HrvReadingModel(
        id: 'r-bare',
        timestamp: timestamp,
        calculatedAt: calc,
        synced: false,
        createdAt: created,
        updatedAt: updated,
      );

      expect(model.dataSource, 'unknown');
      expect(model.toDomain().dataSource, BiometricDataSourceType.unknown);
    });

    test('toString includes id, timestamp, rmssd, and synced flag', () {
      final model = HrvReadingModel.fromDomain(buildReading(synced: true));

      final s = model.toString();
      expect(s, contains('reading-1'));
      expect(s, contains('42.5'));
      expect(s, contains('true'));
    });
  });
}
