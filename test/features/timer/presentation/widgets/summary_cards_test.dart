import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/timer/presentation/widgets/summary_cards.dart';

void main() {
  Widget buildWidget({
    int totalSessions = 42,
    double avgFocusMinutes = 75.5,
    double completionRate = 85.3,
    int currentStreak = 5,
  }) =>
      MaterialApp(
        home: Scaffold(
          body: SummaryCards(
            totalSessions: totalSessions,
            avgFocusMinutes: avgFocusMinutes,
            completionRate: completionRate,
            currentStreak: currentStreak,
          ),
        ),
      );

  group('SummaryCards', () {
    testWidgets('displays total sessions value', (tester) async {
      await tester.pumpWidget(buildWidget(totalSessions: 42));

      expect(find.text('42'), findsOneWidget);
      expect(find.text('Total Sessions'), findsOneWidget);
    });

    testWidgets('displays average focus formatted as hours when >= 60',
        (tester) async {
      await tester.pumpWidget(buildWidget(avgFocusMinutes: 90.0));

      expect(find.text('1h 30m'), findsOneWidget);
    });

    testWidgets('displays average focus formatted as minutes when < 60',
        (tester) async {
      await tester.pumpWidget(buildWidget(avgFocusMinutes: 45.0));

      expect(find.text('45m'), findsOneWidget);
    });

    testWidgets('displays completion rate with one decimal', (tester) async {
      await tester.pumpWidget(buildWidget(completionRate: 85.3));

      expect(find.text('85.3%'), findsOneWidget);
    });

    testWidgets('displays streak with singular "day" for 1', (tester) async {
      await tester.pumpWidget(buildWidget(currentStreak: 1));

      expect(find.text('1 day'), findsOneWidget);
    });

    testWidgets('displays streak with plural "days" for > 1', (tester) async {
      await tester.pumpWidget(buildWidget(currentStreak: 5));

      expect(find.text('5 days'), findsOneWidget);
    });
  });
}
