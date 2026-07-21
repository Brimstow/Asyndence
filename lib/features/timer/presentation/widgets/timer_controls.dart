import 'package:flutter/material.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

/// Context-sensitive control buttons that change based on timer status.
///
/// Dumb widget — receives callbacks via constructor, no providers.
class TimerControls extends StatelessWidget {
  const TimerControls({
    super.key,
    required this.status,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onSkip,
    required this.onReset,
  });

  final TimerStatus status;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onSkip;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: _buildButtons(),
      );

  List<Widget> _buildButtons() => switch (status) {
        TimerStatus.idle => [
            _PrimaryButton(label: 'Start', onPressed: onStart)
          ],
        TimerStatus.focusing => [
            _SecondaryButton(
              icon: Icons.skip_next_rounded,
              onPressed: onSkip,
              tooltip: 'Skip to break',
            ),
            const SizedBox(width: 24),
            _PrimaryButton(label: 'Pause', onPressed: onPause),
            const SizedBox(width: 24),
            _SecondaryButton(
              icon: Icons.stop_rounded,
              onPressed: onReset,
              tooltip: 'Reset',
            ),
          ],
        TimerStatus.windDown => [
            _SecondaryButton(
              icon: Icons.skip_next_rounded,
              onPressed: onSkip,
              tooltip: 'Skip to breathing',
            ),
            const SizedBox(width: 24),
            _PrimaryButton(
              label: 'Pause',
              onPressed: onPause,
              color: AppColors.breakPrimary,
            ),
          ],
        TimerStatus.paused => [
            _SecondaryButton(
              icon: Icons.stop_rounded,
              onPressed: onReset,
              tooltip: 'Reset',
            ),
            const SizedBox(width: 24),
            _PrimaryButton(label: 'Resume', onPressed: onResume),
          ],
        TimerStatus.breakTime => [
            _SecondaryButton(
              icon: Icons.skip_next_rounded,
              onPressed: onSkip,
              tooltip: 'Skip break',
            ),
            const SizedBox(width: 24),
            _PrimaryButton(
              label: 'Pause',
              onPressed: onPause,
              color: AppColors.breakPrimary,
            ),
          ],
        TimerStatus.breakPaused => [
            _SecondaryButton(
              icon: Icons.stop_rounded,
              onPressed: onReset,
              tooltip: 'Reset',
            ),
            const SizedBox(width: 24),
            _PrimaryButton(
              label: 'Resume',
              onPressed: onResume,
              color: AppColors.breakPrimary,
            ),
          ],
        TimerStatus.rampUp => [
            _SecondaryButton(
              icon: Icons.skip_next_rounded,
              onPressed: onSkip,
              tooltip: 'Start focus now',
            ),
            const SizedBox(width: 24),
            _PrimaryButton(
              label: 'Pause',
              onPressed: onPause,
              color: AppColors.focusPrimary,
            ),
          ],
        TimerStatus.completed => [
            _PrimaryButton(label: 'Start Next', onPressed: onStart),
            const SizedBox(width: 24),
            _SecondaryButton(
              icon: Icons.stop_rounded,
              onPressed: onReset,
              tooltip: 'Reset',
            ),
          ],
      };
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.onPressed,
    this.color,
  });

  final String label;
  final VoidCallback onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onPressed,
        style: color != null
            ? FilledButton.styleFrom(backgroundColor: color)
            : null,
        child: Text(label),
      );
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) => IconButton.outlined(
        onPressed: onPressed,
        icon: Icon(icon),
        tooltip: tooltip,
        iconSize: 24,
      );
}
