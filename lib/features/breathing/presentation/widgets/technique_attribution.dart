import 'package:flutter/material.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';

/// Displays technique attribution as a footnote-style text.
///
/// Collapsed by default with an expandable "About this technique" section.
/// No external links — attribution is informational only.
class TechniqueAttribution extends StatefulWidget {
  const TechniqueAttribution({
    super.key,
    required this.patternName,
    this.attribution,
  });

  final String patternName;
  final String? attribution;

  @override
  State<TechniqueAttribution> createState() => _TechniqueAttributionState();
}

class _TechniqueAttributionState extends State<TechniqueAttribution> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    if (widget.attribution == null || widget.attribution!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _expanded
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                size: 16,
                color: AppColors.onSurfaceDim,
              ),
              const SizedBox(width: 4),
              Text(
                'About this technique',
                style: AppTypography.caption.copyWith(
                  color: AppColors.onSurfaceDim,
                ),
              ),
            ],
          ),
        ),
        if (_expanded) ...[
          const SizedBox(height: 8),
          Text(
            widget.attribution!,
            style: AppTypography.caption.copyWith(
              color: AppColors.onSurfaceDim,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }
}
