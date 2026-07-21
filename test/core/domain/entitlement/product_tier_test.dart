import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/domain/entitlement/product_tier.dart';

void main() {
  group('ProductTier', () {
    test('has correct ordering: free < pro < bio', () {
      expect(ProductTier.free.index, lessThan(ProductTier.pro.index));
      expect(ProductTier.pro.index, lessThan(ProductTier.bio.index));
    });

    test('includes returns true for same tier', () {
      expect(ProductTier.free.includes(ProductTier.free), isTrue);
      expect(ProductTier.pro.includes(ProductTier.pro), isTrue);
      expect(ProductTier.bio.includes(ProductTier.bio), isTrue);
    });

    test('includes returns true for lower tiers', () {
      expect(ProductTier.pro.includes(ProductTier.free), isTrue);
      expect(ProductTier.bio.includes(ProductTier.free), isTrue);
      expect(ProductTier.bio.includes(ProductTier.pro), isTrue);
    });

    test('includes returns false for higher tiers', () {
      expect(ProductTier.free.includes(ProductTier.pro), isFalse);
      expect(ProductTier.free.includes(ProductTier.bio), isFalse);
      expect(ProductTier.pro.includes(ProductTier.bio), isFalse);
    });

    test('label returns display names', () {
      expect(ProductTier.free.label, 'Free');
      expect(ProductTier.pro.label, 'Pro');
      expect(ProductTier.bio.label, 'Bio');
    });
  });
}
