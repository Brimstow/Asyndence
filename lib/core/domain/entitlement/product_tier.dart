/// Product tiers for Asyndence monetization.
///
/// Hierarchy: bio includes pro includes free.
/// Checking [includes] ensures higher tiers unlock lower-tier features.
enum ProductTier {
  free,
  pro,
  bio;

  /// Returns true if this tier includes access to [required].
  ///
  /// bio.includes(pro) == true
  /// pro.includes(free) == true
  /// free.includes(pro) == false
  bool includes(ProductTier required) => index >= required.index;

  String get label => switch (this) {
        ProductTier.free => 'Free',
        ProductTier.pro => 'Pro',
        ProductTier.bio => 'Bio',
      };
}
