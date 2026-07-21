import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/features/biometric/application/biometric_providers.dart';
import 'package:asyndence/features/biometric/domain/entities/hrv_reading.dart';
import 'package:asyndence/features/recovery/domain/entities/biometric_snapshot.dart';

part 'biometric_bridge_providers.g.dart';

/// Builds a [BiometricSnapshot] from the current HRV reading buffer.
///
/// Lives in core/providers/ to bridge biometric data into the recovery
/// domain without cross-feature imports (Gate 4 compliant).
///
/// Returns null if fewer than 5 readings are available or if
/// no valid RMSSD data exists.
@riverpod
BiometricSnapshot? currentBiometricSnapshot(
  CurrentBiometricSnapshotRef ref,
) {
  final readings = ref.watch(hrvReadingBufferProvider);
  if (readings.length < 5) return null;

  // Collect valid RMSSD values.
  final validRmssd = readings
      .where((r) => r.metrics.rmssd != null)
      .map((r) => r.metrics.rmssd!)
      .toList();
  if (validRmssd.isEmpty) return null;

  final avgRmssd = validRmssd.reduce((a, b) => a + b) / validRmssd.length;

  // Compute trend: compare first third vs last third of readings.
  final thirdLen = (validRmssd.length / 3).floor();
  if (thirdLen < 1) {
    return BiometricSnapshot(
      avgRmssd: avgRmssd,
      hrvTrend: 0,
      sessionDurationMinutes: _estimateDuration(readings),
    );
  }

  final firstThird = validRmssd.sublist(0, thirdLen);
  final lastThird = validRmssd.sublist(validRmssd.length - thirdLen);
  final firstAvg = firstThird.reduce((a, b) => a + b) / firstThird.length;
  final lastAvg = lastThird.reduce((a, b) => a + b) / lastThird.length;

  // Normalize trend to roughly -1..+1 range.
  final trend = firstAvg > 0 ? (lastAvg - firstAvg) / firstAvg : 0.0;

  return BiometricSnapshot(
    avgRmssd: avgRmssd,
    hrvTrend: trend.clamp(-1.0, 1.0),
    sessionDurationMinutes: _estimateDuration(readings),
  );
}

int _estimateDuration(List<HrvReading> readings) {
  if (readings.length < 2) return 0;
  final span = readings.last.timestamp.difference(readings.first.timestamp);
  return span.inMinutes;
}
