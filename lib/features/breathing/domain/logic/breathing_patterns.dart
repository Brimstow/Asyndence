import 'package:asyndence/features/breathing/domain/entities/breathing_pattern.dart';
import 'package:asyndence/features/breathing/domain/entities/breathing_phase.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_pattern_type.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_phase_type.dart';

/// Box Breathing: 4s inhale, 4s hold, 4s exhale, 4s hold.
///
/// Equal-phase breathing used by Navy SEALs and first responders.
/// Based on Sama Vritti pranayama (equal fluctuation breathing).
/// Total cycle: 16s at 3.75 breaths/min.
BreathingPattern boxBreathing({int cycles = 4}) => BreathingPattern(
      type: BreathingPatternType.boxBreathing,
      name: BreathingPatternType.boxBreathing.displayName,
      phases: const [
        BreathingPhase(type: BreathingPhaseType.inhale, durationSeconds: 4),
        BreathingPhase(type: BreathingPhaseType.holdFull, durationSeconds: 4),
        BreathingPhase(type: BreathingPhaseType.exhale, durationSeconds: 4),
        BreathingPhase(type: BreathingPhaseType.holdEmpty, durationSeconds: 4),
      ],
      defaultCycles: cycles,
      description: BreathingPatternType.boxBreathing.shortDescription,
      attribution: BreathingPatternType.boxBreathing.attribution,
    );

/// 4-7-8 Breathing: 4s inhale, 7s hold, 8s exhale.
///
/// Popularized by Dr. Andrew Weil, derived from pranayama tradition.
/// The extended exhale strongly activates the parasympathetic nervous system.
/// Total cycle: 19s at ~3.16 breaths/min.
BreathingPattern breathing478({int cycles = 4}) => BreathingPattern(
      type: BreathingPatternType.breathing478,
      name: BreathingPatternType.breathing478.displayName,
      phases: const [
        BreathingPhase(type: BreathingPhaseType.inhale, durationSeconds: 4),
        BreathingPhase(type: BreathingPhaseType.holdFull, durationSeconds: 7),
        BreathingPhase(type: BreathingPhaseType.exhale, durationSeconds: 8),
        BreathingPhase(type: BreathingPhaseType.holdEmpty, durationSeconds: 0),
      ],
      defaultCycles: cycles,
      description: BreathingPatternType.breathing478.shortDescription,
      attribution: BreathingPatternType.breathing478.attribution,
    );

/// Resonance Breathing: 5s inhale, 5s exhale.
///
/// Based on resonance frequency breathing research. Breathing at ~6 breaths/min
/// maximizes heart rate variability through the baroreflex mechanism.
/// Total cycle: 10s at 6 breaths/min.
BreathingPattern resonanceBreathing({int cycles = 6}) => BreathingPattern(
      type: BreathingPatternType.resonanceBreathing,
      name: BreathingPatternType.resonanceBreathing.displayName,
      phases: const [
        BreathingPhase(type: BreathingPhaseType.inhale, durationSeconds: 5),
        BreathingPhase(type: BreathingPhaseType.holdFull, durationSeconds: 0),
        BreathingPhase(type: BreathingPhaseType.exhale, durationSeconds: 5),
        BreathingPhase(type: BreathingPhaseType.holdEmpty, durationSeconds: 0),
      ],
      defaultCycles: cycles,
      description: BreathingPatternType.resonanceBreathing.shortDescription,
      attribution: BreathingPatternType.resonanceBreathing.attribution,
    );

/// Nasal Reduced Breathing: light nasal breathing with extended exhale.
///
/// Based on Buteyko breathing principles. Gentle reduced-volume breathing
/// through the nose builds CO2 tolerance.
/// Default: 3s inhale, 6s exhale (no holds). Total cycle: 9s.
BreathingPattern nasalReduced({
  int inhaleSec = 3,
  int exhaleSec = 6,
  int cycles = 5,
}) =>
    BreathingPattern(
      type: BreathingPatternType.nasalReduced,
      name: BreathingPatternType.nasalReduced.displayName,
      phases: [
        BreathingPhase(
            type: BreathingPhaseType.inhale, durationSeconds: inhaleSec),
        const BreathingPhase(
            type: BreathingPhaseType.holdFull, durationSeconds: 0),
        BreathingPhase(
            type: BreathingPhaseType.exhale, durationSeconds: exhaleSec),
        const BreathingPhase(
          type: BreathingPhaseType.holdEmpty,
          durationSeconds: 0,
        ),
      ],
      defaultCycles: cycles,
      description: BreathingPatternType.nasalReduced.shortDescription,
      attribution: BreathingPatternType.nasalReduced.attribution,
    );

/// Wim Hof Method: power breaths → open-ended retention → recovery breath.
///
/// Each "cycle" is one complete WHM round.  The phases list contains:
///   • [breathsPerRound] × 2 phases  (inhale/exhale pairs for power breaths)
///   • 1 open-ended holdEmpty          (retention — user ends via skipPhase)
///   • 1 inhale                        (recovery breath in)
///   • 1 holdFull                      (recovery hold at the top)
///
/// Total phases per cycle = breathsPerRound * 2 + 3.
/// Default: 30 breaths × 3 rounds.
BreathingPattern wimHofMethod({
  int breathsPerRound = 30,
  int inhaleSec = 2,
  int exhaleSec = 2,
  int recoveryHoldSec = 15,
  int rounds = 3,
}) {
  final phases = <BreathingPhase>[
    // Power breaths: inhale/exhale pairs.
    for (var i = 0; i < breathsPerRound; i++) ...[
      BreathingPhase(
          type: BreathingPhaseType.inhale, durationSeconds: inhaleSec),
      BreathingPhase(
          type: BreathingPhaseType.exhale, durationSeconds: exhaleSec),
    ],
    // Open-ended retention on empty lungs.
    const BreathingPhase(
      type: BreathingPhaseType.holdEmpty,
      durationSeconds: 0,
      isOpenEnded: true,
    ),
    // Recovery breath: deep inhale.
    const BreathingPhase(type: BreathingPhaseType.inhale, durationSeconds: 3),
    // Recovery hold at the top.
    BreathingPhase(
        type: BreathingPhaseType.holdFull, durationSeconds: recoveryHoldSec),
  ];

  return BreathingPattern(
    type: BreathingPatternType.wimHofMethod,
    name: BreathingPatternType.wimHofMethod.displayName,
    phases: phases,
    defaultCycles: rounds,
    description: BreathingPatternType.wimHofMethod.shortDescription,
    attribution: BreathingPatternType.wimHofMethod.attribution,
  );
}

/// Maps a [BreathingPatternType] to its concrete [BreathingPattern].
///
/// Single source of truth — use this instead of duplicating switch expressions.
BreathingPattern patternForType(BreathingPatternType type) => switch (type) {
      BreathingPatternType.boxBreathing => boxBreathing(),
      BreathingPatternType.breathing478 => breathing478(),
      BreathingPatternType.resonanceBreathing => resonanceBreathing(),
      BreathingPatternType.nasalReduced => nasalReduced(),
      BreathingPatternType.wimHofMethod => wimHofMethod(),
      BreathingPatternType.custom => boxBreathing(), // fallback for custom
    };
