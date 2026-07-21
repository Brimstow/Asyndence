import 'package:asyndence/core/domain/entitlement/product_tier.dart';

/// All gated features mapped to the minimum tier required.
enum FeatureFlag {
  // Free tier
  timer(ProductTier.free),
  settings(ProductTier.free),
  systemTray(ProductTier.free),
  keyboardShortcuts(ProductTier.free),
  sessionCounter(ProductTier.free),
  basicStats(ProductTier.free),

  // Pro tier
  sessionHistory(ProductTier.pro),
  analytics(ProductTier.pro),
  streakTracking(ProductTier.pro),
  dataExport(ProductTier.pro),
  breathingExercises(ProductTier.pro),

  // Bio tier
  bleWearable(ProductTier.bio),
  liveHrv(ProductTier.bio),
  biometricHistory(ProductTier.bio),
  aiRecovery(ProductTier.bio),
  adaptiveTiming(ProductTier.bio),
  voiceGuidance(ProductTier.bio);

  const FeatureFlag(this.requiredTier);

  final ProductTier requiredTier;

  /// Whether [tier] grants access to this feature.
  bool isAccessibleWith(ProductTier tier) => tier.includes(requiredTier);
}
