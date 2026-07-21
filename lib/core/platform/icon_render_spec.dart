import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/features/timer/domain/entities/timer_state.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

/// Describes what to render in the dynamic taskbar/dock icon.
///
/// Pure data — no rendering logic. Built by [buildIconSpec], consumed by
/// [renderIconPng]. Returns `null` for idle/completed (restore static icon).
class IconRenderSpec {
  const IconRenderSpec({
    required this.progress,
    required this.phaseColor,
    required this.displayText,
    required this.isDimmed,
  });

  /// Fraction of time elapsed (0.0 = just started, 1.0 = done).
  final double progress;

  /// ARGB color value for the progress arc.
  final int phaseColor;

  /// Abbreviated time: minutes ("25") or seconds (":09").
  final String displayText;

  /// True when paused — arc drawn at reduced opacity.
  final bool isDimmed;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IconRenderSpec &&
          progress == other.progress &&
          phaseColor == other.phaseColor &&
          displayText == other.displayText &&
          isDimmed == other.isDimmed;

  @override
  int get hashCode => Object.hash(progress, phaseColor, displayText, isDimmed);
}

/// Builds an [IconRenderSpec] from the current timer state.
///
/// Returns `null` only for the completed state (restore static icon).
/// All other states — including idle — produce a dynamic icon showing
/// the countdown so the timer is visible in the taskbar immediately.
IconRenderSpec? buildIconSpec(TimerState state) {
  final int color;
  final bool dimmed;

  switch (state.status) {
    case TimerStatus.completed:
      return null;
    case TimerStatus.idle:
      color = AppColors.focusPrimary.toARGB32();
      dimmed = true;
    case TimerStatus.focusing:
      color = AppColors.focusPrimary.toARGB32();
      dimmed = false;
    case TimerStatus.paused:
      color = AppColors.focusPrimary.toARGB32();
      dimmed = true;
    case TimerStatus.windDown:
      color = AppColors.breakPrimary.toARGB32();
      dimmed = false;
    case TimerStatus.breakTime:
      color = AppColors.breakPrimary.toARGB32();
      dimmed = false;
    case TimerStatus.breakPaused:
      color = AppColors.breakPrimary.toARGB32();
      dimmed = true;
    case TimerStatus.rampUp:
      color = AppColors.focusPrimary.toARGB32();
      dimmed = false;
  }

  final total = switch (state.status) {
    TimerStatus.windDown => state.windDownSeconds,
    TimerStatus.breakTime ||
    TimerStatus.breakPaused =>
      state.breakDurationSeconds,
    TimerStatus.rampUp => state.rampUpSeconds,
    _ => state.focusDurationSeconds,
  };

  final elapsed = total > 0 ? 1.0 - (state.remainingSeconds / total) : 1.0;
  final progress = elapsed.clamp(0.0, 1.0);

  final remaining = state.remainingSeconds;
  final displayText = remaining >= 60
      ? '${remaining ~/ 60}'
      : ':${(remaining % 60).toString().padLeft(2, '0')}';

  return IconRenderSpec(
    progress: progress,
    phaseColor: color,
    displayText: displayText,
    isDimmed: dimmed,
  );
}
