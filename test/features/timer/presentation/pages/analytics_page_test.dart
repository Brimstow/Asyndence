import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/timer/application/timer_session_providers.dart';
import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';
import 'package:asyndence/features/timer/presentation/pages/analytics_page.dart';
import 'package:asyndence/features/timer/presentation/widgets/daily_focus_chart.dart';
import 'package:asyndence/features/timer/presentation/widgets/summary_cards.dart';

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
          home: AnalyticsPage(),
        ),
      );

  group('AnalyticsPage', () {
    testWidgets('shows Analytics title', (tester) async {
      await tester.pumpWidget(buildPage());
      await tester.pumpAndSettle();

      expect(find.text('Analytics'), findsOneWidget);
    });

    testWidgets('renders SummaryCards widget', (tester) async {
      await tester.pumpWidget(buildPage(sessions: [makeSession()]));
      await tester.pumpAndSettle();

      expect(find.byType(SummaryCards), findsOneWidget);
    });

    testWidgets('renders DailyFocusChart widget', (tester) async {
      await tester.pumpWidget(buildPage(sessions: [makeSession()]));
      await tester.pumpAndSettle();

      expect(find.byType(DailyFocusChart), findsOneWidget);
    });
  });
}
