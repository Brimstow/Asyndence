import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/breathing/domain/entities/breathing_state.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_event.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';
import 'package:asyndence/features/breathing/domain/logic/breathing_patterns.dart';
import 'package:asyndence/features/breathing/domain/logic/breathing_reducer.dart';

void main() {
  // Use a small WHM pattern (3 breaths per round) for fast tests.
  late BreathingState idle;

  setUp(() {
    idle = BreathingState.initial(
      wimHofMethod(breathsPerRound: 3, rounds: 2),
    );
  });

  group('WHM start', () {
    test('start begins at first inhale', () {
      final result = breathingReducer(idle, BreathingEvent.start);
      expect(result.status, BreathingStatus.inhaling);
      expect(result.currentPhaseIndex, 0);
      expect(result.phaseRemainingSeconds, 2); // 2s inhale
      expect(result.currentCycle, 1);
    });
  });

  group('WHM power breaths', () {
    test('ticking through all power breaths reaches retention', () {
      var state = breathingReducer(idle, BreathingEvent.start);

      // 3 breaths = 6 phases (inhale 2s + exhale 2s each) = 12 ticks total
      for (var i = 0; i < 12; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }

      // Should now be at the retention hold (phase index 6)
      expect(state.status, BreathingStatus.holdingEmpty);
      expect(state.currentPhaseIndex, 6);
      expect(state.currentPhase.isOpenEnded, isTrue);
      expect(state.phaseRemainingSeconds, 0); // starts at 0
    });
  });

  group('WHM open-ended retention', () {
    late BreathingState retention;

    setUp(() {
      var state = breathingReducer(idle, BreathingEvent.start);
      // Tick through 3 power breaths (12 ticks)
      for (var i = 0; i < 12; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      retention = state;
    });

    test('tick on retention counts up', () {
      final ticked = breathingReducer(retention, BreathingEvent.tick);
      expect(ticked.phaseRemainingSeconds, 1);
      expect(ticked.currentPhaseIndex, 6); // still on retention
      expect(ticked.status, BreathingStatus.holdingEmpty);
    });

    test('multiple ticks accumulate elapsed', () {
      var state = retention;
      for (var i = 0; i < 90; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      expect(state.phaseRemainingSeconds, 90);
      expect(state.currentPhaseIndex, 6); // still on retention
    });

    test('retention never auto-advances', () {
      var state = retention;
      for (var i = 0; i < 300; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      expect(state.currentPhaseIndex, 6);
      expect(state.status, BreathingStatus.holdingEmpty);
    });

    test('skipPhase advances from retention to recovery inhale', () {
      final result = breathingReducer(retention, BreathingEvent.skipPhase);
      expect(result.status, BreathingStatus.inhaling);
      expect(result.currentPhaseIndex, 7); // recovery inhale
      expect(result.phaseRemainingSeconds, 3); // 3s recovery inhale
    });

    test('pause during retention preserves state', () {
      final paused = breathingReducer(retention, BreathingEvent.pause);
      expect(paused.status, BreathingStatus.paused);
      expect(paused.statusBeforePause, BreathingStatus.holdingEmpty);

      final resumed = breathingReducer(paused, BreathingEvent.resume);
      expect(resumed.status, BreathingStatus.holdingEmpty);
      expect(resumed.currentPhaseIndex, 6);
    });

    test('stop during retention returns to idle', () {
      final stopped = breathingReducer(retention, BreathingEvent.stop);
      expect(stopped.status, BreathingStatus.idle);
    });
  });

  group('WHM recovery', () {
    late BreathingState recovery;

    setUp(() {
      var state = breathingReducer(idle, BreathingEvent.start);
      for (var i = 0; i < 12; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      // Skip retention
      state = breathingReducer(state, BreathingEvent.skipPhase);
      recovery = state;
    });

    test('recovery inhale is 3 seconds', () {
      expect(recovery.status, BreathingStatus.inhaling);
      expect(recovery.phaseRemainingSeconds, 3);
      expect(recovery.currentPhaseIndex, 7);
    });

    test('ticking through recovery inhale reaches recovery hold', () {
      var state = recovery;
      for (var i = 0; i < 3; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      expect(state.status, BreathingStatus.holdingFull);
      expect(state.phaseRemainingSeconds, 15);
      expect(state.currentPhaseIndex, 8);
    });
  });

  group('WHM round completion', () {
    test('completing round 1 starts round 2', () {
      var state = breathingReducer(idle, BreathingEvent.start);

      // Power breaths: 12 ticks
      for (var i = 0; i < 12; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }

      // Skip retention
      state = breathingReducer(state, BreathingEvent.skipPhase);

      // Recovery inhale: 3 ticks
      for (var i = 0; i < 3; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }

      // Recovery hold: 15 ticks
      for (var i = 0; i < 15; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }

      // Should wrap to round 2
      expect(state.currentCycle, 2);
      expect(state.currentPhaseIndex, 0); // back to first inhale
      expect(state.status, BreathingStatus.inhaling);
    });

    test('completing all rounds reaches completed state', () {
      var state = breathingReducer(idle, BreathingEvent.start);

      // Two full rounds
      for (var round = 0; round < 2; round++) {
        // Power breaths: 12 ticks
        for (var i = 0; i < 12; i++) {
          state = breathingReducer(state, BreathingEvent.tick);
        }
        // Skip retention
        state = breathingReducer(state, BreathingEvent.skipPhase);
        // Recovery inhale: 3 ticks
        for (var i = 0; i < 3; i++) {
          state = breathingReducer(state, BreathingEvent.tick);
        }
        // Recovery hold: 15 ticks
        for (var i = 0; i < 15; i++) {
          state = breathingReducer(state, BreathingEvent.tick);
        }
      }

      expect(state.status, BreathingStatus.completed);
    });
  });

  group('WHM state properties', () {
    test('phaseProgress is 0.0 during open-ended retention', () {
      var state = breathingReducer(idle, BreathingEvent.start);
      for (var i = 0; i < 12; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      expect(state.currentPhase.isOpenEnded, isTrue);
      expect(state.phaseProgress, 0.0);
    });

    test('isOpenEndedPhase is true during retention', () {
      var state = breathingReducer(idle, BreathingEvent.start);
      for (var i = 0; i < 12; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      expect(state.isOpenEndedPhase, isTrue);
    });

    test('isOpenEndedPhase is false during power breaths', () {
      final state = breathingReducer(idle, BreathingEvent.start);
      expect(state.isOpenEndedPhase, isFalse);
    });
  });
}
