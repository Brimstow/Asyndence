import 'package:asyndence/core/utils/time_format.dart';
import 'package:asyndence/features/timer/domain/entities/timer_state.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

/// Formats a [TimerState] into the window title string.
///
/// Pure function — no side effects, trivially testable.
String formatWindowTitle(TimerState state) => switch (state.status) {
      TimerStatus.idle => 'Asyndence',
      TimerStatus.completed => 'Asyndence',
      TimerStatus.focusing =>
        'Asyndence \u2014 ${formatMMSS(state.remainingSeconds)} Focus',
      TimerStatus.paused =>
        'Asyndence \u2014 ${formatMMSS(state.remainingSeconds)} Paused',
      TimerStatus.windDown =>
        'Asyndence \u2014 ${formatMMSS(state.remainingSeconds)} Wind Down',
      TimerStatus.breakTime =>
        'Asyndence \u2014 ${formatMMSS(state.remainingSeconds)} Break',
      TimerStatus.breakPaused =>
        'Asyndence \u2014 ${formatMMSS(state.remainingSeconds)} Break (Paused)',
      TimerStatus.rampUp =>
        'Asyndence \u2014 ${formatMMSS(state.remainingSeconds)} Ramp Up',
    };
