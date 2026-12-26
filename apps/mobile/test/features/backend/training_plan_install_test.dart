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
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/premium/data/program_reading_store.dart';
import 'package:fitness_challenge/features/training_program/data/program_calendar_store.dart';
import 'package:fitness_challenge/features/training_program/data/program_inputs_store.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/presentation/state/program_calculator_controller.dart';
import 'package:fitness_challenge/features/training_program/presentation/state/program_calendar_actions.dart';
import 'package:fitness_challenge/features/training_session/data/cardio_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/interval_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../history/memory_local_history.dart';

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
    // The server keeps the trainings an upload does not mention.
    account = TrainingPlans.fromApi(<String, Object?>{
      ...account.toJson(),
      ...plans.toJson(),
    });
  }

  @override
  Future<RemoteProfile> downloadProfileReport() async =>
      const RemoteProfile(source: 'user', profile: _profile);

  @override
  Future<AccountTrainings> download() async =>
      (trainings: const <SavedTraining>[], digests: const <String, String>{});

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const AthleteProfile _profile = AthleteProfile(
  sex: Sex.female,
  ageYears: 30,
  weightKg: 61,
  standards: <TrainingStandard>[TrainingStandard.gold],
);

const AccountSession _session = AccountSession(
  email: 'a@b.c',
  premium: true,
  programs: <PurchasedProgram>[],
);

class _SignedIn extends AccountController {
  @override
  AccountSession? build() => _session;

  @override
  Future<void> signOut() async =>
      state = const AsyncData<AccountSession?>(null);

  void signIn() => state = const AsyncData<AccountSession?>(_session);
}

class _Profile extends AthleteProfileController {
  @override
  AthleteProfileState build() => const AthleteProfileReady(_profile);

  @override
  Future<void> clear() async => state = const AthleteProfileNeeded();

  @override
  Future<void> adopt(AthleteProfile profile) async =>
      state = AthleteProfileReady(profile);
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
  late DateTime now;

