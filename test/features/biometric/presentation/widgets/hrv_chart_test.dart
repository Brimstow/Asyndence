import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:pulse/features/biometric/domain/entities/hrv_reading.dart';
import 'package:pulse/features/biometric/domain/value_objects/hrv_metrics.dart';
import 'package:pulse/features/biometric/domain/enums/intensity_level.dart';
import 'package:pulse/features/biometric/presentation/widgets/hrv_chart.dart';

void main() {
  group('HrvChart', () {
    late List<HrvReading> mockReadings;
    final now = DateTime(2026, 5, 1, 10, 0, 0);

    setUp(() {
      mockReadings = [
        HrvReading(
          id: 'reading-1',
          timestamp: now,
          metrics: HrvMetrics(
            rmssd: 45.0,
            sdnn: 38.0,
            pnn50: 12.5,
            rrCount: 60, // Add rrCount for validity
            calculatedAt: now,
          ),
          deviceId: 'test-device',
          createdAt: now,
          updatedAt: now,
        ),
        HrvReading(
          id: 'reading-2',
          timestamp: now.add(const Duration(seconds: 5)),
          metrics: HrvMetrics(
            rmssd: 48.0,
            sdnn: 40.0,
            pnn50: 14.0,
            rrCount: 60,
            calculatedAt: now.add(const Duration(seconds: 5)),
          ),
          deviceId: 'test-device',
          createdAt: now.add(const Duration(seconds: 5)),
          updatedAt: now.add(const Duration(seconds: 5)),
        ),
        HrvReading(
          id: 'reading-3',
          timestamp: now.add(const Duration(seconds: 10)),
          metrics: HrvMetrics(
            rmssd: 42.0,
            sdnn: 36.0,
            pnn50: 11.0,
            rrCount: 60,
            calculatedAt: now.add(const Duration(seconds: 10)),
          ),
          deviceId: 'test-device',
          createdAt: now.add(const Duration(seconds: 10)),
          updatedAt: now.add(const Duration(seconds: 10)),
        ),
      ];
    });

    testWidgets('renders LineChart widget', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HrvChart(readings: mockReadings)),
        ),
      );

      expect(find.byType(LineChart), findsOneWidget);
    });

    testWidgets('displays correct number of data points', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HrvChart(readings: mockReadings)),
        ),
      );

      await tester.pumpAndSettle();

      final chartWidget = tester.widget<LineChart>(find.byType(LineChart));
      final spots = chartWidget.data.lineBarsData.first.spots;

      expect(spots.length, equals(3));
    });

    testWidgets('converts HRV readings to FlSpot correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HrvChart(readings: mockReadings)),
        ),
      );

      await tester.pumpAndSettle();

      final chartWidget = tester.widget<LineChart>(find.byType(LineChart));
      final spots = chartWidget.data.lineBarsData.first.spots;

      // First point
      expect(spots[0].y, equals(45.0));
      // Second point
      expect(spots[1].y, equals(48.0));
      // Third point
      expect(spots[2].y, equals(42.0));
    });

    testWidgets('handles empty readings list', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HrvChart(readings: const [])),
        ),
      );

      await tester.pumpAndSettle();

      // Should show empty state or placeholder
      expect(find.text('No HRV data available'), findsOneWidget);
    });

    testWidgets('applies intensity-based coloring', (tester) async {
      // Test that the chart applies color based on intensity classification
      // With valid readings, it should use one of the intensity colors
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HrvChart(readings: mockReadings)),
        ),
      );

      await tester.pumpAndSettle();

      final chartWidget = tester.widget<LineChart>(find.byType(LineChart));
      final lineColor = chartWidget.data.lineBarsData.first.color;

      // Should use one of the intensity level colors (not null)
      expect(lineColor, isNotNull);

      // Verify it's one of the defined intensity colors
      final validColors = [
        const Color(0xFFE53935), // Crashed - Red
        const Color(0xFFFB8C00), // Declining - Orange
        const Color(0xFF43A047), // Stable - Green
        const Color(0xFF1E88E5), // Rising - Blue
      ];

      expect(validColors.contains(lineColor), isTrue);
    });

    testWidgets('limits data points to maxDataPoints', (tester) async {
      // Create 100 readings
      final manyReadings = List.generate(100, (i) {
        final timestamp = now.add(Duration(seconds: i * 5));
        return HrvReading(
          id: 'reading-$i',
          timestamp: timestamp,
          metrics: HrvMetrics(
            rmssd: 40.0 + i % 20,
            sdnn: 35.0 + i % 15,
            pnn50: 10.0 + i % 10,
            rrCount: 60, // Add rrCount for validity
            calculatedAt: timestamp,
          ),
          deviceId: 'test-device',
          createdAt: timestamp,
          updatedAt: timestamp,
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HrvChart(readings: manyReadings, maxDataPoints: 60),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final chartWidget = tester.widget<LineChart>(find.byType(LineChart));
      final spots = chartWidget.data.lineBarsData.first.spots;

      // Should only show last 60 points
      expect(spots.length, equals(60));
    });

    testWidgets('wraps chart in RepaintBoundary for performance', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HrvChart(readings: mockReadings)),
        ),
      );

      // Should find at least one RepaintBoundary (Flutter may add more)
      expect(find.byType(RepaintBoundary), findsWidgets);
    });

    testWidgets('disables dots for better performance', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HrvChart(readings: mockReadings)),
        ),
      );

      await tester.pumpAndSettle();

      final chartWidget = tester.widget<LineChart>(find.byType(LineChart));
      final dotData = chartWidget.data.lineBarsData.first.dotData;

      expect(dotData.show, isFalse);
    });

    testWidgets('uses curved line for smooth visualization', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HrvChart(readings: mockReadings)),
        ),
      );

      await tester.pumpAndSettle();

      final chartWidget = tester.widget<LineChart>(find.byType(LineChart));
      final isCurved = chartWidget.data.lineBarsData.first.isCurved;

      expect(isCurved, isTrue);
    });

    testWidgets('displays time labels on x-axis', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HrvChart(readings: mockReadings)),
        ),
      );

      await tester.pumpAndSettle();

      final chartWidget = tester.widget<LineChart>(find.byType(LineChart));
      final bottomTitles = chartWidget.data.titlesData.bottomTitles;

      expect(bottomTitles.sideTitles.showTitles, isTrue);
    });

    testWidgets('displays RMSSD values on y-axis', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HrvChart(readings: mockReadings)),
        ),
      );

      await tester.pumpAndSettle();

      final chartWidget = tester.widget<LineChart>(find.byType(LineChart));
      final leftTitles = chartWidget.data.titlesData.leftTitles;

      expect(leftTitles.sideTitles.showTitles, isTrue);
    });

    testWidgets('shows grid lines for better readability', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HrvChart(readings: mockReadings)),
        ),
      );

      await tester.pumpAndSettle();

      final chartWidget = tester.widget<LineChart>(find.byType(LineChart));
      final gridData = chartWidget.data.gridData;

      expect(gridData.show, isTrue);
    });

    testWidgets('enables touch interactions', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HrvChart(readings: mockReadings)),
        ),
      );

      await tester.pumpAndSettle();

      final chartWidget = tester.widget<LineChart>(find.byType(LineChart));
      final touchData = chartWidget.data.lineTouchData;

      expect(touchData.enabled, isTrue);
    });

    testWidgets('shows tooltip on touch', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HrvChart(readings: mockReadings)),
        ),
      );

      await tester.pumpAndSettle();

      final chartWidget = tester.widget<LineChart>(find.byType(LineChart));
      final tooltipData = chartWidget.data.lineTouchData.touchTooltipData;

      expect(tooltipData, isNotNull);
    });
  });
}

