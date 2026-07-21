import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/providers/ambient_phase_bridge_providers.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_phase.dart';
import 'package:asyndence/features/timer/domain/enums/break_phase.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

void main() {
  group('mapTimerStateToAmbientPhase', () {
    test('windDown status maps to AmbientPhase.windDown', () {
      expect(
        mapTimerStateToAmbientPhase(TimerStatus.windDown, null),
        AmbientPhase.windDown,
      );
    });

    test('rampUp status maps to AmbientPhase.rampUp', () {
      expect(
        mapTimerStateToAmbientPhase(TimerStatus.rampUp, null),
        AmbientPhase.rampUp,
      );
    });

    test('breakTime + BreakPhase.breathing maps to AmbientPhase.breathing', () {
      expect(
        mapTimerStateToAmbientPhase(
          TimerStatus.breakTime,
          BreakPhase.breathing,
        ),
        AmbientPhase.breathing,
      );
    });

    test('breakTime + freeBreak maps to null (no ambient bed)', () {
      expect(
        mapTimerStateToAmbientPhase(
          TimerStatus.breakTime,
          BreakPhase.freeBreak,
        ),
        isNull,
      );
    });

    test('breakTime with no break phase maps to null', () {
      expect(
        mapTimerStateToAmbientPhase(TimerStatus.breakTime, null),
        isNull,
      );
    });

    test('idle / focusing / paused / breakPaused / completed all map to null',
        () {
      const silentStatuses = <TimerStatus>[
        TimerStatus.idle,
        TimerStatus.focusing,
        TimerStatus.paused,
        TimerStatus.breakPaused,
        TimerStatus.completed,
      ];
      for (final status in silentStatuses) {
        expect(
          mapTimerStateToAmbientPhase(status, null),
          isNull,
          reason: '$status should not produce an ambient phase',
        );
      }
    });
  });
}
