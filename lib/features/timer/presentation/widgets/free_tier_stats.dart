import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:asyndence/core/domain/entitlement/feature_flag.dart';
import 'package:asyndence/core/providers/entitlement_providers.dart';
import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/features/timer/application/session_stats_providers.dart';

/// Compact session stats shown on the timer page for ALL tiers.
///
/// Displays today's count, this week's count, and current streak.
/// For free-tier users, shows a subtle upgrade nudge below.
class FreeTierStats extends ConsumerWidget {
  const FreeTierStats({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(sessionsTodayProvider);
    final week = ref.watch(sessionsThisWeekProvider);
    final streak = ref.watch(currentStreakProvider);
    final hasAnalytics = ref.watch(canAccessProvider(FeatureFlag.analytics));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Today: $today  |  Week: $week  |  Streak: $streak ${streak == 1 ? 'day' : 'days'}',
          style: AppTypography.caption.copyWith(
            color: AppColors.onSurfaceDim,
          ),
        ),
        if (!hasAnalytics) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.go('/analytics'),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'See your full analytics \u2192',
              style: AppTypography.caption.copyWith(
                color: AppColors.focusPrimary.withValues(alpha: 0.8),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
