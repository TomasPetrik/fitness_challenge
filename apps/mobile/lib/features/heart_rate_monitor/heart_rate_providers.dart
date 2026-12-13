import 'dart:async';

import 'package:fitness_challenge/features/heart_rate_monitor/data/ble_heart_rate_data_source.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/heart_rate_data_source.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/heart_rate_repository_impl.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/last_strap_store.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/saved_straps_store.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final heartRateDataSourceProvider = Provider<HeartRateDataSource>((Ref ref) {
  final source = BleHeartRateDataSource();
  ref.onDispose(() {
    unawaited(source.dispose());
  });
  return source;
});

final heartRateRepositoryProvider = Provider<HeartRateRepository>((Ref ref) {
  final repository = HeartRateRepositoryImpl(
    ref.watch(heartRateDataSourceProvider),
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final lastStrapStoreProvider = Provider<LastStrapStore>((Ref ref) {
  return FileLastStrapStore(getApplicationDocumentsDirectory);
});

final lastStrapIdProvider = FutureProvider<String?>((Ref ref) {
  return ref.watch(lastStrapStoreProvider).read();
});

final savedStrapsStoreProvider = Provider<SavedStrapsStore>((Ref ref) {
  return FileSavedStrapsStore(getApplicationDocumentsDirectory);
});

/// Saved straps, or the single strap remembered before the list existed.
final savedStrapsProvider = FutureProvider<List<SavedStrap>>((Ref ref) async {
  try {
    final List<SavedStrap> saved = await ref
        .watch(savedStrapsStoreProvider)
        .read();
    if (saved.isNotEmpty) {
      return saved;
    }
  } on Object {
    return const <SavedStrap>[];
  }
  try {
    final String? id = await ref.watch(lastStrapStoreProvider).read();
    if (id == null || id.isEmpty) {
      return const <SavedStrap>[];
    }
    return <SavedStrap>[SavedStrap(id: id, name: '')];
  } on Object {
    return const <SavedStrap>[];
  }
});
