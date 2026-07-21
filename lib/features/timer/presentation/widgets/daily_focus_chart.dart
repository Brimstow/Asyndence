import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/features/timer/application/session_stats_providers.dart';

/// Bar chart showing daily focus minutes for the last 14 days.
class DailyFocusChart extends StatelessWidget {
  const DailyFocusChart({super.key, required this.data, this.height = 200});

  final List<DailyFocusData> data;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            'No data yet',
            style: AppTypography.caption.copyWith(
              color: AppColors.onSurfaceDim,
            ),
          ),
        ),
      );
    }

    final maxY =
        data.fold<int>(0, (max, d) => d.minutes > max ? d.minutes : max);
    final topY = maxY == 0 ? 60.0 : (maxY * 1.2).ceilToDouble();

    return RepaintBoundary(
      child: SizedBox(
        height: height,
        child: BarChart(
          BarChartData(
            maxY: topY,
            barGroups: _buildGroups(),
            titlesData: FlTitlesData(
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  getTitlesWidget: (value, meta) => Text(
                    '${value.toInt()}m',
                    style: AppTypography.caption
                        .copyWith(color: AppColors.onSurfaceDim),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index < 0 || index >= data.length) {
                      return const Text('');
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        _dayLabel(data[index].date),
                        style: AppTypography.caption.copyWith(
                            color: AppColors.onSurfaceDim, fontSize: 10),
                      ),
                    );
                  },
                ),
              ),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (value) => const FlLine(
                color: AppColors.surfaceVariant,
                strokeWidth: 0.5,
              ),
            ),
            borderData: FlBorderData(show: false),
            barTouchData: BarTouchData(
              enabled: true,
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  final d = data[group.x];
                  return BarTooltipItem(
                    '${d.minutes}m\n${d.sessionCount} sessions',
                    AppTypography.caption
                        .copyWith(color: AppColors.onBackground),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<BarChartGroupData> _buildGroups() => List.generate(
        data.length,
        (i) => BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: data[i].minutes.toDouble(),
              color: AppColors.focusPrimary,
              width: 12,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
          ],
        ),
      );

  String _dayLabel(DateTime date) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }
}
