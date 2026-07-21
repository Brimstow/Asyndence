import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/timer/application/session_stats_providers.dart';
import 'package:asyndence/features/timer/presentation/widgets/daily_focus_chart.dart';

void main() {
  List<DailyFocusData> makeData(int count) => List.generate(
        count,
        (i) => DailyFocusData(
          date:
              DateTime.utc(2025, 5, 1).subtract(Duration(days: count - 1 - i)),
          minutes: (i + 1) * 15,
          sessionCount: i + 1,
        ),
      );

  Widget buildChart({List<DailyFocusData>? data, double height = 200}) =>
      MaterialApp(
        home: Scaffold(
          body: DailyFocusChart(
            data: data ?? makeData(14),
            height: height,
          ),
        ),
      );

  group('DailyFocusChart', () {
    testWidgets('shows "No data yet" when data is empty', (tester) async {
      await tester.pumpWidget(buildChart(data: []));

      expect(find.text('No data yet'), findsOneWidget);
      expect(find.byType(BarChart), findsNothing);
    });

    testWidgets('renders BarChart when data is provided', (tester) async {
      await tester.pumpWidget(buildChart());

      expect(find.byType(BarChart), findsOneWidget);
    });

    testWidgets('wraps chart in RepaintBoundary for performance',
        (tester) async {
      await tester.pumpWidget(buildChart());

      expect(find.byType(RepaintBoundary), findsWidgets);
    });
  });
}
