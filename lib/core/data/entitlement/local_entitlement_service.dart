import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:asyndence/core/domain/entitlement/entitlement_service.dart';
import 'package:asyndence/core/domain/entitlement/feature_flag.dart';
import 'package:asyndence/core/domain/entitlement/product_tier.dart';

/// SharedPreferences-backed entitlement service.
///
/// Defaults to [ProductTier.free]. Tier can be changed via [setTier]
/// (used by debug menu during development, and by purchase flow later).
class LocalEntitlementService implements EntitlementService {
  LocalEntitlementService(this._prefs) {
    final stored = _prefs.getString(_key);
    _tier = ProductTier.values.firstWhere(
      (t) => t.name == stored,
      orElse: () => ProductTier.free,
    );
  }

  static const _key = 'product_tier';

  final SharedPreferences _prefs;
  final _controller = StreamController<ProductTier>.broadcast();
  ProductTier _tier = ProductTier.free;

  @override
  ProductTier get currentTier => _tier;

  @override
  Stream<ProductTier> get tierChanges => _controller.stream;

  @override
  bool hasAccess(FeatureFlag feature) => _tier.includes(feature.requiredTier);

  Future<void> setTier(ProductTier tier) async {
    if (_tier == tier) return;
    _tier = tier;
    await _prefs.setString(_key, tier.name);
    _controller.add(tier);
  }

  void dispose() {
    _controller.close();
  }
}
