import 'dart:async';

import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/core/network/api_dio.dart';
import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/premium/data/catalog_api.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Loads `/api/v1/products` early so paywall opens without a spinner.
void prefetchCatalogProducts(Future<List<CatalogProduct>> load) {
  unawaited(
    load.catchError((Object _) {
      return const <CatalogProduct>[];
    }),
  );
}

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
  return ref.watch(catalogApiProvider).fetchProducts();
});