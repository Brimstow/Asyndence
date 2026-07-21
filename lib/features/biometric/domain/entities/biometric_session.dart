import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:asyndence/features/biometric/domain/enums/intensity_level.dart';
import 'package:asyndence/features/biometric/domain/value_objects/hrv_metrics.dart';

part 'biometric_session.freezed.dart';
part 'biometric_session.g.dart';

/// A biometric tracking session tied to a timer session.
///
/// Aggregates HRV readings over the duration of a focus or break session.
/// Provides summary metrics and intensity classification.
@freezed
class BiometricSession with _$BiometricSession {
  const factory BiometricSession({
    required String id,
    required String timerSessionId,
    required DateTime startTime,
    DateTime? endTime,
    @Default(0) int readingCount,
    HrvMetrics? averageMetrics,
    HrvMetrics? baselineMetrics,
    HrvMetrics? finalMetrics,
    IntensityLevel? intensityLevel,
    String? deviceId,
    @Default(false) bool synced,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? serverUpdatedAt,
    DateTime? syncedAt,
  }) = _BiometricSession;

  const BiometricSession._();

  factory BiometricSession.fromJson(Map<String, dynamic> json) =>
      _$BiometricSessionFromJson(json);

  /// Whether this session is currently active.
  bool get isActive => endTime == null;

  /// Duration of the session.
  Duration get duration {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }

  /// Whether this session has sufficient data for analysis.
  bool get hasValidData =>
      readingCount >= 3 && averageMetrics != null && averageMetrics!.isValid;

  /// Whether this session needs to be synced to the server.
  bool get needsSync => !synced;

  /// HRV change from baseline to final (percentage).
  /// Positive = improvement, negative = decline.
  double? get hrvChangePercent {
    if (baselineMetrics?.rmssd == null || finalMetrics?.rmssd == null) {
      return null;
    }
    final baseline = baselineMetrics!.rmssd!;
    final final_ = finalMetrics!.rmssd!;
    return ((final_ - baseline) / baseline) * 100;
  }
}
