import 'package:hive_ce/hive.dart';
import 'package:asyndence/features/biometric/domain/entities/hrv_reading.dart';
import 'package:asyndence/features/biometric/domain/enums/biometric_data_source_type.dart';
import 'package:asyndence/features/biometric/domain/value_objects/hrv_metrics.dart';

part 'hrv_reading_model.g.dart';

/// Hive model for persisting HRV readings with encryption support.
///
/// This model uses Hive's type adapter system for efficient serialization
/// and supports AES-256 encryption when the box is opened with an encryption key.
@HiveType(typeId: 0)
class HrvReadingModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime timestamp;

  @HiveField(2)
  final double? rmssd;

  @HiveField(3)
  final double? sdnn;

  @HiveField(4)
  final double? pnn50;

  @HiveField(5)
  final double? meanHr;

  @HiveField(6)
  final double? lfPower;

  @HiveField(7)
  final double? hfPower;

  @HiveField(8)
  final double? lfHfRatio;

  @HiveField(9)
  final double? totalPower;

  @HiveField(10)
  final int? rrCount;

  @HiveField(11)
  final DateTime calculatedAt;

  @HiveField(12)
  final String? sessionId;

  @HiveField(13)
  final String? deviceId;

  @HiveField(14)
  final bool synced;

  @HiveField(15)
  final DateTime createdAt;

  @HiveField(16)
  final DateTime updatedAt;

  @HiveField(17)
  final String dataSource;

  @HiveField(18)
  final DateTime? serverUpdatedAt;

  @HiveField(19)
  final DateTime? syncedAt;

  HrvReadingModel({
    required this.id,
    required this.timestamp,
    this.rmssd,
    this.sdnn,
    this.pnn50,
    this.meanHr,
    this.lfPower,
    this.hfPower,
    this.lfHfRatio,
    this.totalPower,
    this.rrCount,
    required this.calculatedAt,
    this.sessionId,
    this.deviceId,
    required this.synced,
    required this.createdAt,
    required this.updatedAt,
    this.dataSource = 'unknown',
    this.serverUpdatedAt,
    this.syncedAt,
  });

  /// Convert domain entity to Hive model
  factory HrvReadingModel.fromDomain(HrvReading reading) => HrvReadingModel(
        id: reading.id,
        timestamp: reading.timestamp,
        rmssd: reading.metrics.rmssd,
        sdnn: reading.metrics.sdnn,
        pnn50: reading.metrics.pnn50,
        meanHr: reading.metrics.meanHr,
        lfPower: reading.metrics.lfPower,
        hfPower: reading.metrics.hfPower,
        lfHfRatio: reading.metrics.lfHfRatio,
        totalPower: reading.metrics.totalPower,
        rrCount: reading.metrics.rrCount,
        calculatedAt: reading.metrics.calculatedAt,
        sessionId: reading.sessionId,
        deviceId: reading.deviceId,
        synced: reading.synced,
        createdAt: reading.createdAt,
        updatedAt: reading.updatedAt,
        dataSource: reading.dataSource.name,
        serverUpdatedAt: reading.serverUpdatedAt,
        syncedAt: reading.syncedAt,
      );

  /// Convert Hive model to domain entity
  HrvReading toDomain() => HrvReading(
        id: id,
        timestamp: timestamp,
        metrics: HrvMetrics(
          rmssd: rmssd,
          sdnn: sdnn,
          pnn50: pnn50,
          meanHr: meanHr,
          lfPower: lfPower,
          hfPower: hfPower,
          lfHfRatio: lfHfRatio,
          totalPower: totalPower,
          rrCount: rrCount,
          calculatedAt: calculatedAt,
        ),
        sessionId: sessionId,
        deviceId: deviceId,
        dataSource: _parseDataSource(dataSource, deviceId),
        synced: synced,
        createdAt: createdAt,
        updatedAt: updatedAt,
        serverUpdatedAt: serverUpdatedAt,
        syncedAt: syncedAt,
      );

  BiometricDataSourceType _parseDataSource(String source, String? deviceId) {
    for (final value in BiometricDataSourceType.values) {
      if (value.name == source) return value;
    }

    return switch (deviceId) {
      'mock_device' => BiometricDataSourceType.mock,
      'health_platform' => BiometricDataSourceType.health,
      _ => BiometricDataSourceType.unknown,
    };
  }

  @override
  String toString() =>
      'HrvReadingModel(id: $id, timestamp: $timestamp, rmssd: $rmssd, synced: $synced)';
}
