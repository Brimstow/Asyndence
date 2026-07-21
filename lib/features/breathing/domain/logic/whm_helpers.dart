import 'package:asyndence/features/breathing/domain/entities/breathing_pattern.dart';
import 'package:asyndence/features/breathing/domain/entities/breathing_state.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_pattern_type.dart';

/// Macro-phases within a single WHM round.
enum WhmRoundPhase { powerBreathing, retention, recoveryInhale, recoveryHold }

/// Whether [state] is running a Wim Hof Method pattern.
bool isWhmPattern(BreathingState state) =>
    state.pattern.type == BreathingPatternType.wimHofMethod;

/// The current breath number (1-based) during power breaths, or null if
/// the round has moved past the power-breathing phase.
int? whmBreathNumber(BreathingState state) {
  if (!isWhmPattern(state)) return null;
  final ri = _retentionPhaseIndex(state.pattern);
  if (ri < 0 || state.currentPhaseIndex >= ri) return null;
  return (state.currentPhaseIndex ~/ 2) + 1;
}

/// Total power breaths per round (derived from pattern structure).
int whmTotalBreaths(BreathingPattern pattern) {
  final ri = _retentionPhaseIndex(pattern);
  return ri < 0 ? 0 : ri ~/ 2;
}

/// Which macro-phase of the WHM round the user is currently in.
WhmRoundPhase whmCurrentRoundPhase(BreathingState state) {
  final ri = _retentionPhaseIndex(state.pattern);
  final idx = state.currentPhaseIndex;
  if (idx < ri) return WhmRoundPhase.powerBreathing;
  if (idx == ri) return WhmRoundPhase.retention;
  if (idx == ri + 1) return WhmRoundPhase.recoveryInhale;
  return WhmRoundPhase.recoveryHold;
}

/// Human-readable label for the current WHM phase.
String whmPhaseLabel(BreathingState state) {
  final phase = whmCurrentRoundPhase(state);
  return switch (phase) {
    WhmRoundPhase.powerBreathing => state.currentPhase.type.label,
    WhmRoundPhase.retention => 'Retention',
    WhmRoundPhase.recoveryInhale => 'Recovery',
    WhmRoundPhase.recoveryHold => 'Hold',
  };
}

/// Index of the open-ended retention phase in the pattern's phase list.
int _retentionPhaseIndex(BreathingPattern pattern) =>
    pattern.phases.indexWhere((p) => p.isOpenEnded);
