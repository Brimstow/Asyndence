import 'package:asyndence/core/domain/entitlement/feature_flag.dart';
import 'package:asyndence/core/domain/entitlement/product_tier.dart';

/// Abstract interface for checking the user's product tier.
///
/// Implementations:
/// - [LocalEntitlementService]: SharedPreferences-backed (offline, default)
/// - Future: InsForge-synced (reads tier from server after auth)
abstract interface class EntitlementService {
  ProductTier get currentTier;

  Stream<ProductTier> get tierChanges;

  bool hasAccess(FeatureFlag feature) =>
      currentTier.includes(feature.requiredTier);
}
