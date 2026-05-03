import 'package:flutter/material.dart';

import 'package:pulse/core/theme/app_colors.dart';
import 'package:pulse/core/theme/app_typography.dart';
import 'package:pulse/features/breathing/domain/entities/breathing_pattern.dart';

/// Grid of available breathing patterns for selection.
///
/// Dumb widget: receives patterns and selection callback via constructor.
class PatternSelector extends StatelessWidget {
  const PatternSelector({
    super.key,
    required this.patterns,
    required this.onSelect,
  });

  final List<BreathingPattern> patterns;
  final ValueChanged<BreathingPattern> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: patterns
          .map((p) => _PatternCard(
                pattern: p,
                onTap: () => onSelect(p),
              ))
          .toList(),
    );
  }
}

class _PatternCard extends StatelessWidget {
  const _PatternCard({
    required this.pattern,
    required this.onTap,
  });

  final BreathingPattern pattern;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final timings = pattern.phases.map((p) => '${p.durationSeconds}').join('-');

    return SizedBox(
      width: 200,
      child: Card(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side:
              BorderSide(color: AppColors.breakPrimary.withValues(alpha: 0.3)),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pattern.name,
                  style: AppTypography.label.copyWith(
                    color: AppColors.breakPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  timings,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.onSurfaceDim,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  pattern.description ?? '',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.onSurface,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (pattern.attribution != null &&
                    pattern.attribution!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    pattern.attribution!,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.onSurfaceDim,
                      fontSize: 10,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
