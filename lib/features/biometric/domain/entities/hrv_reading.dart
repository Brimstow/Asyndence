import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:asyndence/features/biometric/domain/enums/biometric_data_source_type.dart';
import 'package:asyndence/features/biometric/domain/value_objects/hrv_metrics.dart';

part 'hrv_reading.freezed.dart';
part 'hrv_reading.g.dart';

/// A single HRV reading captured at a point in time.
///
/// Immutable entity representing biometric data from a wearable device.
/// Contains HRV metrics and metadata about the reading.
@freezed
class HrvReading with _$HrvReading {
  const factory HrvReading({
    required String id,
    required HrvMetrics metrics,
    required DateTime timestamp,
    String? sessionId,
    String? deviceId,
    @Default(BiometricDataSourceType.unknown)
    BiometricDataSourceType dataSource,
    @Default(false) bool synced,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? serverUpdatedAt,
    DateTime? syncedAt,
  }) = _HrvReading;

  const HrvReading._();

  factory HrvReading.fromJson(Map<String, dynamic> json) =>
      _$HrvReadingFromJson(json);

  /// Whether this reading contains valid data for analysis.
  bool get isValid => metrics.isValid;

  /// Quality score (0.0-1.0) based on metrics quality.
  double get qualityScore => metrics.qualityScore;

  /// Whether this reading needs to be synced to the server.
  bool get needsSync => !synced;

  /// Whether this reading is generated mock data.
  bool get isMockData => dataSource.isMock;

  /// Whether this reading came from a real device or health platform.
  bool get isRealData => dataSource.isReal;
}
