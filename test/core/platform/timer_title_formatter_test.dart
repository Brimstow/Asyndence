import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/platform/timer_title_formatter.dart';
import 'package:asyndence/features/timer/domain/entities/timer_state.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

void main() {
  TimerState stateWith(TimerStatus status, {int remaining = 1500}) =>
      TimerState(
        status: status,
        remainingSeconds: remaining,
        focusDurationSeconds: 5400,
        breakDurationSeconds: 1200,
        completedSessions: 0,
      );

  group('formatWindowTitle', () {
    test('idle -> "Asyndence"', () {
      expect(formatWindowTitle(stateWith(TimerStatus.idle)), 'Asyndence');
    });

    test('completed -> "Asyndence"', () {
      expect(
        formatWindowTitle(stateWith(TimerStatus.completed, remaining: 0)),
        'Asyndence',
      );
    });

    test('focusing -> "Asyndence — MM:SS Focus"', () {
      expect(
        formatWindowTitle(stateWith(TimerStatus.focusing, remaining: 5400)),
        'Asyndence \u2014 90:00 Focus',
      );
    });

    test('paused -> "Asyndence — MM:SS Paused"', () {
      expect(
        formatWindowTitle(stateWith(TimerStatus.paused, remaining: 3000)),
        'Asyndence \u2014 50:00 Paused',
      );
    });

    test('breakTime -> "Asyndence — MM:SS Break"', () {
      expect(
        formatWindowTitle(stateWith(TimerStatus.breakTime, remaining: 1200)),
        'Asyndence \u2014 20:00 Break',
      );
    });

    test('breakPaused -> "Asyndence — MM:SS Break (Paused)"', () {
      expect(
        formatWindowTitle(stateWith(TimerStatus.breakPaused, remaining: 600)),
        'Asyndence \u2014 10:00 Break (Paused)',
      );
    });

    test('single-digit seconds formatted correctly', () {
      expect(
        formatWindowTitle(stateWith(TimerStatus.focusing, remaining: 61)),
        'Asyndence \u2014 01:01 Focus',
      );
    });

    test('windDown -> "Asyndence — MM:SS Wind Down"', () {
      expect(
        formatWindowTitle(stateWith(TimerStatus.windDown, remaining: 90)),
        'Asyndence \u2014 01:30 Wind Down',
      );
    });

    test('rampUp -> "Asyndence — MM:SS Ramp Up"', () {
      expect(
        formatWindowTitle(stateWith(TimerStatus.rampUp, remaining: 45)),
        'Asyndence \u2014 00:45 Ramp Up',
      );
    });
  });
}
