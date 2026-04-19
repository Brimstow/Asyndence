import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:pulse/features/biometric/domain/entities/hrv_reading.dart';
import 'package:pulse/features/biometric/domain/logic/intensity_classifier.dart';
import 'package:pulse/features/biometric/domain/enums/intensity_level.dart';

/// Real-time HRV chart widget displaying RMSSD values over time.
///
/// Features:
/// - Rolling window of configurable data points (default 60)
/// - Intensity-based color coding (green/yellow/orange/red)
/// - Smooth curved lines with 60fps performance
/// - Touch interactions with tooltips
/// - Time-based x-axis labels
/// - RepaintBoundary for optimized rendering
class HrvChart extends StatelessWidget {
  const HrvChart({
    super.key,
    required this.readings,
    this.maxDataPoints = 60,
    this.height = 200,
  });

  final List<HrvReading> readings;
  final int maxDataPoints;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (readings.isEmpty) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text(
            'No HRV data available',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    // Take only the last N readings for performance
    final displayReadings = readings.length > maxDataPoints
        ? readings.sublist(readings.length - maxDataPoints)
        : readings;

    // Calculate average intensity for color coding
    final avgIntensity = _calculateAverageIntensity(displayReadings);
    final lineColor = _getColorForIntensity(avgIntensity);

    return RepaintBoundary(
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: LineChart(
            LineChartData(
              lineBarsData: [
                LineChartBarData(
                  spots: _convertToSpots(displayReadings),
                  isCurved: true,
                  color: lineColor,
                  barWidth: 2,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: lineColor.withOpacity(0.1),
                  ),
                ),
              ],
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        value.toInt().toString(),
                        style: const TextStyle(fontSize: 10),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: displayReadings.length / 4,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= displayReadings.length) {
                        return const SizedBox.shrink();
                      }
                      final reading = displayReadings[index];
                      final time = reading.timestamp;
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          '${time.hour}:${time.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(fontSize: 10),
                        ),
                      );
                    },
                  ),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 10,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Colors.grey.withOpacity(0.2),
                    strokeWidth: 1,
                  );
                },
              ),
              borderData: FlBorderData(
                show: true,
                border: Border.all(
                  color: Colors.grey.withOpacity(0.3),
                  width: 1,
                ),
              ),
              lineTouchData: LineTouchData(
                enabled: true,
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      final index = spot.x.toInt();
                      if (index < 0 || index >= displayReadings.length) {
                        return null;
                      }
                      final reading = displayReadings[index];
                      final time = reading.timestamp;
                      return LineTooltipItem(
                        'RMSSD: ${spot.y.toStringAsFixed(1)}ms\n'
                        '${time.hour}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}',
                        const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
              minY: 0,
              maxY: _calculateMaxY(displayReadings),
            ),
          ),
        ),
      ),
    );
  }

  /// Convert HRV readings to FlSpot data points.
  List<FlSpot> _convertToSpots(List<HrvReading> readings) {
    return List.generate(readings.length, (index) {
      final rmssd = readings[index].metrics.rmssd ?? 0.0;
      return FlSpot(index.toDouble(), rmssd);
    });
  }

  /// Calculate intensity level from readings using trend analysis.
  IntensityLevel _calculateAverageIntensity(List<HrvReading> readings) {
    if (readings.isEmpty) return IntensityLevel.stable;

    // Use the intensity classifier function from domain logic
    // classifyIntensity requires at least 3 valid readings with RMSSD and rrCount >= 30
    try {
      return classifyIntensity(readings);
    } catch (e) {
      // If classification fails (not enough valid data), default to stable
      return IntensityLevel.stable;
    }
  }

  /// Get color based on intensity level.
  Color _getColorForIntensity(IntensityLevel intensity) {
    switch (intensity) {
      case IntensityLevel.crashed:
        return const Color(0xFFE53935); // Red
      case IntensityLevel.declining:
        return const Color(0xFFFB8C00); // Orange
      case IntensityLevel.stable:
        return const Color(0xFF43A047); // Green
      case IntensityLevel.rising:
        return const Color(0xFF1E88E5); // Blue
    }
  }

  /// Calculate appropriate max Y value for chart scaling.
  double _calculateMaxY(List<HrvReading> readings) {
    if (readings.isEmpty) return 100;

    final maxRmssd = readings
        .map((r) => r.metrics.rmssd ?? 0.0)
        .reduce((a, b) => a > b ? a : b);

    // Round up to nearest 10 and add 20% padding
    return ((maxRmssd * 1.2) / 10).ceil() * 10;
  }
}

