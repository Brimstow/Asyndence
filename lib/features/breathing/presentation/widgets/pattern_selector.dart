import 'package:flutter/material.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/features/breathing/domain/entities/breathing_pattern.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_pattern_type.dart';

/// Grid of available breathing patterns for selection.
///
/// Dumb widget: receives patterns and callbacks via constructor.
/// Shows a "Break default" badge on the pattern selected for automatic breaks.
class PatternSelector extends StatelessWidget {
  const PatternSelector({
    super.key,
    required this.patterns,
    required this.onSelect,
    required this.onSetBreakDefault,
    this.breakDefaultType,
  });

  final List<BreathingPattern> patterns;
  final ValueChanged<BreathingPattern> onSelect;
  final ValueChanged<BreathingPattern> onSetBreakDefault;

  /// The pattern type currently set as the automatic break default.
  final BreathingPatternType? breakDefaultType;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 16,
        runSpacing: 16,
        children: patterns
            .map((p) => _PatternCard(
                  pattern: p,
                  isBreakDefault: p.type == breakDefaultType,
                  onTap: () => onSelect(p),
                  onSetBreakDefault: () => onSetBreakDefault(p),
                ))
            .toList(),
      );
}

class _PatternCard extends StatelessWidget {
  const _PatternCard({
    required this.pattern,
    required this.isBreakDefault,
    required this.onTap,
    required this.onSetBreakDefault,
  });

  final BreathingPattern pattern;
  final bool isBreakDefault;
  final VoidCallback onTap;
  final VoidCallback onSetBreakDefault;

  @override
  Widget build(BuildContext context) {
    final timings = pattern.phases.map((p) => '${p.durationSeconds}').join('-');

    return SizedBox(
      width: 200,
      child: Card(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isBreakDefault
                ? AppColors.breakPrimary
                : AppColors.breakPrimary.withValues(alpha: 0.3),
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        pattern.name,
                        style: AppTypography.label.copyWith(
                          color: AppColors.breakPrimary,
                        ),
                      ),
                    ),
                    if (isBreakDefault)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.breakPrimary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'BREAK',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.breakPrimary,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                  ],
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
                const SizedBox(height: 8),
                // Set as break default button
                if (isBreakDefault)
                  Text(
                    'Default for breaks',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.breakPrimary,
                      fontSize: 10,
                    ),
                  )
                else
                  GestureDetector(
                    onTap: onSetBreakDefault,
                    child: Text(
                      'Set as break default',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.onSurfaceDim,
                        fontSize: 10,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.onSurfaceDim,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
