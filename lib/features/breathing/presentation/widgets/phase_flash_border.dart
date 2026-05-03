import 'package:flutter/material.dart';

import 'package:pulse/core/theme/app_colors.dart';
import 'package:pulse/features/breathing/domain/enums/breathing_status.dart';

/// Subtle border glow that flashes on phase transitions.
///
/// Uses [TweenAnimationBuilder] with a [BoxDecoration] glow effect.
/// Respects the [enabled] flag (mapped to visualCuesEnabled setting).
class PhaseFlashBorder extends StatelessWidget {
  const PhaseFlashBorder({
    super.key,
    required this.status,
    required this.enabled,
    required this.child,
  });

  final BreathingStatus status;
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    final color = _colorForStatus(status);

    return TweenAnimationBuilder<double>(
      key: ValueKey(status),
      tween: Tween(begin: 0.8, end: 0.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: value > 0.01
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: value * 0.4),
                      blurRadius: 20 * value,
                      spreadRadius: 5 * value,
                    ),
                  ]
                : null,
          ),
          child: child,
        );
      },
      child: child,
    );
  }

  Color _colorForStatus(BreathingStatus status) => switch (status) {
        BreathingStatus.inhaling => AppColors.breathingInhale,
        BreathingStatus.holdingFull ||
        BreathingStatus.holdingEmpty =>
          AppColors.breathingHold,
        BreathingStatus.exhaling => AppColors.breathingExhale,
        _ => AppColors.breakPrimary,
      };
}
