import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/interval_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final trainingPlanSyncProvider = Provider<TrainingPlanSync>((Ref ref) {
  return TrainingPlanSync(ref);
});

/// Sends setup to the server for this device, and brings it back after a
/// reinstall once the phone has no copy of its own.
final class TrainingPlanSync {
  TrainingPlanSync(this._ref);

  final Ref _ref;
  Future<void> _tail = Future<void>.value();

  /// True after a reconcile asked the server. A training that is still
  /// missing was never saved, so the next open does not wait again.
  var _reconciled = false;

  /// Uploads what this phone has chosen, then fills trainings it has not.
  Future<void> sync() {
    return _enqueue(_reconcile);
  }

  /// Returns when [kind] is on the phone, or when the server has nothing
  /// to give. A training that is already saved does not wait on the network.
  Future<void> ensurePresent(TrainingKind kind) async {
    if (kind == TrainingKind.speedFit || _reconciled || await _has(kind)) {
      return;
    }
    await _enqueue(_reconcile);
  }

  /// Sends the plans on the phone. SET writes the file first, then calls this.
  Future<void> push() {
    return _enqueue(_push);
  }

  Future<void> _enqueue(Future<void> Function() body) {
    final Future<void> run = _tail.then((_) => body());
    _tail = run.catchError((Object _) {});
    return run;
  }

  Future<void> _reconcile() async {
    try {
      final TrainingPlans local = await _read();
      final FitnessApi api = _ref.read(fitnessApiProvider);
      if (local.isEmpty) {
        if (!await api.deviceAlreadyKnown()) {
          _reconciled = true;
          return;
        }
      } else {
        try {
          await api.uploadTrainingPlans(local);
        } on Object {
          // The files stay. The next start tries again.
        }
      }
      final TrainingPlans? remote = await api.downloadTrainingPlans();
      if (remote != null && !remote.isEmpty) {
        await _apply(remote);
      }
      _reconciled = true;
    } on Object {
      // Opening a training still works from whatever is already on the phone.
    }
  }

  Future<void> _push() async {
    try {
      final TrainingPlans local = await _read();
      if (local.isEmpty) {
        return;
      }
      await _ref.read(fitnessApiProvider).uploadTrainingPlans(local);
    } on Object {
      // SET already wrote the file. The next start uploads it.
    }
  }

  Future<bool> _has(TrainingKind kind) async {
    final TrainingPlans local = await _read();
    return local.has(kind);
  }

  Future<TrainingPlans> _read() async {
    return TrainingPlans(
      emom: await _ref.read(emomPlanStoreProvider).load(),
      strength: await _ref.read(strengthPlanStoreProvider).load(),
      intervals: await _ref.read(intervalPlanStoreProvider).loadAll(),
    );
  }

  Future<void> _apply(TrainingPlans remote) async {
    final TrainingPlans missing = plansToApply(
      local: await _read(),
      remote: remote,
    );
    final emom = missing.emom;
    if (emom != null) {
      await _ref.read(emomPlanStoreProvider).save(emom);
      _ref.invalidate(lastEmomPlanProvider);
    }
    final strength = missing.strength;
    if (strength != null) {
      await _ref.read(strengthPlanStoreProvider).save(strength);
      _ref.invalidate(lastStrengthPlanProvider);
    }
    final IntervalPlanStore intervals = _ref.read(intervalPlanStoreProvider);
    for (final MapEntry<TrainingKind, IntervalPlan> entry
        in missing.intervals.entries) {
      await intervals.save(entry.key, entry.value);
    }
  }
}
