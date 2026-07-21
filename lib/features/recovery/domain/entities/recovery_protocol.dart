import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:asyndence/core/domain/enums/breathing_pattern_type.dart';
import 'package:asyndence/features/recovery/domain/enums/recovery_type.dart';

part 'recovery_protocol.freezed.dart';

/// A recommended recovery protocol for a break period.
///
/// Combines a [RecoveryType] (intensity tier) with an optional breathing
/// pattern and cycle count. The recovery selector produces these based on
/// time of day, session count, and optional biometrics.
@freezed
abstract class RecoveryProtocol with _$RecoveryProtocol {
  const factory RecoveryProtocol({
    required RecoveryType type,
    required String title,
    required String description,
    required int durationSeconds,

    /// The breathing pattern to use, or null for non-breathing recovery.
    BreathingPatternType? breathingPattern,

    /// How many cycles to run, or null to use the pattern's default.
    int? breathingCycles,
  }) = _RecoveryProtocol;
}
