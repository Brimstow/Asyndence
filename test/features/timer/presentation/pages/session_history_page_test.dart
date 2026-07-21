import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/timer/application/timer_session_providers.dart';
import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';
import 'package:asyndence/features/timer/presentation/pages/session_history_page.dart';
import 'package:asyndence/features/timer/presentation/widgets/session_card.dart';

void main() {
  final now = DateTime.now();

  TimerSession makeSession({String id = 's1'}) => TimerSession(
        id: id,
        startTime: now,
        endTime: now.add(const Duration(minutes: 90)),
        focusDurationSeconds: 5400,
        breakDurationSeconds: 1200,
        completedCycles: 3,
        outcome: SessionOutcome.completed,
        createdAt: now,
        updatedAt: now,
      );

  Widget buildPage({List<TimerSession> sessions = const []}) => ProviderScope(
        overrides: [
          allTimerSessionsProvider
              .overrideWith((ref) => Future.value(sessions)),
        ],
        child: const MaterialApp(
          home: SessionHistoryPage(),
        ),
      );

  group('SessionHistoryPage', () {
    testWidgets('shows empty state when no sessions', (tester) async {
      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();

      expect(find.textContaining('No sessions recorded'), findsOneWidget);
    });

    testWidgets('displays SessionCard for each session', (tester) async {
      await tester.pumpWidget(buildPage(sessions: [
        makeSession(id: 's1'),
        makeSession(id: 's2'),
      ]));
      await tester.pumpAndSettle();

      expect(find.byType(SessionCard), findsNWidgets(2));
    });

    testWidgets('renders date filter chips', (tester) async {
      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();

      expect(find.text('All time'), findsOneWidget);
      expect(find.text('This week'), findsOneWidget);
      expect(find.text('This month'), findsOneWidget);
    });

    testWidgets('shows Session History title in app bar', (tester) async {
      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();

      expect(find.text('Session History'), findsOneWidget);
    });
  });
}
