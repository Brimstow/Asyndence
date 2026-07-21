import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:asyndence/core/domain/entitlement/feature_flag.dart';
import 'package:asyndence/core/domain/entitlement/product_tier.dart';
import 'package:asyndence/core/providers/entitlement_providers.dart';
import 'package:asyndence/core/theme/app_colors.dart';

/// Gating widget that conditionally renders [child] or an upgrade prompt.
///
/// Usage:
/// ```dart
/// TierGate(
///   feature: FeatureFlag.analytics,
///   child: AnalyticsPage(),
/// )
/// ```
class TierGate extends ConsumerWidget {
  const TierGate({
    super.key,
    required this.feature,
    required this.child,
  });

  final FeatureFlag feature;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasAccess = ref.watch(canAccessProvider(feature));

    if (hasAccess) return child;

    return _UpgradePrompt(
      feature: feature,
      requiredTier: feature.requiredTier,
    );
  }
}

class _UpgradePrompt extends StatelessWidget {
  const _UpgradePrompt({
    required this.feature,
    required this.requiredTier,
  });

  final FeatureFlag feature;
  final ProductTier requiredTier;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => context.go('/'),
          ),
          title: Text('${requiredTier.label} Feature'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 48,
                  color: AppColors.onSurfaceDim,
                ),
                const SizedBox(height: 16),
                Text(
                  '${requiredTier.label} Feature',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.onBackground,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Upgrade to ${requiredTier.label} to unlock ${feature.name}.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceDim,
                      ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    // Phase D5: navigate to purchase/upgrade flow
                  },
                  child: Text('Upgrade to ${requiredTier.label}'),
                ),
              ],
            ),
          ),
        ),
      );
}
