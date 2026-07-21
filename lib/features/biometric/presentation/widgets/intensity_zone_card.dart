import 'package:flutter/material.dart';

import 'package:asyndence/features/biometric/domain/enums/intensity_level.dart';

/// Card displaying the current HRV intensity zone.
///
/// Shows a colored indicator with label and description based on
/// the classified [IntensityLevel] from recent HRV readings.
class IntensityZoneCard extends StatelessWidget {
  const IntensityZoneCard({super.key, required this.level});

  final IntensityLevel level;

  @override
  Widget build(BuildContext context) {
    final color = Color(level.colorValue);

    return Card(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_iconForLevel(level), color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    level.label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    level.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData _iconForLevel(IntensityLevel level) => switch (level) {
        IntensityLevel.crashed => Icons.warning_rounded,
        IntensityLevel.declining => Icons.trending_down_rounded,
        IntensityLevel.stable => Icons.horizontal_rule_rounded,
        IntensityLevel.rising => Icons.trending_up_rounded,
      };
}
