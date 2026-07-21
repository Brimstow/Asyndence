import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/domain/entitlement/feature_flag.dart';
import 'package:asyndence/core/domain/entitlement/product_tier.dart';

void main() {
  group('FeatureFlag', () {
    test('free-tier features are accessible with free tier', () {
      const freeFeatures = [
        FeatureFlag.timer,
        FeatureFlag.settings,
        FeatureFlag.systemTray,
        FeatureFlag.keyboardShortcuts,
        FeatureFlag.sessionCounter,
      ];

      for (final feature in freeFeatures) {
        expect(
          feature.isAccessibleWith(ProductTier.free),
          isTrue,
          reason: '${feature.name} should be accessible with free tier',
        );
      }
    });

    test('pro-tier features are not accessible with free tier', () {
      const proFeatures = [
        FeatureFlag.sessionHistory,
        FeatureFlag.analytics,
        FeatureFlag.streakTracking,
        FeatureFlag.dataExport,
        FeatureFlag.breathingExercises,
      ];

      for (final feature in proFeatures) {
        expect(
          feature.isAccessibleWith(ProductTier.free),
          isFalse,
          reason: '${feature.name} should NOT be accessible with free tier',
        );
      }
    });

    test('pro-tier features are accessible with pro tier', () {
      const proFeatures = [
        FeatureFlag.sessionHistory,
        FeatureFlag.analytics,
        FeatureFlag.streakTracking,
        FeatureFlag.dataExport,
        FeatureFlag.breathingExercises,
      ];

      for (final feature in proFeatures) {
        expect(
          feature.isAccessibleWith(ProductTier.pro),
          isTrue,
          reason: '${feature.name} should be accessible with pro tier',
        );
      }
    });

    test('bio-tier features are not accessible with pro tier', () {
      const bioFeatures = [
        FeatureFlag.bleWearable,
        FeatureFlag.liveHrv,
        FeatureFlag.biometricHistory,
        FeatureFlag.aiRecovery,
        FeatureFlag.adaptiveTiming,
        FeatureFlag.voiceGuidance,
      ];

      for (final feature in bioFeatures) {
        expect(
          feature.isAccessibleWith(ProductTier.pro),
          isFalse,
          reason: '${feature.name} should NOT be accessible with pro tier',
        );
      }
    });

    test('bio-tier features are accessible with bio tier', () {
      const bioFeatures = [
        FeatureFlag.bleWearable,
        FeatureFlag.liveHrv,
        FeatureFlag.biometricHistory,
        FeatureFlag.aiRecovery,
        FeatureFlag.adaptiveTiming,
        FeatureFlag.voiceGuidance,
      ];

      for (final feature in bioFeatures) {
        expect(
          feature.isAccessibleWith(ProductTier.bio),
          isTrue,
          reason: '${feature.name} should be accessible with bio tier',
        );
      }
    });

    test('bio tier includes all features', () {
      for (final feature in FeatureFlag.values) {
        expect(
          feature.isAccessibleWith(ProductTier.bio),
          isTrue,
          reason: '${feature.name} should be accessible with bio tier',
        );
      }
    });

    test('requiredTier maps correctly', () {
      expect(FeatureFlag.timer.requiredTier, ProductTier.free);
      expect(FeatureFlag.sessionHistory.requiredTier, ProductTier.pro);
      expect(FeatureFlag.bleWearable.requiredTier, ProductTier.bio);
    });
  });
}
