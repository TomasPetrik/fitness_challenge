import 'dart:io';

import 'package:fitness_challenge/features/premium/data/store_billing.dart';
import 'package:fitness_challenge/features/premium/data/store_purchase_service.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

const Duration _loadTimeout = Duration(seconds: 15);

/// App Store / Google Play products keyed by catalog product id.
///
/// A product missing from the map has no store price and must not be sold.
/// The app listens from its start, so the paywall opens with prices ready. A
/// catalog refresh asks the store again and keeps the last prices meanwhile.
final storePricesProvider =
    FutureProvider<Map<String, ProductDetails>>(
      (Ref ref) async {
        final List<CatalogProduct> products =
            ref.watch(catalogProductsProvider).value ??
            const <CatalogProduct>[];
        if (!ref.watch(storePurchaseServiceProvider).supportsStorePurchase) {
          return const <String, ProductDetails>{};
        }
        return loadStorePrices(
          billing: ref.watch(storeBillingProvider),
          products: products,
          android: Platform.isAndroid,
        ).timeout(_loadTimeout);
      },
      // The paywall asks again when it opens or an unavailable offer is tapped.
      retry: (_, _) => null,
    );

/// Asks the store for every catalog product in one query.
Future<Map<String, ProductDetails>> loadStorePrices({
  required StoreBilling billing,
  required List<CatalogProduct> products,
  required bool android,
}) async {
  final Map<String, String> storeIds = <String, String>{
    for (final CatalogProduct product in products)
      product.id: ?product.storeProductId(android: android),
  };
  if (storeIds.isEmpty || !await billing.isAvailable()) {
    return const <String, ProductDetails>{};
  }
  final Map<String, ProductDetails> found = await billing.queryDetails(
    storeIds.values.toSet(),
  );
  return <String, ProductDetails>{
    for (final MapEntry<String, String> entry in storeIds.entries)
      if (found[entry.value] case final ProductDetails details
          when details.price.trim().isNotEmpty)
        entry.key: details,
  };
}
