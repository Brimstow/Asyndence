import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:asyndence/core/data/entitlement/local_entitlement_service.dart';
import 'package:asyndence/core/domain/entitlement/entitlement_service.dart';
import 'package:asyndence/core/domain/entitlement/feature_flag.dart';
import 'package:asyndence/core/domain/entitlement/product_tier.dart';

/// The active entitlement service instance.
///
/// Override this in ProviderScope during app bootstrap (main.dart).
final entitlementServiceProvider = Provider<EntitlementService>(
  (ref) => throw UnimplementedError(
    'entitlementServiceProvider must be overridden in ProviderScope',
  ),
);

/// Current product tier (reactive).
final currentTierProvider = Provider<ProductTier>(
  (ref) => ref.watch(entitlementServiceProvider).currentTier,
);

/// Whether the user can access a specific feature.
final canAccessProvider = Provider.family<bool, FeatureFlag>(
  (ref, feature) {
    final tier = ref.watch(currentTierProvider);
    return tier.includes(feature.requiredTier);
  },
);

/// Stream of tier changes for reactive UI updates.
final tierChangesProvider = StreamProvider<ProductTier>(
  (ref) => ref.watch(entitlementServiceProvider).tierChanges,
);

/// Convenience: the [LocalEntitlementService] typed provider for setTier().
/// Only use when you need to call setTier (debug menu, purchase flow).
final localEntitlementServiceProvider = Provider<LocalEntitlementService>(
  (ref) {
    final service = ref.watch(entitlementServiceProvider);
    if (service is LocalEntitlementService) return service;
    throw StateError(
        'Expected LocalEntitlementService but got ${service.runtimeType}');
  },
);
