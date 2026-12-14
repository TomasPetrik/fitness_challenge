import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// When the phone last synced `GET /products` and which catalog_epoch it matched.
final class CatalogSyncMeta {
  const CatalogSyncMeta({
    this.fetchedAt,
    this.catalogEpochAtFetch = 0,
  });

  final DateTime? fetchedAt;
  final int catalogEpochAtFetch;

  CatalogSyncMeta copyWith({
    DateTime? fetchedAt,
    int? catalogEpochAtFetch,
  }) {
    return CatalogSyncMeta(
      fetchedAt: fetchedAt ?? this.fetchedAt,
      catalogEpochAtFetch: catalogEpochAtFetch ?? this.catalogEpochAtFetch,
    );
  }
}

final class CatalogSyncMetaStore {
  CatalogSyncMetaStore(this._directory);

  final Future<Directory> Function() _directory;

  static const String _fileName = 'catalog_sync_meta.json';

  Future<CatalogSyncMeta> read() async {
    final File file = await _file();
    if (!file.existsSync()) {
      return const CatalogSyncMeta();
    }
    try {
      final Object? decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) {
        return const CatalogSyncMeta();
      }
      final Map<String, dynamic> map = Map<String, dynamic>.from(decoded);
      DateTime? fetchedAt;
      final Object? rawAt = map['fetchedAt'];
      if (rawAt is String && rawAt.isNotEmpty) {
        fetchedAt = DateTime.tryParse(rawAt);
      }
      final Object? epoch = map['catalogEpochAtFetch'];
      return CatalogSyncMeta(
        fetchedAt: fetchedAt,
        catalogEpochAtFetch: epoch is int ? epoch : int.tryParse('$epoch') ?? 0,
      );
    } on Object {
      return const CatalogSyncMeta();
    }
  }

  Future<void> write(CatalogSyncMeta meta) async {
    final File file = await _file();
    final String payload = jsonEncode(<String, Object?>{
      if (meta.fetchedAt != null)
        'fetchedAt': meta.fetchedAt!.toUtc().toIso8601String(),
      'catalogEpochAtFetch': meta.catalogEpochAtFetch,
    });
    final File temporary = File('${file.path}.tmp');
    await temporary.writeAsString(payload, flush: true);
    await temporary.rename(file.path);
  }

  Future<File> _file() async {
    final Directory directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}