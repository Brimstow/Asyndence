import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/breathing/domain/entities/breathing_state.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_event.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';
import 'package:asyndence/features/breathing/domain/logic/breathing_patterns.dart';
import 'package:asyndence/features/breathing/domain/logic/breathing_reducer.dart';

void main() {
  // Box breathing: inhale(4), holdFull(4), exhale(4), holdEmpty(4)
  late BreathingState idle;

  setUp(() {
    idle = BreathingState.initial(boxBreathing(cycles: 2));
  });

  // -----------------------------------------------------------------------
  // idle state
  // -----------------------------------------------------------------------
  group('idle state', () {
    test('start -> inhaling with first phase duration', () {
      final result = breathingReducer(idle, BreathingEvent.start);
      expect(result.status, BreathingStatus.inhaling);
      expect(result.phaseRemainingSeconds, 4);
      expect(result.currentPhaseIndex, 0);
      expect(result.currentCycle, 1);
      expect(result.totalElapsedSeconds, 0);
    });

    test('tick in idle -> no change', () {
      expect(breathingReducer(idle, BreathingEvent.tick), idle);
    });

    test('pause in idle -> no change', () {
      expect(breathingReducer(idle, BreathingEvent.pause), idle);
    });

    test('resume in idle -> no change', () {
      expect(breathingReducer(idle, BreathingEvent.resume), idle);
    });

    test('skipPhase in idle -> no change', () {
      expect(breathingReducer(idle, BreathingEvent.skipPhase), idle);
    });

    test('stop in idle -> no change', () {
      expect(breathingReducer(idle, BreathingEvent.stop), idle);
    });
  });

  // -----------------------------------------------------------------------
  // inhaling state
  // -----------------------------------------------------------------------
  group('inhaling state', () {
    late BreathingState inhaling;

    setUp(() {
      inhaling = breathingReducer(idle, BreathingEvent.start);
    });

    test('tick decrements phaseRemainingSeconds', () {
      final result = breathingReducer(inhaling, BreathingEvent.tick);
      expect(result.phaseRemainingSeconds, 3);
      expect(result.totalElapsedSeconds, 1);
      expect(result.status, BreathingStatus.inhaling);
    });

    test('tick at 1s transitions to holdingFull', () {
      var state = inhaling;
      // Tick 3 times to get to 1s remaining
      for (var i = 0; i < 3; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      expect(state.phaseRemainingSeconds, 1);

      final result = breathingReducer(state, BreathingEvent.tick);
      expect(result.status, BreathingStatus.holdingFull);
      expect(result.phaseRemainingSeconds, 4);
      expect(result.currentPhaseIndex, 1);
    });

    test('pause -> paused with statusBeforePause', () {
      final result = breathingReducer(inhaling, BreathingEvent.pause);
      expect(result.status, BreathingStatus.paused);
      expect(result.statusBeforePause, BreathingStatus.inhaling);
    });

    test('skipPhase -> advances to holdingFull', () {
      final result = breathingReducer(inhaling, BreathingEvent.skipPhase);
      expect(result.status, BreathingStatus.holdingFull);
      expect(result.currentPhaseIndex, 1);
      expect(result.phaseRemainingSeconds, 4);
    });

    test('stop -> idle', () {
      final result = breathingReducer(inhaling, BreathingEvent.stop);
      expect(result.status, BreathingStatus.idle);
    });

    test('start in inhaling -> no change', () {
      expect(breathingReducer(inhaling, BreathingEvent.start), inhaling);
    });
  });

  // -----------------------------------------------------------------------
  // holdingFull state
  // -----------------------------------------------------------------------
  group('holdingFull state', () {
    late BreathingState holdingFull;

    setUp(() {
      // Start then skip to holdFull
      holdingFull = breathingReducer(
        breathingReducer(idle, BreathingEvent.start),
        BreathingEvent.skipPhase,
      );
      expect(holdingFull.status, BreathingStatus.holdingFull);
    });

    test('tick decrements remaining', () {
      final result = breathingReducer(holdingFull, BreathingEvent.tick);
      expect(result.phaseRemainingSeconds, 3);
    });

    test('tick at 1s transitions to exhaling', () {
      var state = holdingFull;
      for (var i = 0; i < 3; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      final result = breathingReducer(state, BreathingEvent.tick);
      expect(result.status, BreathingStatus.exhaling);
      expect(result.currentPhaseIndex, 2);
    });

    test('pause preserves holdingFull in statusBeforePause', () {
      final result = breathingReducer(holdingFull, BreathingEvent.pause);
      expect(result.statusBeforePause, BreathingStatus.holdingFull);
    });
  });

  // -----------------------------------------------------------------------
  // exhaling state
  // -----------------------------------------------------------------------
  group('exhaling state', () {
    late BreathingState exhaling;

    setUp(() {
      var state = breathingReducer(idle, BreathingEvent.start);
      // Skip inhale -> holdFull -> exhale
      state = breathingReducer(state, BreathingEvent.skipPhase);
      state = breathingReducer(state, BreathingEvent.skipPhase);
      exhaling = state;
      expect(exhaling.status, BreathingStatus.exhaling);
    });

    test('tick at 1s transitions to holdingEmpty', () {
      var state = exhaling;
      for (var i = 0; i < 3; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      final result = breathingReducer(state, BreathingEvent.tick);
      expect(result.status, BreathingStatus.holdingEmpty);
      expect(result.currentPhaseIndex, 3);
    });
  });

  // -----------------------------------------------------------------------
  // holdingEmpty state (last phase in box breathing cycle)
  // -----------------------------------------------------------------------
  group('holdingEmpty state', () {
    late BreathingState holdingEmpty;

    setUp(() {
      var state = breathingReducer(idle, BreathingEvent.start);
      // Skip through: inhale -> holdFull -> exhale -> holdEmpty
      state = breathingReducer(state, BreathingEvent.skipPhase);
      state = breathingReducer(state, BreathingEvent.skipPhase);
      state = breathingReducer(state, BreathingEvent.skipPhase);
      holdingEmpty = state;
      expect(holdingEmpty.status, BreathingStatus.holdingEmpty);
      expect(holdingEmpty.currentCycle, 1);
    });

    test('tick at 1s wraps to cycle 2 inhaling', () {
      var state = holdingEmpty;
      for (var i = 0; i < 3; i++) {
        state = breathingReducer(state, BreathingEvent.tick);
      }
      final result = breathingReducer(state, BreathingEvent.tick);
      expect(result.status, BreathingStatus.inhaling);
      expect(result.currentCycle, 2);
      expect(result.currentPhaseIndex, 0);
      expect(result.phaseRemainingSeconds, 4);
    });

    test('skipPhase wraps to cycle 2 inhaling', () {
      final result = breathingReducer(holdingEmpty, BreathingEvent.skipPhase);
      expect(result.status, BreathingStatus.inhaling);
      expect(result.currentCycle, 2);
    });
  });

  // -----------------------------------------------------------------------
  // paused state
  // -----------------------------------------------------------------------
  group('paused state', () {
    late BreathingState paused;

    setUp(() {
      final inhaling = breathingReducer(idle, BreathingEvent.start);
      paused = breathingReducer(inhaling, BreathingEvent.pause);
    });

    test('resume -> restores previous status', () {
      final result = breathingReducer(paused, BreathingEvent.resume);
      expect(result.status, BreathingStatus.inhaling);
      expect(result.statusBeforePause, isNull);
    });

    test('stop -> idle', () {
      final result = breathingReducer(paused, BreathingEvent.stop);
      expect(result.status, BreathingStatus.idle);
    });

    test('skipPhase from paused -> advances to next phase', () {
      final result = breathingReducer(paused, BreathingEvent.skipPhase);
      expect(result.status, BreathingStatus.holdingFull);
      expect(result.statusBeforePause, isNull);
    });

    test('tick in paused -> no change', () {
      expect(breathingReducer(paused, BreathingEvent.tick), paused);
    });

    test('start in paused -> no change', () {
      expect(breathingReducer(paused, BreathingEvent.start), paused);
    });
  });

  // -----------------------------------------------------------------------
  // completed state
  // -----------------------------------------------------------------------
  group('completed state', () {
    late BreathingState completed;

    setUp(() {
      // Run through all cycles of a 1-cycle box breathing
      final oneCycle = BreathingState.initial(boxBreathing(cycles: 1));
      var state = breathingReducer(oneCycle, BreathingEvent.start);
      // Skip all 4 phases to complete the single cycle
      state = breathingReducer(state, BreathingEvent.skipPhase); // holdFull
      state = breathingReducer(state, BreathingEvent.skipPhase); // exhale
      state = breathingReducer(state, BreathingEvent.skipPhase); // holdEmpty
      // holdEmpty skip wraps cycle -> cycle 2 > totalCycles(1) -> completed
      state = breathingReducer(state, BreathingEvent.skipPhase);
      completed = state;
      expect(completed.status, BreathingStatus.completed);
    });

    test('stop -> idle', () {
      final result = breathingReducer(completed, BreathingEvent.stop);
      expect(result.status, BreathingStatus.idle);
    });

    test('start in completed -> no change', () {
      expect(breathingReducer(completed, BreathingEvent.start), completed);
    });

    test('tick in completed -> no change', () {
      expect(breathingReducer(completed, BreathingEvent.tick), completed);
    });
  });

  // -----------------------------------------------------------------------
  // Zero-duration phase skipping
  // -----------------------------------------------------------------------
  group('zero-duration phase skipping', () {
    test('4-7-8 skips holdEmpty (duration=0)', () {
      final state478 = BreathingState.initial(breathing478(cycles: 1));
      var state = breathingReducer(state478, BreathingEvent.start);
      // inhale(4) -> skip to holdFull
      state = breathingReducer(state, BreathingEvent.skipPhase);
      expect(state.status, BreathingStatus.holdingFull);
      // holdFull(7) -> skip to exhale
      state = breathingReducer(state, BreathingEvent.skipPhase);
      expect(state.status, BreathingStatus.exhaling);
      // exhale(8) -> skip: holdEmpty is 0, wraps to inhale -> cycle 2 > 1 -> completed
      state = breathingReducer(state, BreathingEvent.skipPhase);
      expect(state.status, BreathingStatus.completed);
    });

    test('resonance skips both holds (duration=0)', () {
      final stateRes = BreathingState.initial(resonanceBreathing(cycles: 1));
      var state = breathingReducer(stateRes, BreathingEvent.start);
      expect(state.status, BreathingStatus.inhaling);
      // inhale(5) -> skip: holdFull is 0, advances to exhale
      state = breathingReducer(state, BreathingEvent.skipPhase);
      expect(state.status, BreathingStatus.exhaling);
      // exhale(5) -> skip: holdEmpty is 0, wraps to inhale -> cycle 2 > 1 -> completed
      state = breathingReducer(state, BreathingEvent.skipPhase);
      expect(state.status, BreathingStatus.completed);
    });

    test('resonance start lands on inhale (skips nothing at index 0)', () {
      final stateRes = BreathingState.initial(resonanceBreathing());
      final state = breathingReducer(stateRes, BreathingEvent.start);
      expect(state.status, BreathingStatus.inhaling);
      expect(state.currentPhaseIndex, 0);
      expect(state.phaseRemainingSeconds, 5);
    });
  });

  // -----------------------------------------------------------------------
  // Full exercise cycle
  // -----------------------------------------------------------------------
  group('full exercise via ticks', () {
    test('box breathing 1 cycle completes after 16 ticks', () {
      final oneCycle = BreathingState.initial(boxBreathing(cycles: 1));
      var state = breathingReducer(oneCycle, BreathingEvent.start);

      // 4 ticks inhale + 4 ticks holdFull + 4 ticks exhale + 4 ticks holdEmpty = 16
      for (var i = 0; i < 16; i++) {
        expect(state.status, isNot(BreathingStatus.completed),
            reason: 'should not complete before tick $i');
        state = breathingReducer(state, BreathingEvent.tick);
      }

      expect(state.status, BreathingStatus.completed);
      expect(state.totalElapsedSeconds, 16);
    });

    test('resonance breathing 1 cycle completes after 10 ticks', () {
      final oneCycle = BreathingState.initial(resonanceBreathing(cycles: 1));
      var state = breathingReducer(oneCycle, BreathingEvent.start);

      // 5 ticks inhale + 5 ticks exhale = 10 (holds are 0, skipped)
      for (var i = 0; i < 10; i++) {
        expect(state.status, isNot(BreathingStatus.completed),
            reason: 'should not complete before tick $i');
        state = breathingReducer(state, BreathingEvent.tick);
      }

      expect(state.status, BreathingStatus.completed);
      expect(state.totalElapsedSeconds, 10);
    });

    test('4-7-8 breathing 1 cycle completes after 19 ticks', () {
      final oneCycle = BreathingState.initial(breathing478(cycles: 1));
      var state = breathingReducer(oneCycle, BreathingEvent.start);

      // 4 + 7 + 8 + 0(skipped) = 19
      for (var i = 0; i < 19; i++) {
        expect(state.status, isNot(BreathingStatus.completed),
            reason: 'should not complete before tick $i');
        state = breathingReducer(state, BreathingEvent.tick);
      }

      expect(state.status, BreathingStatus.completed);
      expect(state.totalElapsedSeconds, 19);
    });
  });

  // -----------------------------------------------------------------------
  // Elapsed time tracking
  // -----------------------------------------------------------------------
  group('elapsed time', () {
    test('totalElapsedSeconds increments on each tick', () {
      var state = breathingReducer(idle, BreathingEvent.start);
      expect(state.totalElapsedSeconds, 0);

      state = breathingReducer(state, BreathingEvent.tick);
      expect(state.totalElapsedSeconds, 1);

      state = breathingReducer(state, BreathingEvent.tick);
      expect(state.totalElapsedSeconds, 2);
    });

    test('elapsed does not increment when paused', () {
      var state = breathingReducer(idle, BreathingEvent.start);
      state = breathingReducer(state, BreathingEvent.tick);
      expect(state.totalElapsedSeconds, 1);

      state = breathingReducer(state, BreathingEvent.pause);
      state = breathingReducer(state, BreathingEvent.tick); // tick while paused
      expect(state.totalElapsedSeconds, 1); // unchanged
    });
  });
}
