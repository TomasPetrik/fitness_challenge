import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';

/// Where the app should open once the phone and the account have been read.
enum EntryDestination {
  boot,
  welcome,
  onboarding,
  home,
  profileChoice,
  historyChoice,
  retry,

  /// The code is being checked. Stay on the current screen.
  signingIn,
}

/// What to do with two athlete profiles. History is decided separately.
enum ProfileAction { unchanged, uploadPhone, adoptAccount, ask }

/// What the person picked for one side of a conflict.
enum ProfileChoice { account, phone }

enum HistoryChoice { account, phone, merge }

/// Saved on the phone so a restart continues the same step.
final class EntryRecord {
  const EntryRecord({
    this.guest = false,
    this.hold = false,
    this.profilePending = false,
    this.historyPending = false,
    this.reconciledEmail,
    this.sync = syncLocal,
    this.historyArchived = false,
  });

  static const String syncLocal = 'local';
  static const String syncSynced = 'synced';
  static const String syncPending = 'pending';
  static const String syncFailed = 'failed';

  /// The person chose to start without an account.
  final bool guest;

  /// Do not upload the phone copy until the person has chosen.
  final bool hold;

  final bool profilePending;
  final bool historyPending;

  /// Set after a signed-in sync finished, including "there was nothing to ask".
  final String? reconciledEmail;

  final String sync;
  final bool historyArchived;

  /// Training uploads and every other account-owned server write.
  bool blocksTrainingUpload(String? signedInEmail) {
    return entryRecordBlocksAccountDataSync(this, signedInEmail);
  }

  EntryRecord copyWith({
    bool? guest,
    bool? hold,
    bool? profilePending,
    bool? historyPending,
    String? reconciledEmail,
    bool clearReconciled = false,
    String? sync,
    bool? historyArchived,
  }) {
    return EntryRecord(
      guest: guest ?? this.guest,
      hold: hold ?? this.hold,
      profilePending: profilePending ?? this.profilePending,
      historyPending: historyPending ?? this.historyPending,
      reconciledEmail: clearReconciled
          ? null
          : (reconciledEmail ?? this.reconciledEmail),
      sync: sync ?? this.sync,
      historyArchived: historyArchived ?? this.historyArchived,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'guest': guest,
      'hold': hold,
      'profilePending': profilePending,
      'historyPending': historyPending,
      'reconciledEmail': reconciledEmail,
      'sync': sync,
      'historyArchived': historyArchived,
    };
  }

  static EntryRecord decode(Object? raw) {
    if (raw is! Map) {
      return const EntryRecord();
    }
    final Map<Object?, Object?> json = Map<Object?, Object?>.from(raw);
    final Object? email = json['reconciledEmail'];
    return EntryRecord(
      guest: json['guest'] == true,
      hold: json['hold'] == true,
      profilePending: json['profilePending'] == true,
      historyPending: json['historyPending'] == true,
      reconciledEmail: email is String && email.isNotEmpty ? email : null,
      sync: json['sync'] is String ? json['sync']! as String : syncLocal,
      historyArchived: json['historyArchived'] == true,
    );
  }
}

/// [source] is `user` when the profile belongs to the account, `device` when
/// it is only this phone's server copy, and `none` when nothing is stored.
ProfileAction planProfile({
  required AthleteProfile? local,
  required AthleteProfile? remote,
  required String source,
}) {
  final AthleteProfile? account = source == 'user' ? remote : null;
  if (account == null) {
    return local == null ? ProfileAction.unchanged : ProfileAction.uploadPhone;
  }
  if (local == null) {
    return ProfileAction.adoptAccount;
  }
  if (local == account) {
    return ProfileAction.unchanged;
  }
  return ProfileAction.ask;
}

/// Reads from the account (guest/local-only phones never download user data).
bool entryRecordBlocksAccountDataDownload(
  EntryRecord record,
  String? signedInEmail,
) {
  if (record.guest) {
    return true;
  }
  if (signedInEmail == null || signedInEmail.isEmpty) {
    return true;
  }
  if (record.reconciledEmail != null &&
      record.reconciledEmail != signedInEmail) {
    return true;
  }
  return false;
}

