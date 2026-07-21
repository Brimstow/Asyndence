import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/domain/entitlement/feature_flag.dart';
import 'package:asyndence/core/providers/entitlement_providers.dart';
import 'package:asyndence/features/timer/application/timer_session_providers.dart';
import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';
import 'package:asyndence/features/timer/presentation/widgets/free_tier_stats.dart';

void main() {
  final now = DateTime.now();
  final todaySession = TimerSession(
    id: 'today-1',
    startTime: now,
    endTime: now.add(const Duration(minutes: 90)),
    focusDurationSeconds: 5400,
    breakDurationSeconds: 1200,
    completedCycles: 3,
    outcome: SessionOutcome.completed,
    createdAt: now,
    updatedAt: now,
  );

  Widget buildWidget({
    List<TimerSession> sessions = const [],
    bool hasAnalytics = false,
  }) =>
      ProviderScope(
        overrides: [
          allTimerSessionsProvider
              .overrideWith((ref) => Future.value(sessions)),
          canAccessProvider(FeatureFlag.analytics)
              .overrideWithValue(hasAnalytics),
        ],
        child: const MaterialApp(
          home: Scaffold(body: FreeTierStats()),
        ),
      );

  group('FreeTierStats', () {
    testWidgets('displays today, week, and streak stats', (tester) async {
      await tester.pumpWidget(buildWidget(sessions: [todaySession]));
      await tester.pumpAndSettle();

      expect(find.textContaining('Today: 1'), findsOneWidget);
      expect(find.textContaining('Week: 1'), findsOneWidget);
      expect(find.textContaining('Streak:'), findsOneWidget);
    });

    testWidgets('shows upgrade nudge for free tier', (tester) async {
      await tester.pumpWidget(buildWidget(sessions: [], hasAnalytics: false));
      await tester.pumpAndSettle();

      expect(find.textContaining('See your full analytics'), findsOneWidget);
    });

    testWidgets('hides upgrade nudge for Pro tier', (tester) async {
      await tester.pumpWidget(buildWidget(sessions: [], hasAnalytics: true));
      await tester.pumpAndSettle();

      expect(find.textContaining('See your full analytics'), findsNothing);
    });

    testWidgets('shows zero counts when no sessions', (tester) async {
      await tester.pumpWidget(buildWidget(sessions: []));
      await tester.pumpAndSettle();

      expect(find.textContaining('Today: 0'), findsOneWidget);
    });
  });
}
