import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const AthleteProfile phone = AthleteProfile(
    ageYears: 30,
    sex: Sex.female,
    standards: <TrainingStandard>[TrainingStandard.bronze],
    weightKg: 60,
  );
  const AthleteProfile account = AthleteProfile(
    ageYears: 40,
    sex: Sex.male,
    standards: <TrainingStandard>[TrainingStandard.gold],
    weightKg: 80,
  );

  test('a new phone opens the welcome screen', () {
    expect(_gate(), EntryDestination.welcome);
  });

  test('a device profile without a choice opens the welcome screen', () {
    expect(_gate(profileReady: true), EntryDestination.welcome);
  });

  test('a guest who already finished onboarding opens the home screen', () {
    expect(
      _gate(profileReady: true, guest: true),
      EntryDestination.home,
    );
  });

  test('a signed-in person whose profile is still loading opens onboarding', () {
    expect(
      decideEntry(
        recordReady: true,
        profileLoading: true,
        profileReady: false,
        accountSettled: true,
        signedIn: true,
        email: 'a@b.c',
        record: const EntryRecord(reconciledEmail: 'a@b.c'),
      ),
      EntryDestination.onboarding,
    );
  });

  test('checking a code stays on the current screen', () {
    expect(
      decideEntry(
        recordReady: true,
        profileLoading: false,
        profileReady: true,
        accountSettled: true,
        signedIn: false,
        email: null,
        record: const EntryRecord(hold: true, sync: EntryRecord.syncPending),
      ),
      EntryDestination.signingIn,
    );
  });

  test('a guest who stopped during onboarding resumes it', () {
    expect(_gate(guest: true), EntryDestination.onboarding);
  });

  test('a signed-in person with a finished profile opens home', () {
    expect(
      _gate(profileReady: true, signedIn: true, email: 'a@b.c', reconciled: 'a@b.c'),
      EntryDestination.home,
    );
  });

  test('a signed-in person waits until their account has been read', () {
    expect(
      _gate(signedIn: true, email: 'a@b.c'),
      EntryDestination.boot,
    );
  });

  test('a signed-in person without a profile continues onboarding', () {
    expect(
      _gate(signedIn: true, email: 'a@b.c', reconciled: 'a@b.c'),
      EntryDestination.onboarding,
    );
  });

  test('a failed sync does not open onboarding over a missing profile', () {
    expect(
      _gate(signedIn: true, email: 'a@b.c', sync: EntryRecord.syncFailed),
      EntryDestination.retry,
    );
  });

  test('an empty account takes the phone profile', () {
    expect(
      planProfile(local: phone, remote: null, source: 'none'),
      ProfileAction.uploadPhone,
    );
    expect(
      planProfile(local: phone, remote: phone, source: 'device'),
      ProfileAction.uploadPhone,
    );
  });

  test('a phone without a profile takes the account profile', () {
    expect(
      planProfile(local: null, remote: account, source: 'user'),
      ProfileAction.adoptAccount,
    );
  });

  test('the same profile does not ask', () {
    expect(
      planProfile(local: account, remote: account, source: 'user'),
      ProfileAction.unchanged,
    );
  });

  test('different profiles ask and do not imply a history choice', () {
    expect(
      planProfile(local: phone, remote: account, source: 'user'),
      ProfileAction.ask,
    );
  });

  test('phone history alone is uploaded and account history alone is kept', () {
    final SavedTraining local = _training('local');
    final SavedTraining remote = _training('remote');
    final HistoryPlan onlyPhone = planHistory(
      local: <SavedTraining>[local],
      remote: const <SavedTraining>[],
    );
    final HistoryPlan onlyAccount = planHistory(
      local: const <SavedTraining>[],
      remote: <SavedTraining>[remote],
    );
    expect(onlyPhone.ask, isFalse);
    expect(onlyAccount.ask, isFalse);
    expect(onlyPhone.phoneOnly.single.id, 'local');
    expect(onlyAccount.accountOnly.single.id, 'remote');
  });

  test('both histories ask, and the same ids do not', () {
    final SavedTraining shared = _training('shared');
    final SavedTraining extra = _training('extra');
    expect(
      planHistory(
        local: <SavedTraining>[shared],
        remote: <SavedTraining>[shared, extra],
      ).ask,
      isTrue,
    );
    expect(
      planHistory(
        local: <SavedTraining>[shared],
        remote: <SavedTraining>[shared],
      ).ask,
      isFalse,
    );
  });

  test('account history leaves the phone-only rows off the account', () {
    final HistoryPlan plan = planHistory(
      local: <SavedTraining>[_training('phone')],
      remote: <SavedTraining>[_training('account')],
    );
    final HistoryApply applied = applyHistory(HistoryChoice.account, plan);
    expect(applied.keep.single.id, 'account');
    expect(applied.upload, isEmpty);
    expect(applied.supersede, isFalse);
    expect(applied.archiveLocal.single.id, 'phone');
  });

  test('phone history archives the account rows instead of deleting them', () {
    final HistoryPlan plan = planHistory(
      local: <SavedTraining>[_training('phone', reps: 3)],
      remote: <SavedTraining>[_training('account', reps: 8)],
    );
    final HistoryApply applied = applyHistory(HistoryChoice.phone, plan);
    expect(applied.keep.single.id, 'phone');
    expect(applied.supersede, isTrue);
    expect(applied.keepIds, <String>['phone']);
    expect(applied.upload.single.exerciseReps, <int?>[3]);
  });

  test('merge preview is eleven when the phone adds one unique workout', () {
    final DateTime phoneDay = DateTime.utc(2026, 12, 9, 8);
    final List<SavedTraining> account = <SavedTraining>[
      for (var index = 0; index < 10; index += 1)
        _training(
          'account-$index',
          start: DateTime.utc(2026, 11, 22 + index, 8),
        ),
    ];
    final HistoryPlan plan = planHistory(
      local: <SavedTraining>[_training('phone-only', start: phoneDay)],
      remote: account,
    );
    expect(plan.phone.length, 1);
    expect(plan.phoneOnly.length, 1);
    expect(plan.mergedPreview.length, 11);
  });

  test('merge preview is ten when the phone workout is already on the account', () {
    final SavedTraining shared = _training(
      'same-id',
      start: DateTime.utc(2026, 12, 9, 8),
    );
    final List<SavedTraining> accountOnly = <SavedTraining>[
      for (var index = 0; index < 9; index += 1)
        _training(
          'account-$index',
          start: DateTime.utc(2026, 11, 22 + index, 8),
        ),
    ];
    final HistoryPlan plan = planHistory(
      local: <SavedTraining>[shared],
      remote: <SavedTraining>[shared, ...accountOnly],
    );
    expect(plan.phone.length, 1);
    expect(plan.phoneOnly, isEmpty);
    expect(plan.mergedPreview.length, 10);
  });

  test('account sessions ignore duplicate account rows for the same workout', () {
    final DateTime start = DateTime.utc(2026, 12, 9, 8);
    final List<SavedTraining> remote = <SavedTraining>[
      for (var index = 0; index < 8; index += 1)
        _training(
          'account-$index',
          start: DateTime.utc(2026, 11, 22 + index, 8),
        ),
      _training('account-a', start: start, reps: 5),
      _training('account-b', start: start, reps: 7, samples: 3),
      SavedTraining(
        id: 'deleted',
        startedAt: DateTime.utc(2026, 11, 1, 8),
        endedAt: DateTime.utc(2026, 11, 1, 8, 30),
        deletedAt: DateTime.utc(2026, 11, 2),
        exerciseReps: const <int?>[1],
        samples: const <HeartRateMeasurement>[],
      ),
    ];
    final HistoryPlan plan = planHistory(local: const <SavedTraining>[], remote: remote);
    expect(plan.accountSessions, hasLength(9));
    expect(plan.accountSessions.singleWhere((SavedTraining t) => t.startedAt == start).id, 'account-b');
  });

  test('merge preview is ten when the phone copy is the same session by time', () {
    final DateTime start = DateTime.utc(2026, 12, 9, 8);
    final List<SavedTraining> account = <SavedTraining>[
      for (var index = 0; index < 9; index += 1)
        _training(
          'account-$index',
          start: DateTime.utc(2026, 11, 22 + index, 8),
        ),
      _training('account-dec-9', start: start, reps: 5),
    ];
    final HistoryPlan plan = planHistory(
      local: <SavedTraining>[
        _training('phone-copy', start: start, reps: 8),
      ],
      remote: account,
    );
    expect(plan.phoneOnly.length, 1);
    expect(plan.mergedPreview.length, 10);
  });

  test('merge keeps both workouts, results and a single copy of a duplicate', () {
    final DateTime start = DateTime.utc(2026, 5, 1, 8);
    final SavedTraining phone = _training(
      'phone-copy',
      start: start,
      reps: 4,
      samples: 2,
    );
    final SavedTraining account = _training(
      'account-copy',
      start: start,
      reps: 9,
      samples: 10,
    );
    final SavedTraining other = _training(
      'other',
      start: DateTime.utc(2026, 6, 1, 8),
    );
    final List<SavedTraining> once = mergeTrainings(<SavedTraining>[
      phone,
      account,
      other,
    ]);
    final List<SavedTraining> twice = mergeTrainings(<SavedTraining>[
      ...once,
      account,
      phone,
    ]);
    expect(once.map((SavedTraining item) => item.id), <String>[
      'other',
      'account-copy',
    ]);
    expect(once.last.exerciseReps, <int?>[9]);
    expect(twice.map((SavedTraining item) => item.id), <String>[
      'other',
      'account-copy',
    ]);
  });

  test('the same training id is imported once', () {
    final SavedTraining thin = _training('same', samples: 1);
    final SavedTraining full = _training('same', samples: 5, reps: 6);
    final List<SavedTraining> merged = mergeTrainings(<SavedTraining>[
      thin,
      full,
      thin,
    ]);
    expect(merged, hasLength(1));
    expect(merged.single.samples, hasLength(5));
    expect(merged.single.exerciseReps, <int?>[6]);
  });

  test('guest and signed-out phones never upload account data', () {
    const EntryRecord guest = EntryRecord(guest: true);
    expect(guest.blocksTrainingUpload('a@b.c'), isTrue);
    expect(
      entryRecordBlocksAccountDataDownload(guest, 'a@b.c'),
      isTrue,
    );
    const EntryRecord fresh = EntryRecord();
    expect(fresh.blocksTrainingUpload(null), isTrue);
    expect(fresh.blocksTrainingUpload('a@b.c'), isTrue);
    const EntryRecord synced = EntryRecord(
      reconciledEmail: 'a@b.c',
      sync: EntryRecord.syncSynced,
    );
    expect(synced.blocksTrainingUpload('a@b.c'), isFalse);
    expect(
      entryRecordBlocksAccountDataDownload(synced, 'a@b.c'),
      isFalse,
    );
  });

  test('a held sync blocks an upload, including a repeat after a failure', () {
    const EntryRecord pending = EntryRecord(
      hold: true,
      historyPending: true,
      sync: EntryRecord.syncPending,
    );
    expect(pending.blocksTrainingUpload('a@b.c'), isTrue);
    const EntryRecord failed = EntryRecord(
      hold: true,
      sync: EntryRecord.syncFailed,
    );
    expect(failed.blocksTrainingUpload('a@b.c'), isTrue);
    expect(
      decideEntry(
        recordReady: true,
        profileLoading: false,
        profileReady: true,
        accountSettled: true,
        signedIn: true,
        email: 'a@b.c',
        record: pending,
      ),
      EntryDestination.historyChoice,
    );
  });

  test('profile and history choices stay independent', () {
    const EntryRecord profileFirst = EntryRecord(
      hold: true,
      profilePending: true,
      historyPending: true,
    );
    expect(
      decideEntry(
        recordReady: true,
        profileLoading: false,
        profileReady: true,
        accountSettled: true,
        signedIn: true,
        email: 'a@b.c',
        record: profileFirst,
      ),
      EntryDestination.profileChoice,
    );
    expect(
      decideEntry(
        recordReady: true,
        profileLoading: false,
        profileReady: true,
        accountSettled: true,
        signedIn: true,
        email: 'a@b.c',
        record: profileFirst.copyWith(profilePending: false),
      ),
      EntryDestination.historyChoice,
    );
  });
}

EntryDestination _gate({
  bool profileReady = false,
  bool guest = false,
  bool signedIn = false,
  String? email,
  String? reconciled,
  String sync = EntryRecord.syncLocal,
}) {
  return decideEntry(
    recordReady: true,
    profileLoading: false,
    profileReady: profileReady,
    accountSettled: true,
    signedIn: signedIn,
    email: email,
    record: EntryRecord(
      guest: guest,
      reconciledEmail: reconciled,
      sync: sync,
    ),
  );
}

SavedTraining _training(
  String id, {
  DateTime? start,
  int reps = 1,
  int samples = 0,
}) {
  final DateTime started = start ?? DateTime.utc(2026, 1, 1, 10);
  final List<HeartRateMeasurement> points = <HeartRateMeasurement>[];
  for (var index = 0; index < samples; index++) {
    points.add(
      HeartRateMeasurement(
        bpm: 120,
        timestamp: started.add(Duration(seconds: index)),
      ),
    );
  }
  return SavedTraining(
    id: id,
    startedAt: started,
    endedAt: started.add(const Duration(minutes: 20)),
    exerciseReps: <int?>[reps],
    samples: points,
  );
}
