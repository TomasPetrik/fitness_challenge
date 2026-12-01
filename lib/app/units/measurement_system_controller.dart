import 'dart:async';

import 'package:fitness_challenge/app/units/measurement_preference_store.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/features/backend/data/app_settings.dart';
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
  var _ready = false;
  var _saved = false;
  MeasurementSystem? _pending;

  @override
  MeasurementSystem build() {
    unawaited(_restore());
    return MeasurementSystem.metric;
  }

  Future<void> _restore() async {
    final store = ref.read(measurementPreferenceStoreProvider);
    final saved = await store.hasSaved();
    final stored = await store.load();
    if (!ref.mounted || _saved) {
      return;
    }
    _saved = saved;
    _ready = true;
    final MeasurementSystem? pending = _pending;
    if (!saved && pending != null) {
      _saved = true;
      state = pending;
      await store.save(pending);
      return;
    }
    state = stored;
  }

  /// Applies units that arrived from the server before this phone had any.
  Future<void> adoptRemote(MeasurementSystem system) async {
    _pending = system;
    if (!_ready || _saved) {
      return;
    }
    _saved = true;
    state = system;
    await ref.read(measurementPreferenceStoreProvider).save(system);
  }

  Future<void> setSystem(MeasurementSystem system) async {
    _saved = true;
    _ready = true;
    state = system;
    await ref.read(measurementPreferenceStoreProvider).save(system);
    ref.read(appSettingsPublisherProvider)(
      AppSettings(
        units: system == MeasurementSystem.imperial ? 'imperial' : 'metric',
      ),
    );
  }
}
