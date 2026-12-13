import 'package:dio/dio.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';

class CatalogApi {
  CatalogApi({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<List<CatalogProduct>> fetchProducts() async {
    final Response<Object?> response = await _dio.get<Object?>(
      '/api/v1/products',
    );
    final Object? body = response.data;
    if (body is! Map) {
      return const <CatalogProduct>[];
    }
    final Object? raw = body['products'];
    if (raw is! List) {
      return const <CatalogProduct>[];
    }
    final List<CatalogProduct> items = <CatalogProduct>[];
    for (final Object? row in raw) {
      if (row is! Map) {
        continue;
      }
      final Map<String, Object?> map = Map<String, Object?>.from(row);
      final String id = map['id'] is String ? map['id']! as String : '';
      if (id.isEmpty) {
        continue;
      }
      items.add(CatalogProduct.fromJson(map));
    }
    return items;
  }
}