import 'package:pulse/core/utils/time_format.dart';
import 'package:pulse/features/timer/domain/entities/timer_state.dart';
import 'package:pulse/features/timer/domain/enums/timer_status.dart';

/// Formats a [TimerState] into the window title string.
///
/// Pure function — no side effects, trivially testable.
String formatWindowTitle(TimerState state) => switch (state.status) {
      TimerStatus.idle => 'PULSE',
      TimerStatus.completed => 'PULSE',
      TimerStatus.focusing =>
        'PULSE \u2014 ${formatMMSS(state.remainingSeconds)} Focus',
      TimerStatus.paused =>
        'PULSE \u2014 ${formatMMSS(state.remainingSeconds)} Paused',
      TimerStatus.windDown =>
        'PULSE \u2014 ${formatMMSS(state.remainingSeconds)} Wind Down',
      TimerStatus.breakTime =>
        'PULSE \u2014 ${formatMMSS(state.remainingSeconds)} Break',
      TimerStatus.breakPaused =>
        'PULSE \u2014 ${formatMMSS(state.remainingSeconds)} Break (Paused)',
      TimerStatus.rampUp =>
        'PULSE \u2014 ${formatMMSS(state.remainingSeconds)} Ramp Up',
    };
