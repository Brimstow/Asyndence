import 'package:flutter/material.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';

/// Breathing exercise controls: pause/resume, skip phase, stop.
///
/// Dumb widget: receives all state and callbacks via constructor.
class BreathingControls extends StatelessWidget {
  const BreathingControls({
    super.key,
    required this.status,
    required this.onPause,
    required this.onResume,
    required this.onSkipPhase,
    required this.onStop,
    this.skipLabel,
  });

  final BreathingStatus status;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onSkipPhase;
  final VoidCallback onStop;

  /// Override the default "Skip" label (e.g. "End Hold" for WHM retention).
  final String? skipLabel;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Stop button (always visible during exercise)
              _SecondaryButton(
                icon: Icons.stop_rounded,
                label: 'Stop',
                onPressed: onStop,
              ),
              const SizedBox(width: 24),
              // Pause / Resume
              _PrimaryButton(
                icon: status == BreathingStatus.paused
                    ? Icons.play_arrow_rounded
                    : Icons.pause_rounded,
                label: status == BreathingStatus.paused ? 'Resume' : 'Pause',
                onPressed:
                    status == BreathingStatus.paused ? onResume : onPause,
              ),
              const SizedBox(width: 24),
              // Skip phase
              _SecondaryButton(
                icon: Icons.skip_next_rounded,
                label: skipLabel ?? 'Skip',
                onPressed: onSkipPhase,
              ),
            ],
          ),
        ],
      );
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.breakPrimary,
          foregroundColor: AppColors.background,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      );
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.outlined(
            onPressed: onPressed,
            icon: Icon(icon, color: AppColors.onSurface),
            style: IconButton.styleFrom(
              side: BorderSide(
                  color: AppColors.onSurfaceDim.withValues(alpha: 0.3)),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: AppTypography.caption),
        ],
      );
}
