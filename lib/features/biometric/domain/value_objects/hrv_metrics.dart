import 'package:freezed_annotation/freezed_annotation.dart';

part 'hrv_metrics.freezed.dart';
part 'hrv_metrics.g.dart';

/// Heart Rate Variability metrics calculated from RR intervals.
///
/// Immutable value object containing time-domain and frequency-domain HRV metrics.
/// All metrics are optional as they may not be available depending on data quality.
@freezed
class HrvMetrics with _$HrvMetrics {
  const factory HrvMetrics({
    double? rmssd,
    double? sdnn,
    double? pnn50,
    double? meanHr,
    double? lfPower,
    double? hfPower,
    double? lfHfRatio,
    double? totalPower,
    int? rrCount,
    required DateTime calculatedAt,
  }) = _HrvMetrics;

  const HrvMetrics._();

  factory HrvMetrics.fromJson(Map<String, dynamic> json) =>
      _$HrvMetricsFromJson(json);

  /// Whether this contains valid RMSSD data.
  bool get hasRmssd => rmssd != null && rmssd! > 0;

  /// Whether this contains valid SDNN data.
  bool get hasSdnn => sdnn != null && sdnn! > 0;

  /// Whether this contains sufficient data for analysis.
  /// Requires at least RMSSD or SDNN, and minimum RR count.
  bool get isValid =>
      (hasRmssd || hasSdnn) && (rrCount ?? 0) >= 30; // Min 30 RR intervals

  /// Quality score (0.0-1.0) based on available metrics and RR count.
  double get qualityScore {
    if (!isValid) return 0.0;

    var score = 0.0;
    var maxScore = 0.0;

    // RMSSD presence and quality
    if (hasRmssd) {
      score += 0.4;
      maxScore += 0.4;
    }

    // SDNN presence
    if (hasSdnn) {
      score += 0.2;
      maxScore += 0.2;
    }

    // Frequency domain metrics
    if (lfPower != null && hfPower != null) {
      score += 0.2;
      maxScore += 0.2;
    }

    // RR count quality (30-120 intervals is good)
    final count = rrCount ?? 0;
    if (count >= 30) {
      final rrQuality = (count.clamp(30, 120) - 30) / 90.0;
      score += rrQuality * 0.2;
      maxScore += 0.2;
    }

    return maxScore > 0 ? score / maxScore : 0.0;
  }
}

