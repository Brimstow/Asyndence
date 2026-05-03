import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pulse/core/providers/app_providers.dart';
import 'package:pulse/core/theme/app_colors.dart';
import 'package:pulse/core/theme/app_typography.dart';
import 'package:pulse/features/timer/application/timer_notifier.dart';
import 'package:pulse/features/timer/domain/enums/timer_status.dart';

/// Overlay shown when the break completes, offering a gentle transition
/// back to focus with an optional intention prompt.
///
/// Self-managing: shows on [TimerStatus.completed], disappears when skipped
/// or the user starts a new session.
class RampUpOverlay extends ConsumerWidget {
  const RampUpOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(timerNotifierProvider);
    final settings = ref.watch(userSettingsProvider);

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
