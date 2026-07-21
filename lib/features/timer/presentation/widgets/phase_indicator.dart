import 'package:flutter/material.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

/// Shows the current phase label (Focus / Break / Ready) with phase color.
///
/// Dumb widget — receives status via constructor, no providers.
class PhaseIndicator extends StatelessWidget {
  const PhaseIndicator({
    super.key,
    required this.status,
  });

  final TimerStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = _labelAndColor;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Text(
        label.toUpperCase(),
        key: ValueKey(label),
        style: AppTypography.headline.copyWith(
          color: color,
          letterSpacing: 3,
        ),
      ),
    );
  }

  (String, Color) get _labelAndColor => switch (status) {
        TimerStatus.focusing || TimerStatus.paused => (
            'Focus',
            AppColors.focusPrimary
          ),
        TimerStatus.windDown => ('Wind Down', AppColors.breakPrimary),
        TimerStatus.breakTime || TimerStatus.breakPaused => (
            'Break',
            AppColors.breakPrimary
          ),
        TimerStatus.rampUp => ('Ramp Up', AppColors.focusPrimary),
        TimerStatus.completed => ('Complete', AppColors.breakPrimary),
        TimerStatus.idle => ('Ready', AppColors.onSurfaceDim),
      };
}
