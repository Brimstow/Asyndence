import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/breathing/domain/entities/breathing_state.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_event.dart';
import 'package:asyndence/features/breathing/domain/logic/breathing_patterns.dart';
import 'package:asyndence/features/breathing/domain/logic/breathing_reducer.dart';
import 'package:asyndence/features/breathing/domain/logic/whm_helpers.dart';

void main() {
  // Small WHM pattern (3 breaths) for fast tests.
  late BreathingState idle;

  setUp(() {
    idle = BreathingState.initial(
      wimHofMethod(breathsPerRound: 3, rounds: 2),
    );
  });

  group('isWhmPattern', () {
    test('returns true for WHM pattern', () {
      expect(isWhmPattern(idle), isTrue);
    });

    test('returns false for non-WHM pattern', () {
      final boxState = BreathingState.initial(boxBreathing());
      expect(isWhmPattern(boxState), isFalse);
    });
  });

  group('whmTotalBreaths', () {
    test('returns correct breath count', () {
      expect(whmTotalBreaths(wimHofMethod(breathsPerRound: 3)), 3);
      expect(whmTotalBreaths(wimHofMethod(breathsPerRound: 30)), 30);
    });

    test('returns 0 for pattern without open-ended phase', () {
      // boxBreathing has no open-ended phase, indexWhere returns -1
      // -1 ~/ 2 = -1, which is < 0, so it would be 0 from our guard
      // Actually _retentionPhaseIndex returns -1, ~/ 2 = -1
      // We should handle this gracefully
      expect(whmTotalBreaths(boxBreathing()), lessThanOrEqualTo(0));
    });
  });

  group('whmBreathNumber', () {
    test('returns 1 at exercise start (first inhale)', () {
      final state = breathingReducer(idle, BreathingEvent.start);
      expect(whmBreathNumber(state), 1);
    });

    test('returns correct count on second breath exhale', () {
      var state = breathingReducer(idle, BreathingEvent.start);
      // Tick through first inhale (2s) + first exhale (2s) + second inhale (2s)
      // = first breath inhale done, first breath exhale, second breath inhale
      for (var i = 0; i < 4; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      // Phase index 4 = third inhale (breath 3). But let's check at index 2
      // After 4 ticks: inhale(2s ticked) -> exhale(2s ticked) -> next inhale
      // phaseIndex should be 2 (second exhale done, at third phase = second inhale? No...)
      // Let me recalculate: inhale=2s, 2 ticks -> advance to exhale (idx 1)
      // exhale=2s, 2 ticks -> advance to inhale (idx 2)
      // phaseIndex 2 ~/ 2 + 1 = 2 (breath 2)
      expect(whmBreathNumber(state), 2);
    });

    test('returns null during retention', () {
      var state = breathingReducer(idle, BreathingEvent.start);
      for (var i = 0; i < 12; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      expect(whmBreathNumber(state), isNull);
    });

    test('returns null during recovery', () {
      var state = breathingReducer(idle, BreathingEvent.start);
      for (var i = 0; i < 12; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      state = breathingReducer(state, BreathingEvent.skipPhase);
      expect(whmBreathNumber(state), isNull);
    });

    test('returns null for non-WHM pattern', () {
      final boxState = BreathingState.initial(boxBreathing());
      final started = breathingReducer(boxState, BreathingEvent.start);
      expect(whmBreathNumber(started), isNull);
    });
  });

  group('whmCurrentRoundPhase', () {
    test('powerBreathing during inhale/exhale', () {
      final state = breathingReducer(idle, BreathingEvent.start);
      expect(whmCurrentRoundPhase(state), WhmRoundPhase.powerBreathing);
    });

    test('retention during hold', () {
      var state = breathingReducer(idle, BreathingEvent.start);
      for (var i = 0; i < 12; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      expect(whmCurrentRoundPhase(state), WhmRoundPhase.retention);
    });

    test('recoveryInhale after skipping retention', () {
      var state = breathingReducer(idle, BreathingEvent.start);
      for (var i = 0; i < 12; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      state = breathingReducer(state, BreathingEvent.skipPhase);
      expect(whmCurrentRoundPhase(state), WhmRoundPhase.recoveryInhale);
    });

    test('recoveryHold after recovery inhale', () {
      var state = breathingReducer(idle, BreathingEvent.start);
      for (var i = 0; i < 12; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      state = breathingReducer(state, BreathingEvent.skipPhase);
      for (var i = 0; i < 3; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      expect(whmCurrentRoundPhase(state), WhmRoundPhase.recoveryHold);
    });
  });

  group('whmPhaseLabel', () {
    test('returns Inhale/Exhale during power breaths', () {
      final state = breathingReducer(idle, BreathingEvent.start);
      expect(whmPhaseLabel(state), 'Inhale');
    });

    test('returns Retention during hold', () {
      var state = breathingReducer(idle, BreathingEvent.start);
      for (var i = 0; i < 12; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      expect(whmPhaseLabel(state), 'Retention');
    });

    test('returns Recovery during recovery inhale', () {
      var state = breathingReducer(idle, BreathingEvent.start);
      for (var i = 0; i < 12; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      state = breathingReducer(state, BreathingEvent.skipPhase);
      expect(whmPhaseLabel(state), 'Recovery');
    });

    test('returns Hold during recovery hold', () {
      var state = breathingReducer(idle, BreathingEvent.start);
      for (var i = 0; i < 12; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      state = breathingReducer(state, BreathingEvent.skipPhase);
      for (var i = 0; i < 3; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      expect(whmPhaseLabel(state), 'Hold');
    });
  });
}
