import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:asyndence/features/biometric/application/biometric_providers.dart';
import 'package:asyndence/features/biometric/domain/entities/hrv_reading.dart';

/// Widget displaying live HRV metrics from connected biometric device.
///
/// Shows real-time updates of:
/// - Heart Rate (BPM)
/// - RMSSD (HRV time-domain metric)
/// - SDNN (HRV time-domain metric)
/// - pNN50 (HRV time-domain metric)
class LiveHrvDisplay extends ConsumerWidget {
  const LiveHrvDisplay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hrvStream = ref.watch(liveHrvReadingsProvider);

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.favorite, color: Colors.red.shade400, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Live HRV Metrics',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Metrics display
            hrvStream.when(
              data: (reading) => _MetricsGrid(reading: reading),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Waiting for data...'),
                    ],
                  ),
                ),
              ),
              error: (error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: Colors.red.shade400,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error: ${error.toString()}',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grid layout displaying HRV metrics
class _MetricsGrid extends StatelessWidget {
  final HrvReading reading;

  const _MetricsGrid({required this.reading});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: _DataSourceBadge(reading: reading),
          ),
          const SizedBox(height: 12),

          // Primary metric: Heart Rate
          _PrimaryMetricCard(
            label: 'Heart Rate',
            value: reading.metrics.meanHr?.toStringAsFixed(0) ?? '--',
            unit: 'BPM',
            icon: Icons.favorite,
            color: Colors.red,
          ),
          const SizedBox(height: 16),

          // Secondary metrics grid
          Row(
            children: [
              Expanded(
                child: _SecondaryMetricCard(
                  label: 'RMSSD',
                  value: reading.metrics.rmssd?.toStringAsFixed(1) ?? '--',
                  unit: 'ms',
                  tooltip: 'Root Mean Square of Successive Differences',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SecondaryMetricCard(
                  label: 'SDNN',
                  value: reading.metrics.sdnn?.toStringAsFixed(1) ?? '--',
                  unit: 'ms',
                  tooltip: 'Standard Deviation of NN intervals',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _SecondaryMetricCard(
                  label: 'pNN50',
                  value: reading.metrics.pnn50?.toStringAsFixed(1) ?? '--',
                  unit: '%',
                  tooltip:
                      'Percentage of successive RR intervals differing by >50ms',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SecondaryMetricCard(
                  label: 'RR Count',
                  value: reading.metrics.rrCount?.toString() ?? '--',
                  unit: '',
                  tooltip: 'Number of RR intervals in calculation',
                ),
              ),
            ],
          ),

          // Timestamp
          const SizedBox(height: 12),
          Text(
            'Updated: ${_formatTimestamp(reading.timestamp)}',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      );

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inSeconds < 60) {
      return '${diff.inSeconds}s ago';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else {
      return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }
}

class _DataSourceBadge extends StatelessWidget {
  final HrvReading reading;

  const _DataSourceBadge({required this.reading});

  @override
  Widget build(BuildContext context) {
    final isMock = reading.isMockData;
    final color = isMock ? Colors.amber.shade700 : Colors.green.shade700;
    final label =
        isMock ? 'Mock data' : 'Real data: ${reading.dataSource.label}';

    return Chip(
      visualDensity: VisualDensity.compact,
      avatar: Icon(
        isMock ? Icons.science_outlined : Icons.verified_outlined,
        color: color,
        size: 16,
      ),
      label: Text(label),
      backgroundColor: color.withValues(alpha: 0.12),
      side: BorderSide(color: color),
    );
  }
}

/// Large card for primary metric (Heart Rate)
class _PrimaryMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;

  const _PrimaryMetricCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      unit,
                      style:
                          TextStyle(fontSize: 16, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
}

/// Small card for secondary metrics
class _SecondaryMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final String tooltip;

  const _SecondaryMetricCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (unit.isNotEmpty) ...[
                    const SizedBox(width: 2),
                    Text(
                      unit,
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      );
}
