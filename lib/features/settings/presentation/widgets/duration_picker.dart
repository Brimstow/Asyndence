import 'package:flutter/material.dart';

import 'package:asyndence/core/constants/timer_defaults.dart';
import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';

/// Slider-based duration picker constrained to [TimerDefaults] bounds.
///
/// Dumb widget — value and callback passed via constructor.
class DurationPicker extends StatelessWidget {
  const DurationPicker({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = TimerDefaults.minDurationMinutes,
    this.defaultValue,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  /// Minimum value for the slider. Defaults to [TimerDefaults.minDurationMinutes].
  final int min;

  /// App preset default. When provided and [value] differs, a reset button is shown.
  final int? defaultValue;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  label,
                  style:
                      AppTypography.label.copyWith(color: AppColors.onSurface),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$value min',
                    style: AppTypography.body.copyWith(
                      color: AppColors.onBackground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (defaultValue != null && value != defaultValue) ...[
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => onChanged(defaultValue!),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: AppColors.focusPrimary,
                      ),
                      child: Text(
                        'Reset ($defaultValue)',
                        style: AppTypography.caption,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Slider(
            value: value.toDouble().clamp(
                min.toDouble(), TimerDefaults.maxDurationMinutes.toDouble()),
            min: min.toDouble(),
            max: TimerDefaults.maxDurationMinutes.toDouble(),
            divisions: TimerDefaults.maxDurationMinutes - min,
            onChanged: (v) => onChanged(v.round()),
          ),
        ],
      );
}
