import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pulse/core/theme/app_colors.dart';
import 'package:pulse/core/theme/app_typography.dart';
import 'package:pulse/features/breathing/application/breathing_notifier.dart';
import 'package:pulse/features/breathing/presentation/widgets/breathing_circle.dart';
import 'package:pulse/features/timer/application/timer_notifier.dart';
import 'package:pulse/features/timer/domain/enums/break_phase.dart';
import 'package:pulse/features/timer/domain/enums/timer_status.dart';

/// Overlay that shows the breathing circle inline on the timer page
/// during the structured breathing phase of a break.
///
/// Self-managing: only visible when the timer is in [TimerStatus.breakTime]
/// with [BreakPhase.breathing]. Provides pause/resume and skip controls.
class InlineBreathingOverlay extends ConsumerWidget {
  const InlineBreathingOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(timerNotifierProvider);
    final breathingState = ref.watch(breathingNotifierProvider);

    // Only show during structured breathing phase.
    if (timerState.status != TimerStatus.breakTime) {
      return const SizedBox.shrink();
    }
    if (timerState.breakPhase != BreakPhase.breathing) {
      return const SizedBox.shrink();
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            breathingState.pattern.name,
            style: AppTypography.label.copyWith(
              color: AppColors.breakPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Cycle ${breathingState.currentCycle} of ${breathingState.totalCycles}',
            style: AppTypography.caption.copyWith(
              color: AppColors.onSurfaceDim,
            ),
          ),
          const SizedBox(height: 24),
          BreathingCircle(
            status: breathingState.status,
            phaseProgress: breathingState.phaseProgress,
            phaseLabel: breathingState.currentPhase.type.label,
            phaseRemainingSeconds: breathingState.phaseRemainingSeconds,
            isOpenEnded: breathingState.isOpenEndedPhase,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (breathingState.isActive)
                TextButton.icon(
                  onPressed: () =>
                      ref.read(breathingNotifierProvider.notifier).pause(),
                  icon: const Icon(Icons.pause_rounded, size: 18),
                  label: const Text('Pause'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.onSurfaceDim,
                  ),
                )
              else if (breathingState.status.name == 'paused')
                TextButton.icon(
                  onPressed: () =>
                      ref.read(breathingNotifierProvider.notifier).resume(),
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: const Text('Resume'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.onSurfaceDim,
                  ),
                ),
              const SizedBox(width: 16),
              TextButton.icon(
                onPressed: () =>
                    ref.read(timerNotifierProvider.notifier).skip(),
                icon: const Icon(Icons.skip_next_rounded, size: 18),
                label: const Text('Skip'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.onSurfaceDim,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
