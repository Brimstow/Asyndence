import 'package:flutter/material.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';

/// 2x2 grid of summary statistic cards for the analytics dashboard.
class SummaryCards extends StatelessWidget {
  const SummaryCards({
    super.key,
    required this.totalSessions,
    required this.avgFocusMinutes,
    required this.completionRate,
    required this.currentStreak,
  });

  final int totalSessions;
  final double avgFocusMinutes;
  final double completionRate;
  final int currentStreak;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          _StatCard(
            icon: Icons.timer_outlined,
            label: 'Total Sessions',
            value: '$totalSessions',
          ),
          _StatCard(
            icon: Icons.schedule_outlined,
            label: 'Avg Focus',
            value: _formatMinutes(avgFocusMinutes),
          ),
          _StatCard(
            icon: Icons.check_circle_outline,
            label: 'Completion',
            value: '${completionRate.toStringAsFixed(1)}%',
          ),
          _StatCard(
            icon: Icons.local_fire_department_outlined,
            label: 'Streak',
            value: '$currentStreak ${currentStreak == 1 ? 'day' : 'days'}',
          ),
        ],
      );

  String _formatMinutes(double minutes) {
    if (minutes >= 60) {
      final h = minutes ~/ 60;
      final m = (minutes % 60).round();
      return '${h}h ${m}m';
    }
    return '${minutes.round()}m';
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 160,
        child: Card(
          color: AppColors.surface,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: AppColors.onSurfaceDim),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: AppTypography.headline.copyWith(
                    color: AppColors.onBackground,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.onSurfaceDim,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
