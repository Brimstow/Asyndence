import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/breathing/domain/entities/breathing_state.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_phase_type.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';
import 'package:asyndence/features/breathing/domain/logic/breathing_patterns.dart';

void main() {
  group('BreathingState.initial', () {
    test('creates idle state with given pattern', () {
      final state = BreathingState.initial(boxBreathing());
      expect(state.status, BreathingStatus.idle);
      expect(state.currentCycle, 1);
      expect(state.currentPhaseIndex, 0);
      expect(state.phaseRemainingSeconds, 0);
      expect(state.totalElapsedSeconds, 0);
      expect(state.statusBeforePause, isNull);
    });

    test('uses pattern defaultCycles when cycles not specified', () {
      final state = BreathingState.initial(boxBreathing(cycles: 8));
      expect(state.totalCycles, 8);
    });

    test('overrides cycles when specified', () {
      final state = BreathingState.initial(boxBreathing(cycles: 4), cycles: 10);
      expect(state.totalCycles, 10);
    });
  });

  group('computed getters', () {
    test('currentPhase returns phase at currentPhaseIndex', () {
      final state = BreathingState.initial(boxBreathing()).copyWith(
        currentPhaseIndex: 2,
      );
      expect(state.currentPhase.type, BreathingPhaseType.exhale);
    });

    test('phaseProgress returns 0.0 at start of phase', () {
      final state = BreathingState.initial(boxBreathing()).copyWith(
        currentPhaseIndex: 0,
        phaseRemainingSeconds: 4, // full duration
      );
      expect(state.phaseProgress, closeTo(0.0, 0.01));
    });

    test('phaseProgress returns ~1.0 at end of phase', () {
      final state = BreathingState.initial(boxBreathing()).copyWith(
        currentPhaseIndex: 0,
        phaseRemainingSeconds: 0,
      );
      expect(state.phaseProgress, closeTo(1.0, 0.01));
    });

    test('phaseProgress returns 0.5 at midpoint', () {
      final state = BreathingState.initial(boxBreathing()).copyWith(
        currentPhaseIndex: 0,
        phaseRemainingSeconds: 2, // 2 of 4 seconds
      );
      expect(state.phaseProgress, closeTo(0.5, 0.01));
    });

    test('phaseProgress returns 1.0 for zero-duration phase', () {
      // resonance has holdFull with 0 duration at index 1
      final state = BreathingState.initial(resonanceBreathing()).copyWith(
        currentPhaseIndex: 1,
        phaseRemainingSeconds: 0,
      );
      expect(state.phaseProgress, 1.0);
    });

    test('isActive is true for inhaling', () {
      final state = BreathingState.initial(boxBreathing()).copyWith(
        status: BreathingStatus.inhaling,
      );
      expect(state.isActive, isTrue);
    });

    test('isActive is true for all active statuses', () {
      for (final status in [
        BreathingStatus.inhaling,
        BreathingStatus.holdingFull,
        BreathingStatus.exhaling,
        BreathingStatus.holdingEmpty,
      ]) {
        final state = BreathingState.initial(boxBreathing()).copyWith(
          status: status,
        );
        expect(state.isActive, isTrue, reason: '$status should be active');
      }
    });

    test('isActive is false for idle, paused, completed', () {
      for (final status in [
        BreathingStatus.idle,
        BreathingStatus.paused,
        BreathingStatus.completed,
      ]) {
        final state = BreathingState.initial(boxBreathing()).copyWith(
          status: status,
        );
        expect(state.isActive, isFalse, reason: '$status should not be active');
      }
    });
  });

  group('equality', () {
    test('two initial states with same pattern are equal', () {
      final a = BreathingState.initial(boxBreathing(cycles: 4));
      final b = BreathingState.initial(boxBreathing(cycles: 4));
      expect(a, equals(b));
    });

    test('different cycle counts are not equal', () {
      final a = BreathingState.initial(boxBreathing(cycles: 4));
      final b = BreathingState.initial(boxBreathing(cycles: 2));
      expect(a, isNot(equals(b)));
    });
  });
}
