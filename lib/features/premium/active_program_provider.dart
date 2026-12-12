import 'package:fitness_challenge/features/premium/data/active_program_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final activeProgramIdProvider =
    AsyncNotifierProvider<ActiveProgramController, String?>(
      ActiveProgramController.new,
    );

class ActiveProgramController extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async {
    return ref.read(activeProgramStoreProvider).read();
  }

  Future<void> setActive(String productId) async {
    await ref.read(activeProgramStoreProvider).write(productId);
    state = AsyncData<String?>(productId);
  }

  Future<void> clearActive() async {
    await ref.read(activeProgramStoreProvider).write(null);
    state = const AsyncData<String?>(null);
  }
}