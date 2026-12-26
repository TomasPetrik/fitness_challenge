import 'dart:async';

import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/backend/data/fitness_api.dart';
import 'package:fitness_challenge/features/backend/data/pending_plan_upload.dart';
import 'package:fitness_challenge/features/backend/data/settings_sync.dart';
import 'package:fitness_challenge/features/backend/data/training_plan_sync.dart';
import 'package:fitness_challenge/features/backend/data/training_upload_outcome.dart';
import 'package:fitness_challenge/features/entry/data/entry_history_compute.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/entry/domain/entry_sync_failure.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/premium/data/program_reading_store.dart';
import 'package:fitness_challenge/features/premium/program_reading_providers.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/training_program/data/program_calendar_store.dart';
import 'package:fitness_challenge/features/training_program/data/program_inputs_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final entryRecordProvider =
    AsyncNotifierProvider<EntryRecordController, EntryRecord>(
      EntryRecordController.new,
    );

class EntryRecordController extends AsyncNotifier<EntryRecord> {
  @override
  Future<EntryRecord> build() {
    return ref.read(entryStoreProvider).load();
  }

  Future<void> write(EntryRecord record) async {
    await ref.read(entryStoreProvider).save(record);
    state = AsyncData<EntryRecord>(record);
  }
}

/// The account and phone copies shown on the choice screens.
class SyncPreview {
  const SyncPreview({
    this.phoneProfile,
    this.accountProfile,
    this.history = const HistoryPlan(
      phone: <SavedTraining>[],
      accountOnly: <SavedTraining>[],
      phoneOnly: <SavedTraining>[],
      shared: <SavedTraining>[],
      accountSessions: <SavedTraining>[],
    ),
    this.error = false,
  });

  final AthleteProfile? phoneProfile;
  final AthleteProfile? accountProfile;
  final HistoryPlan history;
  final bool error;
}

class SyncPreviewController extends Notifier<SyncPreview?> {
  @override
  SyncPreview? build() => null;

  void show(SyncPreview? value) => state = value;
}

final syncPreviewProvider =
    NotifierProvider<SyncPreviewController, SyncPreview?>(
      SyncPreviewController.new,
    );

final entryDestinationProvider = Provider<EntryDestination>((Ref ref) {
  final AsyncValue<EntryRecord> record = ref.watch(entryRecordProvider);
  final AthleteProfileState profile = ref.watch(athleteProfileProvider);
  final AsyncValue<AccountSession?> account = ref.watch(
    accountControllerProvider,
  );
  return decideEntry(
    recordReady: record.hasValue || record.hasError,
    profileLoading: profile is AthleteProfileLoading,
    profileReady: profile is AthleteProfileReady,
    accountSettled: account.hasValue || account.hasError,
    signedIn: account.asData?.value != null,
    email: account.asData?.value?.email,
    record: record.asData?.value ?? const EntryRecord(),
  );
});

final entryFlowProvider = Provider<EntryFlow>((Ref ref) {
  return EntryFlow(ref);
});

/// Moves a guest phone onto an account without overwriting either side
/// until the person chooses.
class EntryFlow {
  EntryFlow(this._ref);

  final Ref _ref;

  Future<void> chooseGuest() async {
    final EntryRecord current = await _current();
    await _write(
      current.copyWith(guest: true, sync: EntryRecord.syncLocal, hold: false),
    );
  }

  /// Undo guest entry before the athlete profile is saved.
  Future<void> abandonGuest() async {
    final EntryRecord current = await _current();
    if (!current.guest) {
      return;
    }
    final AthleteProfileState profile = _ref.read(athleteProfileProvider);
    if (profile is AthleteProfileReady) {
      return;
    }
    await _write(current.copyWith(guest: false));
  }

