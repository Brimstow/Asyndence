import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pulse/core/providers/app_providers.dart';
import 'package:pulse/core/theme/app_colors.dart';
import 'package:pulse/features/timer/application/timer_notifier.dart';
import 'package:pulse/features/timer/domain/enums/timer_status.dart';

/// Subtle border glow overlay that activates when the focus session is
/// approaching its end (within [windDownSeconds] of break time).
///
/// Self-managing visibility based on timer state and user settings.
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

    // Progress from 0 (just entered wind-down) to 1 (break starts).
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