/// Uploads and two-way sync while a conflict is open or before reconcile finishes.
bool entryRecordBlocksAccountDataSync(
  EntryRecord record,
  String? signedInEmail,
) {
  if (record.guest) {
    return true;
  }
  if (signedInEmail == null || signedInEmail.isEmpty) {
    return true;
  }
  if (record.hold) {
    return true;
  }
  if (record.reconciledEmail != signedInEmail) {
    return true;
  }
  return false;
}

/// Visible trainings on the phone and on the account, split by id.
final class HistoryPlan {
  const HistoryPlan({
    required this.phone,
    required this.accountOnly,
    required this.phoneOnly,
    required this.shared,
    required this.accountSessions,
  });

  final List<SavedTraining> phone;
  final List<SavedTraining> accountOnly;
  final List<SavedTraining> phoneOnly;
  final List<SavedTraining> shared;

  /// Visible account workouts, one row per session (same rules as merge).
  final List<SavedTraining> accountSessions;

  /// Both sides have history and the account has workouts this phone lacks.
  bool get ask => phone.isNotEmpty && accountOnly.isNotEmpty;

  /// Resulting history after merge (same rules as [applyHistory] for merge).
  List<SavedTraining> get mergedPreview =>
      applyHistory(HistoryChoice.merge, this).keep;
}

HistoryPlan planHistory({
  required List<SavedTraining> local,
  required List<SavedTraining> remote,
}) {
  final List<SavedTraining> phone = _visible(local);
  final List<SavedTraining> account = _visible(remote);
  final List<SavedTraining> accountSessions = mergeTrainings(account);
  final Set<String> phoneIds = <String>{for (final item in phone) item.id};
  final Set<String> accountIds = <String>{for (final item in account) item.id};
  return HistoryPlan(
    phone: phone,
    accountSessions: accountSessions,
    accountOnly: <SavedTraining>[
      for (final item in account)
        if (!phoneIds.contains(item.id)) item,
    ],
    phoneOnly: <SavedTraining>[
      for (final item in phone)
        if (!accountIds.contains(item.id)) item,
    ],
    shared: <SavedTraining>[
      for (final item in phone)
        if (accountIds.contains(item.id)) item,
    ],
  );
}

/// The local list after a choice, the ids to archive on the account, and
/// the rows to upload. Account rows are never hard-deleted.
final class HistoryApply {
  const HistoryApply({
    required this.keep,
    required this.dropLocalIds,
    required this.archiveLocal,
    required this.supersede,
    required this.keepIds,
    required this.upload,
  });

  final List<SavedTraining> keep;
  final Set<String> dropLocalIds;
  final List<SavedTraining> archiveLocal;
  final bool supersede;
  final List<String> keepIds;
  final List<SavedTraining> upload;
}

HistoryApply applyHistory(HistoryChoice choice, HistoryPlan plan) {
  switch (choice) {
    case HistoryChoice.account:
      final List<SavedTraining> keep = plan.accountSessions;
      final Set<String> keepIds = <String>{
        for (final SavedTraining item in keep) item.id,
      };
      return HistoryApply(
        keep: keep,
        dropLocalIds: <String>{
          for (final SavedTraining item in plan.phone)
            if (!keepIds.contains(item.id)) item.id,
        },
        archiveLocal: <SavedTraining>[
          for (final SavedTraining item in plan.phone)
            if (!keepIds.contains(item.id)) item,
        ],
        supersede: false,
        keepIds: const <String>[],
        upload: const <SavedTraining>[],
      );
    case HistoryChoice.phone:
      return HistoryApply(
        keep: plan.phone,
        dropLocalIds: const <String>{},
        archiveLocal: const <SavedTraining>[],
        supersede: true,
        keepIds: <String>[for (final item in plan.phone) item.id],
        upload: plan.phone,
      );
    case HistoryChoice.merge:
      final List<SavedTraining> merged = mergeTrainings(<SavedTraining>[
        ...plan.shared,
        ...plan.phoneOnly,
        ...plan.accountOnly,
      ]);
      final Set<String> mergedIds = <String>{
        for (final item in merged) item.id,
      };
      return HistoryApply(
        keep: merged,
        dropLocalIds: <String>{
          for (final item in plan.phone)
            if (!mergedIds.contains(item.id)) item.id,
        },
        archiveLocal: const <SavedTraining>[],
        supersede: true,
        keepIds: mergedIds.toList(),
        upload: merged,
      );
  }
}

