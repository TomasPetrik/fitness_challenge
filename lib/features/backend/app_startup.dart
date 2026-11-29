import 'package:fitness_challenge/features/app_update/domain/update_policy.dart';
import 'package:fitness_challenge/features/app_update/presentation/app_update_controller.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/history/data/training_history_sync.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appBootstrapProvider = Provider<Future<void> Function()>((Ref ref) {
  return () async {
    final updates = ref.read(appUpdateControllerProvider.notifier);
    final store = ref.read(updatePolicyStoreProvider);
    final cached = await store.read();
    if (cached != null && cached.status == UpdateStatus.required) {
      updates.apply(cached);
    }
    final api = ref.read(fitnessApiProvider);
    try {
      await syncTrainingHistory(
        api: api,
        local: ref.read(localTrainingHistoryRepositoryProvider),
      );
    } on Object {
      // Registration and history upload retry on the next start.
    }
    try {
      final policy = await api.fetchUpdate();
      await store.write(policy);
      updates.apply(policy);
    } on Object {
      // A cached required update stays in place.
    }
  };
});
