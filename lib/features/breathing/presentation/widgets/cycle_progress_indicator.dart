import 'package:flutter/material.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';

/// Displays current cycle progress: "Cycle 2 of 4" with dot indicators.
class CycleProgressIndicator extends StatelessWidget {
  const CycleProgressIndicator({
    super.key,
    required this.currentCycle,
    required this.totalCycles,
    this.labelPrefix = 'Cycle',
  });

  final int currentCycle;
  final int totalCycles;

  /// Label prefix (e.g. "Cycle" or "Round" for WHM).
  final String labelPrefix;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$labelPrefix $currentCycle of $totalCycles',
            style: AppTypography.label.copyWith(
              color: AppColors.onSurfaceDim,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(totalCycles, (i) {
              final isCompleted = i < currentCycle;
              final isCurrent = i == currentCycle - 1;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Container(
                  width: isCurrent ? 10 : 8,
                  height: isCurrent ? 10 : 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted
                        ? AppColors.breakPrimary
                        : AppColors.surfaceVariant,
                    border: isCurrent
                        ? Border.all(
                            color: AppColors.breakPrimary,
                            width: 2,
                          )
                        : null,
                  ),
                ),
              );
            }),
          ),
        ],
      );
}
