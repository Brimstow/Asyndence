import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';
import 'package:asyndence/features/timer/presentation/widgets/session_card.dart';

void main() {
  final now = DateTime(2025, 5, 1, 14, 30);

  TimerSession makeSession({
    SessionOutcome outcome = SessionOutcome.completed,
    int cycles = 3,
    Duration duration = const Duration(minutes: 90),
  }) =>
      TimerSession(
        id: 'card-test',
        startTime: now,
        endTime: now.add(duration),
        focusDurationSeconds: 5400,
        breakDurationSeconds: 1200,
        completedCycles: cycles,
        outcome: outcome,
        createdAt: now,
        updatedAt: now,
      );

  Widget buildCard(TimerSession session) => MaterialApp(
        home: Scaffold(body: SessionCard(session: session)),
      );

  group('SessionCard', () {
    testWidgets('displays formatted date', (tester) async {
      await tester.pumpWidget(buildCard(makeSession()));

      expect(find.textContaining('May 1, 2025'), findsOneWidget);
      expect(find.textContaining('14:30'), findsOneWidget);
    });

    testWidgets('displays cycle count', (tester) async {
      await tester.pumpWidget(buildCard(makeSession(cycles: 5)));

      expect(find.textContaining('5 cycles'), findsOneWidget);
    });

    testWidgets('uses singular "cycle" for 1', (tester) async {
      await tester.pumpWidget(buildCard(makeSession(cycles: 1)));

      expect(find.textContaining('1 cycle'), findsOneWidget);
    });

    testWidgets('displays outcome badge text', (tester) async {
      await tester.pumpWidget(
          buildCard(makeSession(outcome: SessionOutcome.abandoned)));

      expect(find.text('abandoned'), findsOneWidget);
    });

    testWidgets('displays focus and break durations', (tester) async {
      await tester.pumpWidget(buildCard(makeSession()));

      expect(find.textContaining('Focus: 90m'), findsOneWidget);
      expect(find.textContaining('Break: 20m'), findsOneWidget);
    });
  });
}
