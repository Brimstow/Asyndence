import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asyndence/core/data/entitlement/local_entitlement_service.dart';
import 'package:asyndence/core/domain/entitlement/feature_flag.dart';
import 'package:asyndence/core/domain/entitlement/product_tier.dart';

void main() {
  group('LocalEntitlementService', () {
    late SharedPreferences prefs;
    late LocalEntitlementService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      service = LocalEntitlementService(prefs);
    });

    tearDown(() {
      service.dispose();
    });

    test('defaults to free tier', () {
      expect(service.currentTier, ProductTier.free);
    });

    test('restores persisted tier on construction', () async {
      SharedPreferences.setMockInitialValues({'product_tier': 'pro'});
      final restoredPrefs = await SharedPreferences.getInstance();
      final restoredService = LocalEntitlementService(restoredPrefs);

      expect(restoredService.currentTier, ProductTier.pro);
      restoredService.dispose();
    });

    test('setTier updates currentTier', () async {
      await service.setTier(ProductTier.pro);
      expect(service.currentTier, ProductTier.pro);
    });

    test('setTier persists to SharedPreferences', () async {
      await service.setTier(ProductTier.bio);
      expect(prefs.getString('product_tier'), 'bio');
    });

    test('setTier emits on tierChanges stream', () async {
      final tiers = <ProductTier>[];
      final sub = service.tierChanges.listen(tiers.add);

      await service.setTier(ProductTier.pro);
      await service.setTier(ProductTier.bio);

      // Allow stream events to propagate.
      await Future<void>.delayed(Duration.zero);

      expect(tiers, [ProductTier.pro, ProductTier.bio]);
      await sub.cancel();
    });

    test('setTier with same tier is a no-op', () async {
      final tiers = <ProductTier>[];
      final sub = service.tierChanges.listen(tiers.add);

      await service.setTier(ProductTier.free); // Same as default.
      await Future<void>.delayed(Duration.zero);

      expect(tiers, isEmpty);
      await sub.cancel();
    });

    test('hasAccess returns true for free features on free tier', () {
      expect(service.hasAccess(FeatureFlag.timer), isTrue);
      expect(service.hasAccess(FeatureFlag.settings), isTrue);
    });

    test('hasAccess returns false for pro features on free tier', () {
      expect(service.hasAccess(FeatureFlag.sessionHistory), isFalse);
      expect(service.hasAccess(FeatureFlag.analytics), isFalse);
    });

    test('hasAccess returns true for pro features after upgrade', () async {
      await service.setTier(ProductTier.pro);
      expect(service.hasAccess(FeatureFlag.sessionHistory), isTrue);
      expect(service.hasAccess(FeatureFlag.analytics), isTrue);
      expect(service.hasAccess(FeatureFlag.breathingExercises), isTrue);
    });

    test('hasAccess returns true for all features on bio tier', () async {
      await service.setTier(ProductTier.bio);
      for (final feature in FeatureFlag.values) {
        expect(
          service.hasAccess(feature),
          isTrue,
          reason: '${feature.name} should be accessible on bio tier',
        );
      }
    });

    test('handles invalid persisted value gracefully', () async {
      SharedPreferences.setMockInitialValues({'product_tier': 'invalid'});
      final badPrefs = await SharedPreferences.getInstance();
      final badService = LocalEntitlementService(badPrefs);

      expect(badService.currentTier, ProductTier.free);
      badService.dispose();
    });
  });
}
