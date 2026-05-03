import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pulse/features/breathing/application/breathing_notifier.dart';
import 'package:pulse/features/breathing/domain/enums/breathing_pattern_type.dart';
import 'package:pulse/features/breathing/domain/enums/breathing_status.dart';
import 'package:pulse/features/breathing/domain/logic/breathing_patterns.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    // Stop any active exercise to cancel internal timers.
    final state = container.read(breathingNotifierProvider);
    if (state.isActive || state.status == BreathingStatus.paused) {
      container.read(breathingNotifierProvider.notifier).stop();
    }
    container.dispose();
  });

  group('initial state', () {
    test('starts with idle status', () {
      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.idle);
    });

    test('starts with boxBreathing pattern', () {
      final state = container.read(breathingNotifierProvider);
      expect(state.pattern.type, BreathingPatternType.boxBreathing);
    });

    test('starts with 0 elapsed seconds', () {
      final state = container.read(breathingNotifierProvider);
      expect(state.totalElapsedSeconds, 0);
    });
  });

  group('startExercise', () {
    test('transitions to inhaling', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());

      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.inhaling);
    });

    test('sets phase remaining to first phase duration', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());

      final state = container.read(breathingNotifierProvider);
      expect(state.phaseRemainingSeconds, 4); // box breathing inhale = 4s
    });

    test('sets current cycle to 1', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());

      final state = container.read(breathingNotifierProvider);
      expect(state.currentCycle, 1);
    });

    test('uses default cycles from pattern', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());

      final state = container.read(breathingNotifierProvider);
      expect(state.totalCycles, 4); // boxBreathing default
    });

    test('overrides cycles when specified', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing(), cycles: 2);

      final state = container.read(breathingNotifierProvider);
      expect(state.totalCycles, 2);
    });

    test('changes pattern when starting with different one', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(resonanceBreathing());

      final state = container.read(breathingNotifierProvider);
      expect(state.pattern.type, BreathingPatternType.resonanceBreathing);
    });

    test(
        'resonance breathing starts on inhale (skips no zero-duration at index 0)',
        () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(resonanceBreathing());

      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.inhaling);
      expect(state.phaseRemainingSeconds, 5); // resonance inhale = 5s
    });
  });

  group('pause', () {
    test('transitions from active to paused', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());
      container.read(breathingNotifierProvider.notifier).pause();

      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.paused);
    });

    test('preserves statusBeforePause', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());
      container.read(breathingNotifierProvider.notifier).pause();

      final state = container.read(breathingNotifierProvider);
      expect(state.statusBeforePause, BreathingStatus.inhaling);
    });
  });

  group('resume', () {
    test('restores status from before pause', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());
      container.read(breathingNotifierProvider.notifier).pause();
      container.read(breathingNotifierProvider.notifier).resume();

      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.inhaling);
    });

    test('clears statusBeforePause after resume', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());
      container.read(breathingNotifierProvider.notifier).pause();
      container.read(breathingNotifierProvider.notifier).resume();

      final state = container.read(breathingNotifierProvider);
      expect(state.statusBeforePause, isNull);
    });
  });

  group('skipPhase', () {
    test('advances to next phase', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());

      // Currently on inhale (index 0), skip to holdFull (index 1)
      container.read(breathingNotifierProvider.notifier).skipPhase();

      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.holdingFull);
      expect(state.currentPhaseIndex, 1);
    });
  });

  group('stop', () {
    test('returns to idle', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());
      container.read(breathingNotifierProvider.notifier).stop();

      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.idle);
    });

    test('stop from paused returns to idle', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());
      container.read(breathingNotifierProvider.notifier).pause();
      container.read(breathingNotifierProvider.notifier).stop();

      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.idle);
    });
  });
}
