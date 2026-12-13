import 'dart:async';

import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/core/network/api_dio.dart';
import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/premium/data/catalog_api.dart';
import 'package:fitness_challenge/features/premium/data/catalog_product_store.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_filters.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

/// Loads `/api/v1/products` early so paywall opens without a spinner.
void prefetchCatalogProducts(Future<List<CatalogProduct>> load) {
  unawaited(
    load.catchError((Object _) {
      return const <CatalogProduct>[];
    }),
  );
}

/// After onboarding, open paywall only when offers are already known.
bool shouldOpenPostOnboardingPaywall(AsyncValue<List<CatalogProduct>> catalog) {
  return catalog.hasValue &&
      catalogHasPaywallOffers(catalog.requireValue);
}

final catalogProductStoreProvider = Provider<CatalogProductStore>((Ref ref) {
  return CatalogProductStore(getApplicationDocumentsDirectory);
});

final catalogApiProvider = Provider<CatalogApi>((Ref ref) {
  final SecureStore store = ref.watch(secureStoreProvider);
  final dio = createApiDio(
    baseUrl: AppConfig.current.apiBaseUrl,
    secureStore: store,
    packageInfo: PackageInfo.fromPlatform,
    onUpdateRequired: (_) {},
  );
  ref.onDispose(dio.close);
  return CatalogApi(dio: dio);
});

final catalogProductsProvider = FutureProvider<List<CatalogProduct>>((
  Ref ref,
) async {
  final CatalogProductStore cache = ref.watch(catalogProductStoreProvider);
  try {
    final List<CatalogProduct> live = await ref
        .watch(catalogApiProvider)
        .fetchProducts();
    if (live.isNotEmpty) {
      await cache.write(live);
    }
    return live;
  } on Object {
    final List<CatalogProduct> cached = await cache.read();
    if (cached.isNotEmpty) {
      return cached;
    }
    rethrow;
  }
});