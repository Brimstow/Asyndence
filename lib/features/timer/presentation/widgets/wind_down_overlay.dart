import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:asyndence/core/providers/app_providers.dart';
import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/features/timer/application/timer_notifier.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

/// Overlay that renders a subtle border glow when the focus timer is
/// approaching the wind-down window (remaining time ≤ windDownSeconds).
///
/// This is a passive visual cue during focus — the active wind-down
/// countdown is shown by [TimerDisplay] in the main Column.
class WindDownOverlay extends ConsumerWidget {
  const WindDownOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(timerNotifierProvider);
    final settings = ref.watch(userSettingsProvider);

    final windDown = settings.windDownSeconds;
    if (windDown <= 0) return const SizedBox.shrink();

    final isFocusing = timerState.status == TimerStatus.focusing;
    if (!isFocusing) return const SizedBox.shrink();

    final remaining = timerState.remainingSeconds;
    if (remaining > windDown) return const SizedBox.shrink();

    final progress = 1.0 - (remaining / windDown);

    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: progress.clamp(0.0, 0.7),
        duration: const Duration(seconds: 2),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: Color.lerp(
                    AppColors.focusPrimary,
                    AppColors.breakPrimary,
                    progress,
                  ) ??
                  AppColors.breakPrimary,
              width: 3,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}
