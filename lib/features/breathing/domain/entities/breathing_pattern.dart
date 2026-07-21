import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:asyndence/features/breathing/domain/entities/breathing_phase.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_pattern_type.dart';

part 'breathing_pattern.freezed.dart';

/// A complete breathing pattern: a named sequence of phases repeated for
/// a number of cycles.
@freezed
abstract class BreathingPattern with _$BreathingPattern {
  const factory BreathingPattern({
    required BreathingPatternType type,
    required String name,
    required List<BreathingPhase> phases,
    required int defaultCycles,
    String? description,
    String? attribution,
  }) = _BreathingPattern;

  const BreathingPattern._();

  /// Total seconds for one cycle (sum of all phase durations).
  int get cycleDurationSeconds =>
      phases.fold(0, (sum, phase) => sum + phase.durationSeconds);

  /// Total seconds for the full exercise (all cycles).
  int get totalDurationSeconds => cycleDurationSeconds * defaultCycles;
}
