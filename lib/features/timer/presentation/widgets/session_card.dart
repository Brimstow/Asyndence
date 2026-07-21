import 'package:flutter/material.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';

/// Displays a single timer session as a card.
///
/// Dumb widget — receives all data via constructor, no state management.
class SessionCard extends StatelessWidget {
  const SessionCard({super.key, required this.session});

  final TimerSession session;

  @override
  Widget build(BuildContext context) {
    final dateStr = _formatDate(session.startTime);
    final durationStr = _formatDuration(session.duration);
    final outcomeColor = switch (session.outcome) {
      SessionOutcome.completed => AppColors.breakPrimary,
      SessionOutcome.abandoned => AppColors.focusPrimary,
      SessionOutcome.inProgress => AppColors.onSurfaceDim,
    };

    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateStr,
                    style: AppTypography.label.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$durationStr  \u2022  ${session.completedCycles} ${session.completedCycles == 1 ? 'cycle' : 'cycles'}',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.onSurfaceDim,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Focus: ${session.focusDurationSeconds ~/ 60}m  \u2022  Break: ${session.breakDurationSeconds ~/ 60}m',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.onSurfaceDim,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: outcomeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                session.outcome.name,
                style: AppTypography.caption.copyWith(color: outcomeColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year} at $hour:$minute';
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }
}
