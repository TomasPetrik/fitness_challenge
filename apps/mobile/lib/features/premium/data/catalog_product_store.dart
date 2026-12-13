import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';

/// Last product list from `GET /api/v1/products` for offline paywall.
class CatalogProductStore {
  CatalogProductStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'catalog_products.json';

  Future<List<CatalogProduct>> read() async {
    try {
      final File file = await _file();
      if (!file.existsSync()) {
        return const <CatalogProduct>[];
      }
      final Object? raw = jsonDecode(await file.readAsString());
      if (raw is! List) {
        return const <CatalogProduct>[];
      }
      final List<CatalogProduct> items = <CatalogProduct>[];
      for (final Object? row in raw) {
        if (row is! Map) {
          continue;
        }
        items.add(CatalogProduct.fromJson(Map<String, Object?>.from(row)));
      }
      return items;
    } on Object {
      return const <CatalogProduct>[];
    }
  }

  Future<void> write(List<CatalogProduct> products) async {
    final File file = await _file();
    final File temporary = File('${file.path}.tmp');
    final List<Map<String, Object?>> encoded = <Map<String, Object?>>[
      for (final CatalogProduct product in products) product.toJson(),
    ];
    await temporary.writeAsString(jsonEncode(encoded), flush: true);
    await temporary.rename(file.path);
  }

  Future<File> _file() async {
    final Directory directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}