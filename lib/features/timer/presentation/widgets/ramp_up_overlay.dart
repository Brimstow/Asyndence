import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:asyndence/core/providers/app_providers.dart';
import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/features/timer/application/timer_notifier.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

/// Overlay that renders the "Ready to focus?" card when the timer reaches
/// [TimerStatus.completed] in free break mode (when rampUpSeconds > 0).
///
/// The active ramp-up countdown is shown by [TimerDisplay] in the main Column.
class RampUpOverlay extends ConsumerWidget {
  const RampUpOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(timerNotifierProvider);
    final settings = ref.watch(userSettingsProvider);

    // Only show the legacy "Ready to focus?" card on completed in free mode.
    if (settings.rampUpSeconds <= 0) return const SizedBox.shrink();
    if (timerState.status != TimerStatus.completed) {
      return const SizedBox.shrink();
    }

    return Center(
      child: Card(
        color: AppColors.surface,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: AppColors.focusPrimary.withValues(alpha: 0.3),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Ready to focus?',
                style: AppTypography.headline.copyWith(
                  color: AppColors.onBackground,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Take a moment to set your intention for the next session.',
                style: AppTypography.body.copyWith(
                  color: AppColors.onSurfaceDim,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () =>
                    ref.read(timerNotifierProvider.notifier).start(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.focusPrimary,
                  foregroundColor: AppColors.background,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
                child: const Text('Start Focus'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
