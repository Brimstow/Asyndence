import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:asyndence/features/breathing/domain/enums/breathing_phase_type.dart';

part 'breathing_phase.freezed.dart';

/// One phase in a breathing pattern (e.g. "inhale for 4 seconds").
@freezed
abstract class BreathingPhase with _$BreathingPhase {
  const factory BreathingPhase({
    required BreathingPhaseType type,
    required int durationSeconds,

    /// When true the phase has no fixed duration — the reducer counts UP and
    /// only [BreathingEvent.skipPhase] advances past it.  Used for the WHM
    /// retention hold where the user decides when to end.
    @Default(false) bool isOpenEnded,
  }) = _BreathingPhase;

  const BreathingPhase._();

  /// Phases with zero duration are skipped by the reducer unless open-ended.
  bool get isSkippable => durationSeconds == 0 && !isOpenEnded;
}
