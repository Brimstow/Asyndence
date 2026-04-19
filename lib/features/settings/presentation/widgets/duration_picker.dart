import 'package:flutter/material.dart';

import 'package:pulse/core/constants/timer_defaults.dart';
import 'package:pulse/core/theme/app_colors.dart';
import 'package:pulse/core/theme/app_typography.dart';

/// Slider-based duration picker constrained to [TimerDefaults] bounds.
///
/// Dumb widget — value and callback passed via constructor.
class DurationPicker extends StatelessWidget {
  const DurationPicker({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.label.copyWith(color: AppColors.onSurface),
          ),
          Text(
            '$value min',
            style: AppTypography.body.copyWith(
              color: AppColors.onBackground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Slider(
        value: value.toDouble(),
        min: TimerDefaults.minDurationMinutes.toDouble(),
        max: TimerDefaults.maxDurationMinutes.toDouble(),
        divisions:
            TimerDefaults.maxDurationMinutes - TimerDefaults.minDurationMinutes,
        onChanged: (v) => onChanged(v.round()),
      ),
    ],
  );
}
