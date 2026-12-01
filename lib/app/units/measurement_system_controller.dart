import 'dart:async';

import 'package:fitness_challenge/app/units/measurement_preference_store.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final measurementPreferenceStoreProvider = Provider<MeasurementPreferenceStore>(
  (Ref ref) {
    return MeasurementPreferenceStore(getApplicationDocumentsDirectory);
  },
);

final measurementSystemProvider =
    NotifierProvider<MeasurementSystemController, MeasurementSystem>(
      MeasurementSystemController.new,
    );

class MeasurementSystemController extends Notifier<MeasurementSystem> {
  @override
  MeasurementSystem build() {
    unawaited(_restore());
    return MeasurementSystem.metric;
  }

  Future<void> _restore() async {
    final stored = await ref.read(measurementPreferenceStoreProvider).load();
    if (!ref.mounted) {
      return;
    }
    state = stored;
  }

  Future<void> setSystem(MeasurementSystem system) async {
    state = system;
    await ref.read(measurementPreferenceStoreProvider).save(system);
  }
}
