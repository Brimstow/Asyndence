import 'package:freezed_annotation/freezed_annotation.dart';

part 'biometric_snapshot.freezed.dart';

/// Placeholder for Bio tier (D7) biometric data used by the recovery selector.
///
/// Contains HRV-derived metrics that inform recovery recommendations.
/// Until D7 implements the biometric pipeline, this is only used as an
/// optional parameter in [selectRecovery].
@freezed
abstract class BiometricSnapshot with _$BiometricSnapshot {
  const factory BiometricSnapshot({
    /// Average RMSSD (root mean square of successive differences) in ms.
    required double avgRmssd,

    /// HRV trend: positive = improving, negative = declining, ~0 = stable.
    required double hrvTrend,

    /// How long the session lasted, in minutes.
    required int sessionDurationMinutes,
  }) = _BiometricSnapshot;
}
