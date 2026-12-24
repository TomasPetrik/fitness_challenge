import 'dart:async';
import 'dart:io';

import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/backend/data/pending_plan_upload.dart';
import 'package:fitness_challenge/features/backend/data/training_plan_sync.dart';
import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_session/data/cardio_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/interval_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api implements FitnessApi {
  var online = true;
  TrainingPlans account = TrainingPlans(strength: _plan(3));

  /// Holds a download open while the test changes something.
  Completer<void>? gate;

  @override
  Future<TrainingPlans?> downloadTrainingPlans() async {
    final TrainingPlans answer = account;
    await gate?.future;
    return online ? answer : throw const SocketException('offline');
  }

  @override
  Future<void> uploadTrainingPlans(TrainingPlans plans) async {
    if (!online) {
      throw const SocketException('offline');
    }
    account = plans;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SignedIn extends AccountController {
  @override
  AccountSession? build() => const AccountSession(
    email: 'a@b.c',
    premium: true,
    programs: <PurchasedProgram>[],
  );
}

StrengthPlan _plan(int sets) => StrengthPlan(
  third: StandardMove.strengthDeadlift,
  sets: sets,
  setLength: StrengthPlan.defaultSetLength,
  setRest: StrengthPlan.defaultRest,
  exerciseRest: StrengthPlan.defaultRest,
);

void main() {
  late Directory directory;
  late _Api api;

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('plan-install');
    api = _Api();
    await EntryStore(
      () async => directory,
    ).save(const EntryRecord(reconciledEmail: 'a@b.c'));
  });
  tearDown(() => directory.deleteSync(recursive: true));

  /// A new container over the same files is a restarted app.
  ProviderContainer start() {
    Future<Directory> open() async => directory;
    final ProviderContainer container = ProviderContainer(
      overrides: [
        fitnessApiProvider.overrideWithValue(api),
        accountControllerProvider.overrideWith(_SignedIn.new),
        entryStoreProvider.overrideWithValue(EntryStore(open)),
        pendingPlanUploadProvider.overrideWithValue(PendingPlanUpload(open)),
        emomPlanStoreProvider.overrideWithValue(EmomPlanStore(open)),
        strengthPlanStoreProvider.overrideWithValue(StrengthPlanStore(open)),
        cardioPlanStoreProvider.overrideWithValue(CardioPlanStore(open)),
        speedFitPlanStoreProvider.overrideWithValue(SpeedFitPlanStore(open)),
        intervalPlanStoreProvider.overrideWithValue(IntervalPlanStore(open)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<int?> sets() async =>
      (await StrengthPlanStore(() async => directory).load())?.sets;

  Future<void> install(TrainingPlanSync sync, int sets) =>
      sync.install((_) => TrainingPlans(strength: _plan(sets)));

  test('an installed plan reaches the account', () async {
    final TrainingPlanSync sync = start().read(trainingPlanSyncProvider);
    await install(sync, 5);
    await sync.sync(force: true);

    expect(await sets(), 5);
    expect(api.account.strength?.sets, 5);
  });

  test('a plan installed offline is not replaced after a restart', () async {
    api.online = false;
    final TrainingPlanSync offline = start().read(trainingPlanSyncProvider);
    await install(offline, 5);
    await offline.push();

    await start().read(trainingPlanSyncProvider).sync(force: true);
    expect(await sets(), 5);

    api.online = true;
    await start().read(trainingPlanSyncProvider).sync(force: true);
    expect(await sets(), 5);
    expect(api.account.strength?.sets, 5);
  });

  test('a download already running does not write over the change', () async {
    final TrainingPlanSync sync = start().read(trainingPlanSyncProvider);
    final Completer<void> gate = api.gate = Completer<void>();
    final Future<void> running = sync.sync(force: true);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await install(sync, 5);
    gate.complete();
    api.gate = null;
    await running;
    await sync.push();

    expect(await sets(), 5);
    expect(api.account.strength?.sets, 5);
  });

  test('without a local change the account copy still wins', () async {
    await StrengthPlanStore(() async => directory).save(_plan(4));
    await start().read(trainingPlanSyncProvider).sync(force: true);
    expect(await sets(), 3);
  });
}
