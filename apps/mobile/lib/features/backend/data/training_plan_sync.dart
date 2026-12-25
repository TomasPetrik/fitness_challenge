import 'dart:async';

import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/entry/account_data_sync.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/backend/data/pending_plan_upload.dart';
import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/training_program/data/program_calendar_store.dart';
import 'package:fitness_challenge/features/training_program/data/program_inputs_store.dart';
import 'package:fitness_challenge/features/training_session/data/cardio_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/interval_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final trainingPlanSyncProvider = Provider<TrainingPlanSync>((Ref ref) {
  return TrainingPlanSync(ref);
});

/// Keeps one training setup for the signed-in account. A phone sends a
/// training the account does not have yet, then takes the shared copy so
/// every phone shows the same setup.
final class TrainingPlanSync {
  TrainingPlanSync(Ref ref) : this._(ref);

  /// Plans are already on the phone. Opening a training and SET stay local.
  TrainingPlanSync.offline(Ref ref) : this._(ref, offline: true);

  TrainingPlanSync._(this._ref, {bool offline = false}) : _offline = offline;

  final Ref _ref;

  PendingPlanUpload get _pending => _ref.read(pendingPlanUploadProvider);
  final bool _offline;
  Future<void> _tail = Future<void>.value();

  /// An upload that waits for its turn. It reads the plans when it starts, so
  /// more changes made meanwhile need no upload of their own.
  Future<void>? _waitingPush;

  /// True after a reconcile asked the server. A training that is still
  /// missing was never saved, so the next open does not wait again.
  var _reconciled = false;
  var _dirty = false;

  /// Grows with every local change. A download started before the change must
  /// not write over it.
  var _localChanges = 0;

  /// Uploads what this phone has chosen, then fills trainings it has not.
  Future<void> sync({bool force = false}) {
    if (_offline || (!force && _reconciled && !_dirty)) {
      return Future<void>.value();
    }
    return _enqueue(() async {
      await _reconcile();
      _dirty = false;
    });
  }

  /// Takes the account training setup without sending guest-local plans.
  Future<void> pullFromAccount() {
    if (_offline) {
      return Future<void>.value();
    }
    return _enqueue(_pullFromAccount);
  }

  /// Returns when [kind] is on the phone, or when the server has nothing
  /// to give. A training that is already saved does not wait on the network.
  Future<void> ensurePresent(TrainingKind kind) async {
    if (_offline ||
        kind == TrainingKind.speedFit ||
        _reconciled ||
        await _has(kind)) {
      return;
    }
    await _enqueue(_reconcile);
  }

  /// Replaces several setups at once, then sends them.
  Future<void> install(
    TrainingPlans Function(TrainingPlans current) change,
  ) async {
    _localChanges++;
    await _adopt(change(await _read()));
    unawaited(push());
  }

  /// Replaces setups on this phone only. The plan writes the same setups on
  /// every phone, so they must not overwrite newer ones on the account.
  Future<void> installHere(
    TrainingPlans Function(TrainingPlans current) change,
  ) async {
    await _adopt(change(await _read()));
  }

  /// Sends the plans on the phone. SET writes the file first, then calls this.
  Future<void> push() {
    _localChanges++;
    if (_offline) {
      return Future<void>.value();
    }
    _dirty = true;
    return _waitingPush ??= _enqueue(() {
      _waitingPush = null;
      return _push();
    });
  }

  /// Finishes the uploads before a sign-out removes the plans from this phone.
  /// False when a change could not reach the account.
  Future<bool> flush({Duration limit = const Duration(seconds: 10)}) async {
    if (_offline) {
      return true;
    }
    Future<bool> send() async {
      await _tail;
      if (await _pending.isSet()) {
        await _enqueue(_push);
      }
      return !await _pending.isSet();
    }

    return send().timeout(limit, onTimeout: () => false);
  }

  Future<void> _enqueue(Future<void> Function() body) {
    final Future<void> run = _tail.then((_) => body());
    _tail = run.catchError((Object _) {});
    return run;
  }

  Future<void> _pullFromAccount() async {
    if (await _downloadBlocked()) {
      return;
    }
    try {
      final TrainingPlans? remote = await _ref
          .read(fitnessApiProvider)
          .downloadTrainingPlans();
      if (remote != null && !remote.isEmpty) {
        await _adopt(remote);
        await _pending.clear();
      }
      _reconciled = true;
    } on Object {
      // Opening a training still works from whatever is already on the phone.
    }
  }

  Future<bool> _downloadBlocked() async {
    final EntryRecord record = await _ref.read(entryStoreProvider).load();
    final String? email = signedInEmail(_ref);
    return entryRecordBlocksAccountDataDownload(record, email);
  }