  Future<void> holdForSignIn() async {
    final EntryRecord current = await _current();
    if (current.reconciledEmail != null) {
      await _files()?.erase();
      _ref.invalidate(trainingHistoryProvider);
      _ref.invalidate(trainingHistorySummariesProvider);
      _ref.invalidate(trainingHistoryCardExtrasProvider);
    }
    _ref.read(syncPreviewProvider.notifier).show(null);
    await _write(
      current.copyWith(
        hold: true,
        sync: EntryRecord.syncPending,
        profilePending: false,
        historyPending: false,
        clearReconciled: true,
      ),
    );
  }

  Future<void> releaseHold() async {
    final EntryRecord current = await _current();
    if (!current.hold) {
      return;
    }
    await _write(
      current.copyWith(
        hold: false,
        profilePending: false,
        historyPending: false,
        sync: current.reconciledEmail == null
            ? EntryRecord.syncLocal
            : EntryRecord.syncSynced,
      ),
    );
  }

  /// Reads the account and the phone. Uploads only when one side is empty.
  Future<void> reconcile() async {
    final AccountSession? session = _ref
        .read(accountControllerProvider)
        .asData
        ?.value;
    if (session == null) {
      await releaseHold();
      return;
    }
    final EntryRecord current = await _current();
    if (!current.hold && current.reconciledEmail == session.email) {
      return;
    }
    await _write(
      current.copyWith(hold: true, sync: EntryRecord.syncPending, guest: false),
    );
    final SyncPreview? priorPreview = _ref.read(syncPreviewProvider);
    if (priorPreview != null && priorPreview.error) {
      _ref
          .read(syncPreviewProvider.notifier)
          .show(
            SyncPreview(
              phoneProfile: priorPreview.phoneProfile,
              accountProfile: priorPreview.accountProfile,
              history: priorPreview.history,
            ),
          );
    }
    try {
      final RemoteProfile remote = await _ref
          .read(fitnessApiProvider)
          .downloadProfileReport();
      final AthleteProfile? phoneProfile =
          _phoneProfile() ??
          (remote.source == 'device' ? remote.profile : null);
      final AthleteProfile? accountProfile = remote.source == 'user'
          ? remote.profile
          : null;
      await pullAppSettingsFromAccount(_ref);
      await _ref.read(trainingPlanSyncProvider).pullFromAccount();
      if (accountProfile != null) {
        await _ref.read(athleteProfileProvider.notifier).adopt(accountProfile);
      }
      final List<SavedTraining> local = await _ref
          .read(localTrainingHistoryRepositoryProvider)
          .loadAll();
      final AccountTrainings account = await _ref
          .read(fitnessApiProvider)
          .download();
      final HistoryPlan history = await planHistoryInBackground(
        local: local,
        remote: account.trainings,
      );
      final bool askHistory = history.ask;
      _ref
          .read(syncPreviewProvider.notifier)
          .show(
            SyncPreview(
              phoneProfile: phoneProfile,
              accountProfile: accountProfile,
              history: history,
            ),
          );
      if (!askHistory) {
        await _applyQuietHistory(history, account.digests);
        await _publishPhoneProfileIfNeeded(
          accountProfile: accountProfile,
          phoneProfile: phoneProfile,
        );
      }
      if (phoneProfile == null && remote.source != 'user') {
        _ref.read(athleteProfileProvider.notifier).revealIfLoading();
      }
      await _write(
        (await _current()).copyWith(
          hold: askHistory,
          profilePending: false,
          historyPending: askHistory,
          reconciledEmail: session.email,
          sync: askHistory ? EntryRecord.syncPending : EntryRecord.syncSynced,
          guest: false,
        ),
      );
      if (!askHistory) {
        _sendPhonePlans();
      }
    } on Object catch (error, stack) {
      final String detail = formatEntrySyncFailure(error, stack);
      assert(() {
        // ignore: avoid_print
        print('entry reconcile failed: $detail\n$stack');
        return true;
      }());
      await _write(
        (await _current()).copyWith(hold: true, sync: EntryRecord.syncFailed),
      );
      final SyncPreview? preview = _ref.read(syncPreviewProvider);
      _ref
          .read(syncPreviewProvider.notifier)
          .show(
            SyncPreview(
              phoneProfile: preview?.phoneProfile,
              accountProfile: preview?.accountProfile,
              history:
                  preview?.history ??
                  const HistoryPlan(
                    phone: <SavedTraining>[],
                    accountOnly: <SavedTraining>[],
                    phoneOnly: <SavedTraining>[],
                    shared: <SavedTraining>[],
                    accountSessions: <SavedTraining>[],
                  ),
              error: true,
            ),
          );
    }
  }

