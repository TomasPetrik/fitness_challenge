import 'package:fitness_challenge/features/premium/data/catalog_sync_meta_store.dart';

/// How long a cached catalog may be shown without `GET /products` on cold start.
const Duration catalogStaleTtl = Duration(hours: 48);

/// Whether cold start should refresh the catalog in the background.
bool shouldRefreshCatalogOnColdStart({
  required CatalogSyncMeta? meta,
  required int configCatalogEpoch,
  required bool hasCachedProducts,
}) {
  if (!hasCachedProducts) {
    return true;
  }
  final CatalogSyncMeta snap = meta ?? const CatalogSyncMeta();
  if (configCatalogEpoch > 0 &&
      configCatalogEpoch != snap.catalogEpochAtFetch) {
    return true;
  }
  final DateTime? fetchedAt = snap.fetchedAt;
  if (fetchedAt == null) {
    return true;
  }
  return DateTime.now().difference(fetchedAt) >= catalogStaleTtl;
}