import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/features/timer/application/session_stats_providers.dart';
import 'package:asyndence/features/timer/presentation/widgets/daily_focus_chart.dart';
import 'package:asyndence/features/timer/presentation/widgets/summary_cards.dart';

/// Analytics dashboard page (Pro-gated via TierGate in router).
class AnalyticsPage extends ConsumerWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(totalSessionsProvider);
    final avgFocus = ref.watch(averageFocusMinutesProvider);
    final completion = ref.watch(completionRateProvider);
    final streak = ref.watch(currentStreakProvider);
    final dailyData = ref.watch(dailyFocusMinutesProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Analytics'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SummaryCards(
              totalSessions: total,
              avgFocusMinutes: avgFocus,
              completionRate: completion,
              currentStreak: streak,
            ),
            const SizedBox(height: 24),
            Text(
              'Daily Focus (last 14 days)',
              style: AppTypography.label.copyWith(
                color: AppColors.onSurfaceDim,
              ),
            ),
            const SizedBox(height: 12),
            DailyFocusChart(data: dailyData),
          ],
        ),
      ),
    );
  }
}
