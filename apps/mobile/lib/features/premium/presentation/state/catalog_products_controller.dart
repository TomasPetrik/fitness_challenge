import 'package:fitness_challenge/features/premium/catalog_providers.dart';
import 'package:fitness_challenge/features/premium/data/catalog_sync_meta_store.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_refresh_policy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final catalogProductsProvider =
    AsyncNotifierProvider<CatalogProductsController, List<CatalogProduct>>(
      CatalogProductsController.new,
    );

class CatalogProductsController extends AsyncNotifier<List<CatalogProduct>> {
  int _configCatalogEpoch = 0;

  @override
  Future<List<CatalogProduct>> build() async {
    return ref.read(catalogProductStoreProvider).read();
  }

  void noteConfigCatalogEpoch(int epoch) {
    _configCatalogEpoch = epoch;
  }

  /// Cold start: refresh only when cache is missing, TTL expired, or epoch changed.
  Future<void> refreshOnColdStartIfNeeded({required int configCatalogEpoch}) {
    noteConfigCatalogEpoch(configCatalogEpoch);
    return _refreshIfNeeded(force: false);
  }

  /// Paywall and Moje plány always hit the network before showing prices.
  Future<void> refreshForStorefront() {
    return _refreshIfNeeded(force: true);
  }

  Future<void> _refreshIfNeeded({required bool force}) async {
    final List<CatalogProduct> cached = await ref
        .read(catalogProductStoreProvider)
        .read();
    if (!force &&
        !shouldRefreshCatalogOnColdStart(
          meta: await ref.read(catalogSyncMetaStoreProvider).read(),
          configCatalogEpoch: _configCatalogEpoch,
          hasCachedProducts: cached.isNotEmpty,
        )) {
      if (cached.isNotEmpty && !state.hasValue) {
        state = AsyncData<List<CatalogProduct>>(cached);
      }
      return;
    }
    await _fetchFromNetwork(configCatalogEpoch: _configCatalogEpoch);
  }

  Future<List<CatalogProduct>> _fetchFromNetwork({
    required int configCatalogEpoch,
  }) async {
    try {
      final List<CatalogProduct> live = await ref
          .read(catalogApiProvider)
          .fetchProducts();
      if (live.isNotEmpty) {
        await ref.read(catalogProductStoreProvider).write(live);
        await ref.read(catalogSyncMetaStoreProvider).write(
          CatalogSyncMeta(
            fetchedAt: DateTime.now().toUtc(),
            catalogEpochAtFetch: configCatalogEpoch,
          ),
        );
      }
      state = AsyncData<List<CatalogProduct>>(live);
      return live;
    } on Object catch (error, stack) {
      final List<CatalogProduct> cached = await ref
          .read(catalogProductStoreProvider)
          .read();
      if (cached.isNotEmpty) {
        state = AsyncData<List<CatalogProduct>>(cached);
        return cached;
      }
      state = AsyncError<List<CatalogProduct>>(error, stack);
      rethrow;
    }
  }

  /// Used by purchase restore when the catalog list must be loaded once.
  Future<List<CatalogProduct>> waitForCatalog() async {
    if (state.hasValue && state.requireValue.isNotEmpty) {
      return state.requireValue;
    }
    final List<CatalogProduct> cached = await ref
        .read(catalogProductStoreProvider)
        .read();
    if (cached.isNotEmpty) {
      state = AsyncData<List<CatalogProduct>>(cached);
      return cached;
    }
    return _fetchFromNetwork(configCatalogEpoch: _configCatalogEpoch);
  }
}