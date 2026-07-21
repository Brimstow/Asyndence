import 'package:asyndence/features/biometric/domain/entities/hrv_reading.dart';
import 'package:asyndence/features/biometric/domain/enums/intensity_level.dart';

/// Pure function to classify intensity level from HRV trend.
///
/// Analyzes a sequence of HRV readings to determine recovery status.
/// Uses RMSSD trend analysis with baseline comparison.
///
/// Algorithm:
/// 1. Calculate baseline from first 3 readings (if available)
/// 2. Compare recent readings to baseline
/// 3. Classify based on percentage change and trend direction
///
/// Thresholds (based on HRV research):
/// - Crashed: < -20% from baseline
/// - Declining: -20% to -10% from baseline
/// - Stable: -10% to +10% from baseline
/// - Rising: > +10% from baseline
IntensityLevel classifyIntensity(List<HrvReading> readings) {
  // Need at least 3 readings for meaningful analysis
  if (readings.length < 3) {
    return IntensityLevel.stable; // Default to stable with insufficient data
  }

  // Filter to only valid readings with RMSSD
  final validReadings =
      readings.where((r) => r.isValid && r.metrics.hasRmssd).toList()
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

  if (validReadings.length < 3) {
    return IntensityLevel.stable;
  }

  // Calculate baseline from first 3 readings
  final baselineReadings = validReadings.take(3).toList();
  final baselineRmssd =
      baselineReadings.map((r) => r.metrics.rmssd!).reduce((a, b) => a + b) /
      baselineReadings.length;

  // Get recent readings (last 3 or all if less than 6 total)
  final recentCount = validReadings.length >= 6 ? 3 : validReadings.length - 3;
  final recentReadings = validReadings
      .skip(validReadings.length - recentCount)
      .toList();
  final recentRmssd =
      recentReadings.map((r) => r.metrics.rmssd!).reduce((a, b) => a + b) /
      recentReadings.length;

  // Calculate percentage change from baseline
  final changePercent = ((recentRmssd - baselineRmssd) / baselineRmssd) * 100;

  // Classify based on thresholds
  if (changePercent < -20) {
    return IntensityLevel.crashed;
  } else if (changePercent < -10) {
    return IntensityLevel.declining;
  } else if (changePercent > 10) {
    return IntensityLevel.rising;
  } else {
    return IntensityLevel.stable;
  }
}

/// Calculate average HRV metrics from a list of readings.
///
/// Returns null if no valid readings are provided.
/// Only includes readings with valid RMSSD data.
double? calculateAverageRmssd(List<HrvReading> readings) {
  final validReadings = readings
      .where((r) => r.isValid && r.metrics.hasRmssd)
      .toList();

  if (validReadings.isEmpty) return null;

  final sum = validReadings
      .map((r) => r.metrics.rmssd!)
      .reduce((a, b) => a + b);

  return sum / validReadings.length;
}

/// Calculate HRV trend slope (ms per reading).
///
/// Positive slope = improving HRV, negative = declining.
/// Returns null if insufficient data (< 2 readings).
double? calculateHrvTrendSlope(List<HrvReading> readings) {
  final validReadings =
      readings.where((r) => r.isValid && r.metrics.hasRmssd).toList()
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

  if (validReadings.length < 2) return null;

  // Simple linear regression: slope = (n*Σxy - Σx*Σy) / (n*Σx² - (Σx)²)
  final n = validReadings.length;
  var sumX = 0.0; // Index
  var sumY = 0.0; // RMSSD
  var sumXY = 0.0;
  var sumX2 = 0.0;

  for (var i = 0; i < n; i++) {
    final x = i.toDouble();
    final y = validReadings[i].metrics.rmssd!;
    sumX += x;
    sumY += y;
    sumXY += x * y;
    sumX2 += x * x;
  }

  final denominator = (n * sumX2) - (sumX * sumX);
  if (denominator == 0) return null;

  final slope = ((n * sumXY) - (sumX * sumY)) / denominator;
  return slope;
}

