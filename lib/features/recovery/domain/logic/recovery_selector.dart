import 'package:asyndence/core/domain/enums/breathing_pattern_type.dart';
import 'package:asyndence/features/recovery/domain/entities/biometric_snapshot.dart';
import 'package:asyndence/features/recovery/domain/entities/recovery_protocol.dart';
import 'package:asyndence/features/recovery/domain/enums/recovery_type.dart';

/// Pure function that selects the optimal recovery protocol based on context.
///
/// Decision matrix (without biometrics):
/// - First break (sessionCount == 0) → microReset
/// - Morning (5-11) + 1-2 sessions → resonance 3 min
/// - Afternoon (12-16) + 1-3 sessions → box breathing 5 min
/// - Evening (17-21) → 4-7-8 breathing 5 min
/// - 4+ sessions any time → resonance 2 min (short recovery)
/// - Late night (22-4) → 4-7-8 breathing 3 min
///
/// With biometrics (Bio tier, active via D7 RecoveryNotifier):
/// - Declining HRV → 4-7-8 calming
/// - Stable HRV → resonance
/// - Improving HRV → microReset
RecoveryProtocol selectRecovery({
  required int hour,
  required int sessionCount,
  BiometricSnapshot? snapshot,
}) {
  // --- Biometric override path (active via D7 RecoveryNotifier) ---
  if (snapshot != null) {
    return _selectWithBiometrics(snapshot, hour);
  }

  // --- Heuristic path ---

  // First break: gentle micro-reset.
  if (sessionCount == 0) {
    return const RecoveryProtocol(
      type: RecoveryType.microReset,
      title: 'Quick Reset',
      description: 'A brief pause to recenter before your next session.',
      durationSeconds: 45,
    );
  }

  // Heavy usage: keep it short regardless of time.
  if (sessionCount >= 4) {
    return const RecoveryProtocol(
      type: RecoveryType.shortBreathwork,
      title: 'Quick Resonance',
      description:
          'Brief resonance breathing to maintain balance after several sessions.',
      durationSeconds: 120,
      breathingPattern: BreathingPatternType.resonanceBreathing,
      breathingCycles: 12,
    );
  }

  // Late night (22-4): calming 4-7-8.
  if (hour >= 22 || hour < 5) {
    return const RecoveryProtocol(
      type: RecoveryType.shortBreathwork,
      title: 'Wind-Down Breathing',
      description:
          'Extended exhale breathing to activate your parasympathetic nervous system.',
      durationSeconds: 180,
      breathingPattern: BreathingPatternType.breathing478,
      breathingCycles: 3,
    );
  }

  // Morning (5-11): resonance breathing.
  if (hour >= 5 && hour < 12) {
    return const RecoveryProtocol(
      type: RecoveryType.shortBreathwork,
      title: 'Morning Resonance',
      description:
          'Balanced breathing at 6 breaths/min to optimize HRV and focus.',
      durationSeconds: 180,
      breathingPattern: BreathingPatternType.resonanceBreathing,
      breathingCycles: 18,
    );
  }

  // Afternoon (12-16): box breathing for sustained focus.
  if (hour >= 12 && hour < 17) {
    return RecoveryProtocol(
      type: sessionCount >= 3
          ? RecoveryType.fullBreathing
          : RecoveryType.shortBreathwork,
      title: 'Afternoon Reset',
      description:
          'Equal-phase box breathing to restore calm focus after the midday dip.',
      durationSeconds: sessionCount >= 3 ? 300 : 180,
      breathingPattern: BreathingPatternType.boxBreathing,
      breathingCycles: sessionCount >= 3 ? 19 : 11,
    );
  }

  // Evening (17-21): 4-7-8 for transition toward rest.
  return const RecoveryProtocol(
    type: RecoveryType.fullBreathing,
    title: 'Evening Calm',
    description:
        'Extended exhale breathing to help transition from work to rest.',
    durationSeconds: 300,
    breathingPattern: BreathingPatternType.breathing478,
    breathingCycles: 5,
  );
}

// ---------------------------------------------------------------------------
// Biometric-informed selection (D7 — active)
// ---------------------------------------------------------------------------

RecoveryProtocol _selectWithBiometrics(BiometricSnapshot snapshot, int hour) {
  // Declining HRV: calming 4-7-8.
  if (snapshot.hrvTrend < -0.1) {
    return const RecoveryProtocol(
      type: RecoveryType.fullBreathing,
      title: 'HRV Recovery',
      description:
          'Your HRV is declining. Extended exhale breathing will help your nervous system recover.',
      durationSeconds: 300,
      breathingPattern: BreathingPatternType.breathing478,
      breathingCycles: 5,
    );
  }

  // Improving HRV: light micro-reset is enough.
  if (snapshot.hrvTrend > 0.1) {
    return const RecoveryProtocol(
      type: RecoveryType.microReset,
      title: 'Quick Check-In',
      description: 'Your HRV is strong. A brief pause is all you need.',
      durationSeconds: 45,
    );
  }

  // Stable HRV: resonance breathing to maintain.
  return const RecoveryProtocol(
    type: RecoveryType.shortBreathwork,
    title: 'Maintain Balance',
    description:
        'Your HRV is stable. Resonance breathing will help maintain your current state.',
    durationSeconds: 180,
    breathingPattern: BreathingPatternType.resonanceBreathing,
    breathingCycles: 18,
  );
}
