import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/platform/icon_render_spec.dart';
import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/features/timer/domain/entities/timer_state.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

void main() {
  TimerState stateWith(
    TimerStatus status, {
    int remaining = 1500,
    int focusDuration = 5400,
    int breakDuration = 1200,
  }) => TimerState(
    status: status,
    remainingSeconds: remaining,
    focusDurationSeconds: focusDuration,
    breakDurationSeconds: breakDuration,
    completedSessions: 0,
  );

  group('buildIconSpec', () {
    test('idle returns spec with focusPrimary, dimmed, progress 0', () {
      final spec = buildIconSpec(
        stateWith(TimerStatus.idle, remaining: 5400, focusDuration: 5400),
      )!;
      expect(spec.phaseColor, AppColors.focusPrimary.toARGB32());
      expect(spec.isDimmed, true);
      expect(spec.progress, 0.0);
      expect(spec.displayText, '90');
    });

    test('completed returns null', () {
      expect(
        buildIconSpec(stateWith(TimerStatus.completed, remaining: 0)),
        isNull,
      );
    });

    test('focusing uses focusPrimary, not dimmed', () {
      final spec = buildIconSpec(
        stateWith(TimerStatus.focusing, remaining: 2700, focusDuration: 5400),
      )!;
      expect(spec.phaseColor, AppColors.focusPrimary.toARGB32());
      expect(spec.isDimmed, false);
    });

    test('paused uses focusPrimary, dimmed', () {
      final spec = buildIconSpec(
        stateWith(TimerStatus.paused, remaining: 2700, focusDuration: 5400),
      )!;
      expect(spec.phaseColor, AppColors.focusPrimary.toARGB32());
      expect(spec.isDimmed, true);
    });

    test('breakTime uses breakPrimary, not dimmed', () {
      final spec = buildIconSpec(
        stateWith(TimerStatus.breakTime, remaining: 600, breakDuration: 1200),
      )!;
      expect(spec.phaseColor, AppColors.breakPrimary.toARGB32());
      expect(spec.isDimmed, false);
    });

    test('breakPaused uses breakPrimary, dimmed', () {
      final spec = buildIconSpec(
        stateWith(TimerStatus.breakPaused, remaining: 600, breakDuration: 1200),
      )!;
      expect(spec.phaseColor, AppColors.breakPrimary.toARGB32());
      expect(spec.isDimmed, true);
    });

    test('progress at start is 0.0', () {
      final spec = buildIconSpec(
        stateWith(TimerStatus.focusing, remaining: 5400, focusDuration: 5400),
      )!;
      expect(spec.progress, 0.0);
    });

    test('progress at halfway is 0.5', () {
      final spec = buildIconSpec(
        stateWith(TimerStatus.focusing, remaining: 2700, focusDuration: 5400),
      )!;
      expect(spec.progress, 0.5);
    });

    test('progress at end is clamped to 1.0', () {
      final spec = buildIconSpec(
        stateWith(TimerStatus.focusing, remaining: 0, focusDuration: 5400),
      )!;
      expect(spec.progress, 1.0);
    });

    test('break progress uses breakDuration', () {
      final spec = buildIconSpec(
        stateWith(TimerStatus.breakTime, remaining: 300, breakDuration: 1200),
      )!;
      expect(spec.progress, 0.75);
    });

    test('displayText shows minutes when >= 60s', () {
      final spec = buildIconSpec(
        stateWith(TimerStatus.focusing, remaining: 1500),
      )!;
      expect(spec.displayText, '25');
    });

    test('displayText shows minutes for exactly 60s', () {
      final spec = buildIconSpec(
        stateWith(TimerStatus.focusing, remaining: 60),
      )!;
      expect(spec.displayText, '1');
    });

    test('displayText shows :SS for under 60s', () {
      final spec = buildIconSpec(
        stateWith(TimerStatus.focusing, remaining: 45),
      )!;
      expect(spec.displayText, ':45');
    });

    test('displayText pads single-digit seconds', () {
      final spec = buildIconSpec(
        stateWith(TimerStatus.focusing, remaining: 9),
      )!;
      expect(spec.displayText, ':09');
    });

    test('displayText at 0 remaining shows :00', () {
      final spec = buildIconSpec(
        stateWith(TimerStatus.focusing, remaining: 0),
      )!;
      expect(spec.displayText, ':00');
    });
  });

  group('IconRenderSpec equality', () {
    test('identical specs are equal', () {
      const a = IconRenderSpec(
        progress: 0.5,
        phaseColor: 0xFFFF6B35,
        displayText: '25',
        isDimmed: false,
      );
      const b = IconRenderSpec(
        progress: 0.5,
        phaseColor: 0xFFFF6B35,
        displayText: '25',
        isDimmed: false,
      );
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('different progress makes unequal', () {
      const a = IconRenderSpec(
        progress: 0.5,
        phaseColor: 0xFFFF6B35,
        displayText: '25',
        isDimmed: false,
      );
      const b = IconRenderSpec(
        progress: 0.6,
        phaseColor: 0xFFFF6B35,
        displayText: '25',
        isDimmed: false,
      );
      expect(a, isNot(equals(b)));
    });

    test('different dimmed makes unequal', () {
      const a = IconRenderSpec(
        progress: 0.5,
        phaseColor: 0xFFFF6B35,
        displayText: '25',
        isDimmed: false,
      );
      const b = IconRenderSpec(
        progress: 0.5,
        phaseColor: 0xFFFF6B35,
        displayText: '25',
        isDimmed: true,
      );
      expect(a, isNot(equals(b)));
    });
  });
}
