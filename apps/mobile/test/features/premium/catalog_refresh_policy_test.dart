import 'package:fitness_challenge/features/premium/data/catalog_sync_meta_store.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_refresh_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('refresh when catalog cache is empty', () {
    expect(
      shouldRefreshCatalogOnColdStart(
        meta: const CatalogSyncMeta(catalogEpochAtFetch: 10),
        configCatalogEpoch: 10,
        hasCachedProducts: false,
      ),
      isTrue,
    );
  });

  test('refresh when catalog_epoch from config changed', () {
    expect(
      shouldRefreshCatalogOnColdStart(
        meta: CatalogSyncMeta(
          fetchedAt: DateTime.now().toUtc(),
          catalogEpochAtFetch: 10,
        ),
        configCatalogEpoch: 11,
        hasCachedProducts: true,
      ),
      isTrue,
    );
  });

  test('skip refresh when epoch matches and TTL not expired', () {
    expect(
      shouldRefreshCatalogOnColdStart(
        meta: CatalogSyncMeta(
          fetchedAt: DateTime.now().toUtc(),
          catalogEpochAtFetch: 42,
        ),
        configCatalogEpoch: 42,
        hasCachedProducts: true,
      ),
      isFalse,
    );
  });
}