import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/timer/domain/entities/timer_state.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

void main() {
  group('TimerState.initial', () {
    test('creates idle state with correct defaults', () {
      final state = TimerState.initial();
      expect(state.status, TimerStatus.idle);
      expect(state.remainingSeconds, 90 * 60);
      expect(state.focusDurationSeconds, 90 * 60);
      expect(state.breakDurationSeconds, 20 * 60);
      expect(state.completedSessions, 0);
    });

    test('accepts custom durations', () {
      final state = TimerState.initial(focusMinutes: 25, breakMinutes: 5);
      expect(state.remainingSeconds, 25 * 60);
      expect(state.focusDurationSeconds, 25 * 60);
      expect(state.breakDurationSeconds, 5 * 60);
    });
  });

  group('equality', () {
    test('identical states are equal', () {
      final a = TimerState.initial();
      final b = TimerState.initial();
      expect(a, b);
    });

    test('different status makes states unequal', () {
      final a = TimerState.initial();
      final b = a.copyWith(status: TimerStatus.focusing);
      expect(a, isNot(b));
    });

    test('different remainingSeconds makes states unequal', () {
      final a = TimerState.initial();
      final b = a.copyWith(remainingSeconds: 100);
      expect(a, isNot(b));
    });
  });

  group('copyWith', () {
    test('preserves unchanged fields', () {
      final state = TimerState.initial();
      final copied = state.copyWith(status: TimerStatus.focusing);
      expect(copied.remainingSeconds, state.remainingSeconds);
      expect(copied.focusDurationSeconds, state.focusDurationSeconds);
      expect(copied.breakDurationSeconds, state.breakDurationSeconds);
      expect(copied.completedSessions, state.completedSessions);
    });

    test('updates specified fields', () {
      final state = TimerState.initial();
      final copied = state.copyWith(
        status: TimerStatus.breakTime,
        remainingSeconds: 300,
        completedSessions: 5,
      );
      expect(copied.status, TimerStatus.breakTime);
      expect(copied.remainingSeconds, 300);
      expect(copied.completedSessions, 5);
    });
  });
}
