import 'package:flutter/material.dart';

import 'package:asyndence/features/biometric/domain/entities/biometric_session.dart';
import 'package:asyndence/features/biometric/domain/enums/intensity_level.dart';

/// Card displaying a single biometric session summary.
///
/// Shows start time, duration, reading count, HRV change %, and
/// intensity level badge.
class BiometricSessionCard extends StatelessWidget {
  const BiometricSessionCard({super.key, required this.session});

  final BiometricSession session;

  @override
  Widget build(BuildContext context) {
    final duration = session.duration;
    final durationText = duration.inMinutes >= 60
        ? '${duration.inHours}h ${duration.inMinutes % 60}m'
        : '${duration.inMinutes}m';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Date and time
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatDate(session.startTime),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.timer_outlined,
                        label: durationText,
                      ),
                      const SizedBox(width: 8),
                      _InfoChip(
                        icon: Icons.favorite_outline,
                        label: '${session.readingCount} readings',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // HRV change and intensity
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (session.hrvChangePercent != null)
                  Text(
                    '${session.hrvChangePercent! >= 0 ? '+' : ''}${session.hrvChangePercent!.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: session.hrvChangePercent! >= 0
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                const SizedBox(height: 4),
                if (session.intensityLevel != null)
                  _IntensityBadge(level: session.intensityLevel!),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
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
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${months[date.month - 1]} ${date.day}, $hour:$minute';
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey.shade600),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        ],
      );
}

class _IntensityBadge extends StatelessWidget {
  const _IntensityBadge({required this.level});
  final IntensityLevel level;

  @override
  Widget build(BuildContext context) {
    final color = Color(level.colorValue);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        level.label,
        style:
            TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}
