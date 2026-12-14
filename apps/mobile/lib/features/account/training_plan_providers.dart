import 'package:fitness_challenge/features/account/data/training_plan_store.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final trainingPlanStoreProvider = Provider<TrainingPlanStore>((Ref ref) {
  return TrainingPlanStore(getApplicationDocumentsDirectory);
});

/// In-memory copy so tab switches and remounts skip the loader.
final trainingPlanCacheProvider =
    NotifierProvider<TrainingPlanMemoryCache, Map<String, TrainingPlanDocument>>(
      TrainingPlanMemoryCache.new,
    );

class TrainingPlanMemoryCache extends Notifier<Map<String, TrainingPlanDocument>> {
  @override
  Map<String, TrainingPlanDocument> build() {
    ref.keepAlive();
    return <String, TrainingPlanDocument>{};
  }

  TrainingPlanDocument? peek(String productId) => state[productId];

  void remember(String productId, TrainingPlanDocument document) {
    if (identical(state[productId], document)) {
      return;
    }
    state = <String, TrainingPlanDocument>{...state, productId: document};
  }

  Future<void> warmFromDisk(String productId) async {
    if (state.containsKey(productId)) {
      return;
    }
    final TrainingPlanDocument? disk = await ref
        .read(trainingPlanStoreProvider)
        .read(productId);
    if (disk != null) {
      remember(productId, disk);
    }
  }

  void clear() {
    state = <String, TrainingPlanDocument>{};
  }
}