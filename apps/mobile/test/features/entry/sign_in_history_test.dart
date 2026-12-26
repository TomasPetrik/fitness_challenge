import 'dart:io';

import 'package:drift/native.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/backend/data/pending_plan_upload.dart';
import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/backend/data/training_upload_outcome.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/data/drift_training_history_repository.dart';
import 'package:fitness_challenge/features/history/data/history_database.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime _changed = DateTime.utc(2026, 12, 24, 14, 20, 42, 0, 907);

/// More than the few that are planned without an isolate.
final List<SavedTraining> _account = <SavedTraining>[
  for (var day = 1; day <= 8; day++) _training('account-$day', day),
];

SavedTraining _training(String id, int day) => SavedTraining(
  id: id,
  startedAt: DateTime.utc(2026, 12, day, 8),
  endedAt: DateTime.utc(2026, 12, day, 9),
  samples: <HeartRateMeasurement>[
    HeartRateMeasurement(bpm: 120, timestamp: DateTime.utc(2026, 12, day, 8)),
  ],
  kind: TrainingKind.strength,
  exerciseMoves: const <String>['strengthChin', 'strengthDip', 'strengthSquat'],
  serverUpdatedAt: id.startsWith('account') ? _changed : null,
);

class _Api implements FitnessApi {
  final List<String> uploaded = <String>[];

  /// The answer of the server to an upload.
  var accepts = true;
  List<SavedTraining> account = _account;

  @override
  Future<AccountTrainings> download() async => (
    trainings: account,
    digests: <String, String>{
      for (final SavedTraining training in account)
        training.id: 'digest-${training.id}',
    },
  );

  @override
  Future<List<TrainingUploadOutcome>> upload(
    List<SavedTraining> trainings,
  ) async {
    uploaded.addAll(<String>[for (final item in trainings) item.id]);
    return <TrainingUploadOutcome>[
      for (final SavedTraining item in trainings)
        TrainingUploadOutcome(
          id: item.id,
          updatedAt: _changed,
          accepted: accepts,
        ),
    ];
  }

  @override
  Future<void> supersede(List<String> keepIds) async {}

  @override
  Future<RemoteProfile> downloadProfileReport() async =>
      const RemoteProfile(source: 'user', profile: _profile);

  @override
  Future<TrainingPlans?> downloadTrainingPlans() async => null;

  @override
  Future<void> uploadTrainingPlans(TrainingPlans plans) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const AthleteProfile _profile = AthleteProfile(
  sex: Sex.female,
  ageYears: 30,
  weightKg: 61,
  standards: <TrainingStandard>[TrainingStandard.gold],
);

class _SignedIn extends AccountController {
  @override
  AccountSession? build() => const AccountSession(
    email: 'a@b.c',
    premium: true,
    programs: <PurchasedProgram>[],
  );
}

class _Profile extends AthleteProfileController {
  @override
  AthleteProfileState build() => const AthleteProfileReady(_profile);

  @override
  Future<void> adopt(AthleteProfile profile) async {}
}

void main() {
  late Directory directory;
  late HistoryDatabase database;
  late DriftTrainingHistoryRepository phone;
  late _Api api;
  late EntryFlow flow;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('sign-in-history');
    database = HistoryDatabase(NativeDatabase.memory());
    phone = DriftTrainingHistoryRepository(database);
    api = _Api();
    Future<Directory> open() async => directory;
    final ProviderContainer container = ProviderContainer(
      overrides: [
        fitnessApiProvider.overrideWithValue(api),
        accountControllerProvider.overrideWith(_SignedIn.new),
        entryStoreProvider.overrideWithValue(EntryStore(open)),
        pendingPlanUploadProvider.overrideWithValue(PendingPlanUpload(open)),
        athleteProfileProvider.overrideWith(_Profile.new),
        localTrainingHistoryRepositoryProvider.overrideWithValue(phone),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
      directory.deleteSync(recursive: true);
    });
    flow = container.read(entryFlowProvider);
  });

  Future<Set<String>> pending() async => <String>{
    for (final PendingTrainingUpload item in await phone.pendingUploads())
      item.training.id,
  };

  test('a restored history is not sent back', () async {
    await flow.reconcile();

    expect(await phone.loadAll(), hasLength(_account.length));
    expect(await pending(), isEmpty);
    expect(api.uploaded, isEmpty);
    // Known digests, so the next sync downloads none of them again.
    expect(await phone.syncedFingerprints(), <String, String>{
      for (final SavedTraining item in _account) item.id: 'digest-${item.id}',
    });
    final SavedTraining restored = (await phone.load('account-1'))!;
    expect(restored.exerciseMoves.last, 'strengthSquat');
    expect(restored.serverUpdatedAt, _changed);
  });

  test('an edit after the restore is still sent', () async {
    await flow.reconcile();
    await phone.save(
      (await phone.load('account-2'))!.withLoggedWork(
        exerciseWeights: const <String>['20 kg', '', ''],
      ),
      replaceLoggedWork: true,
    );
    expect(await pending(), <String>{'account-2'});
  });

  test('joining both histories sends only that of the phone', () async {
    await phone.save(_training('phone', 20));
    await flow.reconcile();
    await flow.chooseHistory(HistoryChoice.merge);

    expect(await phone.loadAll(), hasLength(_account.length + 1));
    expect(api.uploaded, <String>['phone']);
    expect(await pending(), isEmpty);
  });

  test('the history of the account replaces the phone without uploads', () async {
    await phone.save(_training('phone', 20));
    await flow.reconcile();
    await flow.chooseHistory(HistoryChoice.account);

    expect(await phone.loadAll(), hasLength(_account.length));
    expect(api.uploaded, isEmpty);
    expect(await pending(), isEmpty);
  });

  test('a history sent to an empty account is sent once', () async {
    api.account = const <SavedTraining>[];
    await phone.save(_training('phone', 20));
    await flow.reconcile();

    expect(api.uploaded, <String>['phone']);
    expect(await pending(), isEmpty);
  });

  test('a training the server refused stays waiting', () async {
    api
      ..account = const <SavedTraining>[]
      ..accepts = false;
    await phone.save(_training('phone', 20));
    await flow.reconcile();

    expect(await pending(), <String>{'phone'});
  });
}