  Future<void> chooseProfile(ProfileChoice choice) async {
    final SyncPreview? preview = _ref.read(syncPreviewProvider);
    if (preview == null) {
      await reconcile();
      return;
    }
    if (choice == ProfileChoice.account) {
      final AthleteProfile? account = preview.accountProfile;
      if (account != null) {
        await _ref.read(athleteProfileProvider.notifier).adopt(account);
      }
    } else {
      final AthleteProfile? phone = preview.phoneProfile ?? _phoneProfile();
      if (phone != null) {
        await _ref
            .read(athleteProfileProvider.notifier)
            .publish(phone, replaceUser: true);
      }
    }
    final EntryRecord current = await _current();
    final bool historyLeft = current.historyPending;
    await _write(
      current.copyWith(
        profilePending: false,
        hold: historyLeft,
        sync: historyLeft ? EntryRecord.syncPending : EntryRecord.syncSynced,
      ),
    );
  }

  Future<void> chooseHistory(HistoryChoice choice) async {
    final SyncPreview? preview = _ref.read(syncPreviewProvider);
    if (preview == null) {
      await reconcile();
      return;
    }
    final AccountTrainings remote = await _ref
        .read(fitnessApiProvider)
        .download();
    final List<SavedTraining> local = await _ref
        .read(localTrainingHistoryRepositoryProvider)
        .loadAll();
    final HistoryPlan history = await planHistoryInBackground(
      local: local,
      remote: remote.trainings,
    );
    final HistoryApply applied = applyHistory(choice, history);
    final Map<String, String?> accountCopies = {
      for (final SavedTraining training in history.accountOnly)
        training.id: remote.digests[training.id],
    };
    final LocalTrainingHistoryRepository? files = _files();
    if (files != null) {
      await files.applyHistoryChoice(
        archiveLocal: applied.archiveLocal,
        dropLocalIds: applied.dropLocalIds,
        keep: applied.keep,
        accountCopies: accountCopies,
      );
    }
    if (applied.supersede) {
      await _ref.read(fitnessApiProvider).supersede(applied.keepIds);
    }
    await _uploadHistory(<SavedTraining>[
      for (final SavedTraining training in applied.upload)
        if (!accountCopies.containsKey(training.id)) training,
    ]);
    await _write(
      (await _current()).copyWith(
        historyPending: false,
        hold: false,
        sync: EntryRecord.syncSynced,
        reconciledEmail: _ref
            .read(accountControllerProvider)
            .asData
            ?.value
            ?.email,
      ),
    );
    _sendPhonePlans();
    final SyncPreview? after = preview;
    if (after != null) {
      await _publishPhoneProfileIfNeeded(
        accountProfile: after.accountProfile,
        phoneProfile: after.phoneProfile ?? _phoneProfile(),
      );
    }
    _ref.invalidate(trainingHistoryProvider);
    _ref.invalidate(trainingHistorySummariesProvider);
    _ref.invalidate(trainingHistoryCardExtrasProvider);
  }

  /// A plan set before the sign-in goes to an account that has none.
  void _sendPhonePlans() {
    unawaited(_ref.read(trainingPlanSyncProvider).sync(force: true));
  }

  /// Sends the last changes of the training plan. False when the account does
  /// not have them, so [leave] would lose them.
  Future<bool> savePlansToAccount() {
    return _ref.read(trainingPlanSyncProvider).flush();
  }