  setUp(() async {
    now = DateTime(2027, 1, 4, 9);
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
        programCalendarStoreProvider.overrideWithValue(
          ProgramCalendarStore(open),
        ),
        programInputsStoreProvider.overrideWithValue(ProgramInputsStore(open)),
        programReadingStoreProvider.overrideWithValue(
          ProgramReadingStore(open),
        ),
        athleteProfileProvider.overrideWith(_Profile.new),
        localTrainingHistoryRepositoryProvider.overrideWithValue(
          MemoryLocalTrainingHistoryRepository(),
        ),
        programClockProvider.overrideWithValue(() => now),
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

  group('training plan', () {
    final ProgramCalendar plan = ProgramCalendar(
      productId: 'plan',
      startDate: DateTime(2027, 1, 4),
      inputs: const ProgramInputs(),
    ).withLayout(1, const ProgramWeekLayout());
    ProgramCalendarStore phone() => ProgramCalendarStore(() async => directory);

    test('reaches the account and comes back on another phone', () async {
      api.account = const TrainingPlans();
      final ProviderContainer first = start();
      await first.read(programCalendarActionsProvider).start(plan);
      await first.read(trainingPlanSyncProvider).push();
      expect(api.account.calendar?.applied, (week: 1, day: 0));

      await phone().delete();
      final ProviderContainer second = start();
      expect(await second.read(programCalendarProvider.future), isNull);
      await second.read(trainingPlanSyncProvider).sync(force: true);
      expect(
        (await second.read(programCalendarProvider.future))?.startDate,
        plan.startDate,
      );
    });

    ProgramInputs typed(ProgramInputs current) => current
        .withLift(
          StrengthLift.pullUp,
          const LiftResult(loadKg: 47.5, repetitions: 3),
        )
        .withTestResult(ProgramExercise.legRaise, 35)
        .withVerifiedStart(ProgramExercise.legRaise, 10);

    test('comes back with its inputs after signing out and in', () async {
      api.account = const TrainingPlans();
      final ProviderContainer container = start();
      // The calculator stays open the whole time.
      container.listen(programInputsProvider, (_, _) {});
      container.listen(programCalendarProvider, (_, _) {});
      final ProgramInputs before = await container.read(
        programInputsProvider.future,
      );
      container.read(programInputsProvider.notifier).edit(typed);
      final ProgramInputs edited = container
          .read(programInputsProvider)
          .requireValue;
      expect(edited, isNot(before));
      await container.read(programCalendarActionsProvider).start(plan);

      final EntryFlow flow = container.read(entryFlowProvider);
      expect(await flow.savePlansToAccount(), isTrue);
      await flow.leave();
      expect(await container.read(programCalendarProvider.future), isNull);
      expect(await container.read(programInputsProvider.future), isNot(edited));

      await flow.holdForSignIn();
      (container.read(accountControllerProvider.notifier) as _SignedIn)
          .signIn();
      await flow.reconcile();
      expect(await container.read(programInputsProvider.future), edited);
      expect(
        (await container.read(programCalendarProvider.future))?.startDate,
        plan.startDate,
      );
      // The profile of the account came later and must not refill the form.
      await pumpEventQueue();
      expect(container.read(programInputsProvider).requireValue, edited);
      expect(await flow.savePlansToAccount(), isTrue);
    });

    test('typed inputs reach the account without setting a plan', () async {
      final ProviderContainer container = start();
      await container.read(programInputsProvider.future);
      container.read(programInputsProvider.notifier).edit(typed);
      expect(await container.read(trainingPlanSyncProvider).flush(), isTrue);
      expect(
        api.account.programInputs?.startRepetitions(ProgramExercise.legRaise),
        10,
      );
      expect(api.account.programInputs?.lift(StrengthLift.pullUp).loadKg, 47.5);
    });

    test('a sign-out learns that the account misses the last change', () async {
      final ProviderContainer container = start();
      api.online = false;
      await container.read(programCalendarActionsProvider).start(plan);
      final EntryFlow flow = container.read(entryFlowProvider);
      expect(await flow.savePlansToAccount(), isFalse);
      api.online = true;
      expect(await flow.savePlansToAccount(), isTrue);
      expect(api.account.calendar?.startDate, plan.startDate);
    });

    test('a plan set before signing in reaches a new account', () async {
      api.account = const TrainingPlans();
      final ProviderContainer container = start();
      final EntryFlow flow = container.read(entryFlowProvider);
      await flow.leave();
      await flow.chooseGuest();
      await container.read(programCalendarActionsProvider).start(plan);
      await pumpEventQueue();
      expect(api.account.isEmpty, isTrue);

      await flow.holdForSignIn();
      (container.read(accountControllerProvider.notifier) as _SignedIn)
          .signIn();
      await flow.reconcile();
      await flow.savePlansToAccount();
      expect(api.account.calendar?.startDate, plan.startDate);
    });

    test('the setups of a new day do not overwrite the account', () async {
      final ProviderContainer container = start();
      await container.read(programCalendarActionsProvider).start(plan);
      await container.read(trainingPlanSyncProvider).push();
      // Another phone changed the days meanwhile.
      final ProgramWeekLayout rotated = const ProgramWeekLayout().rotated();
      api.account = TrainingPlans(
        strength: api.account.strength,
        calendar: api.account.calendar!.withLayout(1, rotated),
      );
      now = DateTime(2027, 1, 6, 9);
      await container.read(programCalendarActionsProvider).applyToday();
      expect((await phone().load())?.applied, (week: 1, day: 2));
      expect(api.account.calendar?.layoutOf(1).order, rotated.order);

      await start().read(trainingPlanSyncProvider).sync(force: true);
      expect((await phone().load())?.layoutOf(1).order, rotated.order);
    });

    test('an ended plan stays ended after a download', () async {
      final ProviderContainer container = start();
      await container.read(programCalendarActionsProvider).start(plan);
      await container.read(programCalendarActionsProvider).end();
      await container.read(trainingPlanSyncProvider).push();
      expect(api.account.calendar?.isEnded, isTrue);
      final ProviderContainer again = start();
      await again.read(trainingPlanSyncProvider).sync(force: true);
      expect(await again.read(programCalendarProvider.future), isNull);
    });

    test('a new week sets every training, once', () async {
      final ProviderContainer container = start();
      final ProgramCalendarActions actions = container.read(
        programCalendarActionsProvider,
      );
      await actions.start(plan);
      now = DateTime(2027, 1, 11, 9);
      await actions.applyToday();
      final StrengthPlanStore store = container.read(strengthPlanStoreProvider);
      expect((await store.load())?.program?.week, 2);

      // A setup changed by hand is not replaced the same day.
      await store.save(_plan(1));
      await actions.applyToday();
      expect(await sets(), 1);
    });
  });
}