/// One row per id, then one row per real duplicate (same start, end and kind).
/// The richer copy wins. Running it again does not add rows.
List<SavedTraining> mergeTrainings(List<SavedTraining> rows) {
  final Map<String, SavedTraining> byId = <String, SavedTraining>{};
  for (final SavedTraining row in rows) {
    if (row.isDeleted) {
      continue;
    }
    final SavedTraining? existing = byId[row.id];
    byId[row.id] = existing == null ? row : richerTraining(existing, row);
  }
  final Map<String, SavedTraining> byPrint = <String, SavedTraining>{};
  for (final SavedTraining row in byId.values) {
    final String key = trainingFingerprint(row);
    final SavedTraining? existing = byPrint[key];
    byPrint[key] = existing == null ? row : richerTraining(existing, row);
  }
  final List<SavedTraining> merged = byPrint.values.toList()
    ..sort(
      (SavedTraining a, SavedTraining b) => b.startedAt.compareTo(a.startedAt),
    );
  return merged;
}

String trainingFingerprint(SavedTraining training) {
  String stamp(DateTime value) {
    final DateTime utc = value.toUtc();
    final String text = utc.toIso8601String();
    return text.length >= 19 ? text.substring(0, 19) : text;
  }

  return '${stamp(training.startedAt)}|${stamp(training.endedAt)}|${training.kind.name}';
}

SavedTraining richerTraining(SavedTraining left, SavedTraining right) {
  final int score = _richness(right) - _richness(left);
  if (score != 0) {
    return score > 0 ? right : left;
  }
  return left.id.compareTo(right.id) <= 0 ? left : right;
}

int _richness(SavedTraining training) {
  return training.samples.length * 1000 +
      training.exerciseReps.length * 10 +
      _filledSets(training) +
      training.exerciseWeights.length +
      training.effortSpans.length;
}

int _filledSets(SavedTraining training) {
  var count = 0;
  for (final List<int?> row in training.exerciseSetReps) {
    for (final int? reps in row) {
      if (reps != null) {
        count += 1;
      }
    }
  }
  return count;
}

EntryDestination decideEntry({
  required bool recordReady,
  required bool profileLoading,
  required bool profileReady,
  required bool accountSettled,
  required bool signedIn,
  required String? email,
  required EntryRecord record,
}) {
  if (!recordReady) {
    return profileReady ? EntryDestination.home : EntryDestination.boot;
  }
  if (profileLoading) {
    if (!record.hold &&
        signedIn &&
        email != null &&
        record.reconciledEmail == email) {
      return EntryDestination.onboarding;
    }
    return EntryDestination.boot;
  }
  if (record.hold && record.profilePending) {
    return EntryDestination.profileChoice;
  }
  if (record.hold && record.historyPending) {
    return EntryDestination.historyChoice;
  }
  if (record.hold && record.sync == EntryRecord.syncFailed) {
    return EntryDestination.retry;
  }
  if (record.hold) {
    return EntryDestination.signingIn;
  }
  // A profile left on this phone by the old device sync is not a choice.
  // Home opens only after the person continues without an account, or signs in.
  if (profileReady && (signedIn || record.guest)) {
    return EntryDestination.home;
  }
  if (!accountSettled) {
    return EntryDestination.boot;
  }
  if (signedIn && record.sync == EntryRecord.syncFailed) {
    return EntryDestination.retry;
  }
  if (signedIn && record.reconciledEmail != email) {
    return EntryDestination.boot;
  }
  if (record.guest || signedIn) {
    return EntryDestination.onboarding;
  }
  return EntryDestination.welcome;
}

List<SavedTraining> _visible(List<SavedTraining> rows) {
  return <SavedTraining>[
    for (final SavedTraining row in rows)
      if (!row.isDeleted) row,
  ];
}
