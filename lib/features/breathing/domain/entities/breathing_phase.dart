import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:pulse/features/breathing/domain/enums/breathing_phase_type.dart';

part 'breathing_phase.freezed.dart';

/// One phase in a breathing pattern (e.g. "inhale for 4 seconds").
@freezed
abstract class BreathingPhase with _$BreathingPhase {
  const factory BreathingPhase({
    required BreathingPhaseType type,
    required int durationSeconds,
  }) = _BreathingPhase;

  const BreathingPhase._();

  /// Phases with zero duration are skipped by the reducer.
  bool get isSkippable => durationSeconds == 0;
}