  /// Signs out and removes this phone's copy of the account.
  Future<void> leave({
    bool deleteAccount = false,
    bool everywhere = false,
  }) async {
    if (deleteAccount) {
      await _ref.read(accountControllerProvider.notifier).deleteAccount();
    } else if (everywhere) {
      await _ref.read(accountControllerProvider.notifier).signOutEverywhere();
    } else {
      await _ref.read(accountControllerProvider.notifier).signOut();
    }
    await _erasePhone();
  }

  Future<void> _erasePhone() async {
    await _ref.read(athleteProfileProvider.notifier).clear();
    await _files()?.erase();
    // The calculator keeps sex, body weight, and lifts of the same person.
    await _ref.read(programInputsStoreProvider).delete();
    _ref.invalidate(storedProgramInputsProvider);
    await _ref.read(programCalendarStoreProvider).delete();
    _ref.invalidate(programCalendarProvider);
    await _ref.read(programReadingStoreProvider).delete();
    _ref.invalidate(programReadingProvider);
    _ref.read(programReaderProvider.notifier).close();
    await _ref.read(pendingPlanUploadProvider).clear();
    _ref.read(syncPreviewProvider.notifier).show(null);
    await _write(const EntryRecord());
    _ref.invalidate(trainingHistoryProvider);
    _ref.invalidate(trainingHistorySummariesProvider);
    _ref.invalidate(trainingHistoryCardExtrasProvider);
  }

  Future<void> _publishPhoneProfileIfNeeded({
    required AthleteProfile? accountProfile,
    required AthleteProfile? phoneProfile,
  }) async {
    if (accountProfile != null) {
      return;
    }
    final AthleteProfile? phone = phoneProfile ?? _phoneProfile();
    if (phone == null) {
      return;
    }
    await _ref
        .read(athleteProfileProvider.notifier)
        .publish(phone, replaceUser: true);
  }

  /// Sends trainings of this phone. An accepted one is not sent again.
  Future<void> _uploadHistory(List<SavedTraining> trainings) async {
    if (trainings.isEmpty) {
      return;
    }
    final LocalTrainingHistoryRepository? files = _files();
    final Map<String, int?> revisions = <String, int?>{
      for (final SavedTraining training in trainings)
        training.id: await files?.revisionOf(training.id),
    };
    final List<TrainingUploadOutcome> outcomes = await _ref
        .read(fitnessApiProvider)
        .upload(trainings);
    for (final TrainingUploadOutcome outcome in outcomes) {
      final int? revision = revisions[outcome.id];
      if (files != null && revision != null && outcome.accepted) {
        await files.markSynced(
          outcome.id,
          revision,
          serverUpdatedAt: outcome.updatedAt,
        );
      }
    }
  }

  Future<void> _applyQuietHistory(
    HistoryPlan history,
    Map<String, String> digests,
  ) async {
    final LocalTrainingHistoryRepository? files = _files();
    if (history.phoneOnly.isNotEmpty && history.accountOnly.isEmpty) {
      await _uploadHistory(history.phoneOnly);
      return;
    }
    if (history.phone.isEmpty &&
        history.accountOnly.isNotEmpty &&
        files != null) {
      for (final SavedTraining training in history.accountOnly) {
        await files.applyRemote(training, fingerprint: digests[training.id]);
      }
    }
  }

  AthleteProfile? _phoneProfile() {
    final AthleteProfileState state = _ref.read(athleteProfileProvider);
    if (state is AthleteProfileReady) {
      return state.profile;
    }
    return null;
  }

  LocalTrainingHistoryRepository? _files() {
    final Object repo = _ref.read(localTrainingHistoryRepositoryProvider);
    if (repo is LocalTrainingHistoryRepository) {
      return repo;
    }
    return null;
  }

  Future<EntryRecord> _current() async {
    final AsyncValue<EntryRecord> value = _ref.read(entryRecordProvider);
    if (value.hasValue) {
      return value.requireValue;
    }
    return _ref.read(entryStoreProvider).load();
  }

  Future<void> _write(EntryRecord record) {
    return _ref.read(entryRecordProvider.notifier).write(record);
  }
}
