import 'package:hive_ce/hive.dart';
import 'package:asyndence/features/biometric/domain/entities/biometric_session.dart';
import 'package:asyndence/features/biometric/domain/enums/intensity_level.dart';
import 'package:asyndence/features/biometric/domain/value_objects/hrv_metrics.dart';

part 'biometric_session_model.g.dart';

/// Hive model for persisting biometric sessions with encryption support.
@HiveType(typeId: 1)
class BiometricSessionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String timerSessionId;

  @HiveField(2)
  final DateTime startTime;

  @HiveField(3)
  final DateTime? endTime;

  @HiveField(4)
  final int readingCount;

  @HiveField(5)
  final String? deviceId;

  @HiveField(6)
  final bool synced;

  @HiveField(7)
  final DateTime createdAt;

  @HiveField(8)
  final DateTime updatedAt;

  // Average metrics fields
  @HiveField(9)
  final double? avgRmssd;

  @HiveField(10)
  final double? avgSdnn;

  @HiveField(11)
  final double? avgPnn50;

  @HiveField(12)
  final double? avgMeanHr;

  @HiveField(13)
  final DateTime? avgCalculatedAt;

  // Baseline metrics fields
  @HiveField(14)
  final double? baselineRmssd;

  @HiveField(15)
  final double? baselineSdnn;

  @HiveField(16)
  final DateTime? baselineCalculatedAt;

  // Final metrics fields
  @HiveField(17)
  final double? finalRmssd;

  @HiveField(18)
  final double? finalSdnn;

  @HiveField(19)
  final DateTime? finalCalculatedAt;

  // Intensity level
  @HiveField(20)
  final String? intensityLevel;

  // Sync fields
  @HiveField(21)
  final DateTime? serverUpdatedAt;

  @HiveField(22)
  final DateTime? syncedAt;

  BiometricSessionModel({
    required this.id,
    required this.timerSessionId,
    required this.startTime,
    this.endTime,
    required this.readingCount,
    this.deviceId,
    required this.synced,
    required this.createdAt,
    required this.updatedAt,
    this.avgRmssd,
    this.avgSdnn,
    this.avgPnn50,
    this.avgMeanHr,
    this.avgCalculatedAt,
    this.baselineRmssd,
    this.baselineSdnn,
    this.baselineCalculatedAt,
    this.finalRmssd,
    this.finalSdnn,
    this.finalCalculatedAt,
    this.intensityLevel,
    this.serverUpdatedAt,
    this.syncedAt,
  });

  /// Convert domain entity to Hive model
  factory BiometricSessionModel.fromDomain(BiometricSession session) =>
      BiometricSessionModel(
        id: session.id,
        timerSessionId: session.timerSessionId,
        startTime: session.startTime,
        endTime: session.endTime,
        readingCount: session.readingCount,
        deviceId: session.deviceId,
        synced: session.synced,
        createdAt: session.createdAt,
        updatedAt: session.updatedAt,
        avgRmssd: session.averageMetrics?.rmssd,
        avgSdnn: session.averageMetrics?.sdnn,
        avgPnn50: session.averageMetrics?.pnn50,
        avgMeanHr: session.averageMetrics?.meanHr,
        avgCalculatedAt: session.averageMetrics?.calculatedAt,
        baselineRmssd: session.baselineMetrics?.rmssd,
        baselineSdnn: session.baselineMetrics?.sdnn,
        baselineCalculatedAt: session.baselineMetrics?.calculatedAt,
        finalRmssd: session.finalMetrics?.rmssd,
        finalSdnn: session.finalMetrics?.sdnn,
        finalCalculatedAt: session.finalMetrics?.calculatedAt,
        intensityLevel: session.intensityLevel?.name,
        serverUpdatedAt: session.serverUpdatedAt,
        syncedAt: session.syncedAt,
      );

  /// Convert Hive model to domain entity
  BiometricSession toDomain() => BiometricSession(
        id: id,
        timerSessionId: timerSessionId,
        startTime: startTime,
        endTime: endTime,
        readingCount: readingCount,
        deviceId: deviceId,
        synced: synced,
        createdAt: createdAt,
        updatedAt: updatedAt,
        serverUpdatedAt: serverUpdatedAt,
        syncedAt: syncedAt,
        averageMetrics: avgCalculatedAt != null
            ? HrvMetrics(
                rmssd: avgRmssd,
                sdnn: avgSdnn,
                pnn50: avgPnn50,
                meanHr: avgMeanHr,
                calculatedAt: avgCalculatedAt!,
              )
            : null,
        baselineMetrics: baselineCalculatedAt != null
            ? HrvMetrics(
                rmssd: baselineRmssd,
                sdnn: baselineSdnn,
                calculatedAt: baselineCalculatedAt!,
              )
            : null,
        finalMetrics: finalCalculatedAt != null
            ? HrvMetrics(
                rmssd: finalRmssd,
                sdnn: finalSdnn,
                calculatedAt: finalCalculatedAt!,
              )
            : null,
        intensityLevel: intensityLevel != null
            ? IntensityLevel.values.firstWhere(
                (e) => e.name == intensityLevel,
                orElse: () => IntensityLevel.stable,
              )
            : null,
      );

  @override
  String toString() =>
      'BiometricSessionModel(id: $id, timer: $timerSessionId, readings: $readingCount)';
}
