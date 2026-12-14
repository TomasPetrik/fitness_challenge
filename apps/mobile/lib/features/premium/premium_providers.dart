import 'package:fitness_challenge/features/premium/domain/catalog_filters.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/presentation/state/catalog_products_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:fitness_challenge/features/premium/catalog_providers.dart';
export 'package:fitness_challenge/features/premium/presentation/state/catalog_products_controller.dart';

/// After onboarding, open paywall only when offers are already known.
bool shouldOpenPostOnboardingPaywall(AsyncValue<List<CatalogProduct>> catalog) {
  return catalog.hasValue &&
      catalogHasPaywallOffers(catalog.requireValue);
}