  Future<void> _reconcile() async {
    if (await accountDataSyncBlocked(_ref)) {
      return;
    }
    if (await _pending.isSet()) {
      // The last change never reached the account, so it goes first.
      await _push();
      if (await _pending.isSet()) {
        return;
      }
    }
    final int changes = _localChanges;
    try {
      final TrainingPlans local = await _read();
      final FitnessApi api = _ref.read(fitnessApiProvider);
      TrainingPlans? remote;
      var downloaded = false;
      try {
        remote = await api.downloadTrainingPlans();
        downloaded = true;
      } on Object {
        // A later start asks again. An upload still tries below.
      }
      if (!downloaded) {
        if (!local.isEmpty) {
          try {
            await api.uploadTrainingPlans(local);
          } on Object {
            // The files stay.
          }
        }
        return;
      }
      if (remote == null || remote.isEmpty) {
        if (!local.isEmpty) {
          try {
            await api.uploadTrainingPlans(local);
          } on Object {
            // The files stay marked. The next start tries again.
            await _pending.set();
          }
        }
        _reconciled = true;
        return;
      }
      var shared = remote;
      final TrainingPlans onlyHere = plansToApply(local: shared, remote: local);
      if (!onlyHere.isEmpty) {
        try {
          await api.uploadTrainingPlans(onlyHere);
          shared = await api.downloadTrainingPlans() ?? shared;
        } on Object {
          // The account copy still fills what this phone can take.
        }
      }
      if (changes != _localChanges) {
        return;
      }
      await _adopt(shared);
      _reconciled = true;
    } on Object {
      // Opening a training still works from whatever is already on the phone.
    }
  }

  Future<void> _push() async {
    if (await accountDataSyncBlocked(_ref)) {
      return;
    }
    await _pending.set();
    try {
      final int changes = _localChanges;
      final TrainingPlans local = await _read();
      if (!local.isEmpty) {
        await _ref.read(fitnessApiProvider).uploadTrainingPlans(local);
      }
      if (changes == _localChanges) {
        await _pending.clear();
      }
    } on Object {
      // The files stay marked. The next start sends them before a download.
    }
  }

  Future<bool> _has(TrainingKind kind) async {
    final TrainingPlans local = await _read();
    return local.has(kind);
  }

  Future<TrainingPlans> _read() async {
    if (!_ref.mounted) {
      return const TrainingPlans();
    }
    final emom = await _ref.read(emomPlanStoreProvider).load();
    if (!_ref.mounted) {
      return const TrainingPlans();
    }
    final strength = await _ref.read(strengthPlanStoreProvider).load();
    if (!_ref.mounted) {
      return const TrainingPlans();
    }
    final cardio = await _ref.read(cardioPlanStoreProvider).load();
    if (!_ref.mounted) {
      return const TrainingPlans();
    }
    final speedFit = await _ref.read(speedFitPlanStoreProvider).load();
    if (!_ref.mounted) {
      return const TrainingPlans();
    }
    final intervals = await _ref.read(intervalPlanStoreProvider).loadAll();
    if (!_ref.mounted) {
      return const TrainingPlans();
    }
    final calendar = await _ref.read(programCalendarStoreProvider).load();
    if (!_ref.mounted) {
      return const TrainingPlans();
    }
    final programInputs = await _ref.read(programInputsStoreProvider).load();
    return TrainingPlans(
      emom: emom,
      strength: strength,
      cardio: cardio,
      speedFit: speedFit,
      intervals: intervals,
      calendar: calendar,
      programInputs: programInputs,
    );
  }

  /// Writes the account setup over this phone, including a training it
  /// already had with different numbers.
  Future<void> _adopt(TrainingPlans remote) async {
    final emom = remote.emom;
    if (emom != null) {
      await _ref.read(emomPlanStoreProvider).save(emom);
      _ref.invalidate(lastEmomPlanProvider);
    }
    final strength = remote.strength;
    if (strength != null) {
      await _ref.read(strengthPlanStoreProvider).save(strength);
      _ref.invalidate(lastStrengthPlanProvider);
    }
    final cardio = remote.cardio;
    if (cardio != null) {
      await _ref.read(cardioPlanStoreProvider).save(cardio);
    }
    final speedFit = remote.speedFit;
    if (speedFit != null) {
      await _ref.read(speedFitPlanStoreProvider).save(speedFit);
    }
    final IntervalPlanStore intervals = _ref.read(intervalPlanStoreProvider);
    for (final MapEntry<TrainingKind, IntervalPlan> entry
        in remote.intervals.entries) {
      await intervals.save(entry.key, entry.value);
    }
    final programInputs = remote.programInputs;
    if (programInputs != null) {
      await _ref.read(programInputsStoreProvider).save(programInputs);
      _ref.invalidate(storedProgramInputsProvider);
    }
    // Last, so whoever follows the calendar finds the setups in place.
    final calendar = remote.calendar;
    if (calendar != null) {
      await _ref.read(programCalendarStoreProvider).save(calendar);
      _ref.invalidate(programCalendarProvider);
    }
  }
}
