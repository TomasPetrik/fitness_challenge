import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/core/network/api_dio.dart';
import 'package:fitness_challenge/core/storage/secure_store.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/premium/data/catalog_api.dart';
import 'package:fitness_challenge/features/premium/data/catalog_product_store.dart';
import 'package:fitness_challenge/features/premium/data/catalog_sync_meta_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

final catalogProductStoreProvider = Provider<CatalogProductStore>((Ref ref) {
  return CatalogProductStore(getApplicationDocumentsDirectory);
});

final catalogSyncMetaStoreProvider = Provider<CatalogSyncMetaStore>((Ref ref) {
  return CatalogSyncMetaStore(getApplicationDocumentsDirectory);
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