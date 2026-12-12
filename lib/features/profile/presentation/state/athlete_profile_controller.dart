import 'dart:async';
import 'dart:io';

import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/entry/account_data_sync.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/profile/data/athlete_profile_store.dart';
import 'package:fitness_challenge/features/profile/data/athlete_profile_sync.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final athleteProfileStoreProvider = Provider<AthleteProfileStore>((Ref ref) {
  return AthleteProfileStore(getApplicationDocumentsDirectory);
});

final athleteProfileProvider =
    NotifierProvider<AthleteProfileController, AthleteProfileState>(
      AthleteProfileController.new,
    );

sealed class AthleteProfileState {
  const AthleteProfileState();
}

final class AthleteProfileLoading extends AthleteProfileState {
  const AthleteProfileLoading();
}

final class AthleteProfileNeeded extends AthleteProfileState {
  const AthleteProfileNeeded({this.suggested = const <TrainingStandard>[]});

  final List<TrainingStandard> suggested;
}

final class AthleteProfileReady extends AthleteProfileState {
  const AthleteProfileReady(this.profile);

  final AthleteProfile profile;
}

class AthleteProfileController extends Notifier<AthleteProfileState> {
  Future<void> _pending = Future<void>.value();
  Future<void>? _restoreTask;
  AthleteProfile? _local;
  List<TrainingStandard> _suggested = const <TrainingStandard>[];

  @override
  AthleteProfileState build() {
    _restoreTask = _restore();
    return const AthleteProfileLoading();
  }

  /// Reads the server again after the device has registered.
  ///
  /// The first read can fail because it starts before registration. A profile
  /// the server already has then replaces the loading screen. An explicit
  /// empty answer is what opens onboarding.
  Future<void> syncFromServer() async {
    await (_restoreTask ?? Future<void>.value());
    if (!ref.mounted || state is! AthleteProfileLoading) {
      return;
    }
    await _pull(
      ref.read(athleteProfileStoreProvider),
      local: _local,
      suggested: _suggested,
      revealForm: true,
    );
  }

  Future<void> _restore() async {
    final AthleteProfileStore store = ref.read(athleteProfileStoreProvider);
    final StoredAthleteProfile stored = await store.load();
    if (!ref.mounted) {
      return;
    }
    switch (stored) {
      case StoredAthleteReady(:final profile):
        _local = profile;
        // The phone already finished onboarding. Show it, then send it.
        // A copy without weight still asks the server first, so an older file
        // does not cover a profile the server already has, and it is not
        // uploaded over that profile.
        if (profile.weightKg != null) {
          state = AthleteProfileReady(profile);
          return;
        }
        await _pull(
          store,
          local: profile,
          suggested: const <TrainingStandard>[],
          revealForm: false,
        );
      case StoredAthleteMissing(:final suggested):
        _suggested = suggested;
        await _pull(
          store,
          local: null,
          suggested: suggested,
          revealForm: false,
        );
    }
  }

  /// [revealForm] opens onboarding when the read fails and nothing is stored.
  /// The startup retry sets it, so the first failed read can stay blank.
  Future<void> _pull(
    AthleteProfileStore store, {
    required AthleteProfile? local,
    required List<TrainingStandard> suggested,
    required bool revealForm,
  }) async {
    final EntryRecord record = await ref.read(entryStoreProvider).load();
    final String? email = ref
        .read(accountControllerProvider)
        .asData
        ?.value
        ?.email;
    if (entryRecordBlocksAccountDataSync(record, email)) {
      if (!ref.mounted || state is AthleteProfileReady) {
        return;
      }
      if (local != null) {
        state = AthleteProfileReady(local);
        return;
      }
      if (revealForm) {
        state = AthleteProfileNeeded(suggested: suggested);
      }
      return;
    }
    if (record.hold) {
      if (!ref.mounted || state is AthleteProfileReady) {
        return;
      }
      if (local != null) {
        state = AthleteProfileReady(local);
        return;
      }
      if (revealForm) {
        state = AthleteProfileNeeded(suggested: suggested);
      }
      return;
    }
    final AthleteProfileSync sync = ref.read(athleteProfileSyncProvider);
    final AthleteProfile? remote;
    try {
      remote = await sync.download();
    } on Object {
      if (!ref.mounted || state is AthleteProfileReady) {
        return;
      }
      if (local != null) {
        state = AthleteProfileReady(local);
        return;
      }
      if (revealForm) {
        state = AthleteProfileNeeded(suggested: suggested);
      }
      return;
    }
    if (!ref.mounted || state is AthleteProfileReady) {
      return;
    }
    if (remote != null) {
      try {
        await store.save(remote);
      } on FileSystemException {
        // The profile can still be shown for this launch.
      }
      if (!ref.mounted || state is AthleteProfileReady) {
        return;
      }
      state = AthleteProfileReady(remote);
      return;
    }
    if (local != null) {
      state = AthleteProfileReady(local);
      return;
    }
    state = AthleteProfileNeeded(suggested: suggested);
  }

  /// Writes a finished onboarding form. Empty standards are ignored.
  Future<void> save(AthleteProfile profile) async {
    final AthleteProfile? next = _validated(profile);
    if (next == null) {
      return;
    }
    await _persist(next);
    if (!ref.mounted) {
      return;
    }
    state = AthleteProfileReady(next);
    unawaited(_uploadProfileWhenAllowed(next));
  }

  /// Shows [profile] on this phone without sending it to the account.
  Future<void> adopt(AthleteProfile profile) async {
    final AthleteProfile? next = _validated(profile);
    if (next == null) {
      return;
    }
    await _persist(next);
    if (!ref.mounted) {
      return;
    }
    state = AthleteProfileReady(next);
  }

  /// Sends [profile] to the account and shows it on this phone.
  /// Throws when the server does not take it.
  Future<void> publish(
    AthleteProfile profile, {
    required bool replaceUser,
    bool reportFailure = false,
  }) async {
    final AthleteProfile? next = _validated(profile);
    if (next == null) {
      return;
    }
    await _persist(next);
    if (ref.mounted) {
      state = AthleteProfileReady(next);
    }
    final EntryRecord record = await ref.read(entryStoreProvider).load();
    final String? email = ref
        .read(accountControllerProvider)
        .asData
        ?.value
        ?.email;
    if (entryRecordBlocksAccountDataSync(record, email)) {
      if (reportFailure) {
        throw StateError('profile_sync_blocked');
      }
      return;
    }
    await ref
        .read(athleteProfileSyncProvider)
        .upload(next, replaceUser: replaceUser, reportFailure: true);
  }

  /// A login finished while the first read was still waiting. Open the form
  /// instead of leaving the screen blank.
  void revealIfLoading() {
    if (state is AthleteProfileLoading) {
      state = AthleteProfileNeeded(suggested: _suggested);
    }
  }

  /// Removes the profile from this phone. The account copy is left alone.
  Future<void> clear() async {
    try {
      await ref.read(athleteProfileStoreProvider).delete();
    } on FileSystemException {
      // A missing file is already empty.
    }
    _local = null;
    if (!ref.mounted) {
      return;
    }
    state = const AthleteProfileNeeded();
  }

  /// Keeps age, sex, and resting heart rate in step with the heart-rate page.
  Future<void> applyHeartRate(HeartRateProfile heart) async {
    final AthleteProfileState current = state;
    if (current is! AthleteProfileReady) {
      return;
    }
    final AthleteProfile next = AthleteProfile(
      ageYears: clampHeartRateAge(heart.ageYears),
      sex: heart.sex,
      standards: current.profile.standards,
      weightKg: current.profile.weightKg,
      restingBpm: heart.restingBpm,
    );
    if (next == current.profile) {
      return;
    }
    state = AthleteProfileReady(next);
    try {
      await _persist(next);
    } on FileSystemException {
      return;
    }
    unawaited(_uploadProfileWhenAllowed(next));
  }

  Future<void> _uploadProfileWhenAllowed(AthleteProfile profile) async {
    final EntryRecord record = await ref.read(entryStoreProvider).load();
    final String? email = ref
        .read(accountControllerProvider)
        .asData
        ?.value
        ?.email;
    if (entryRecordBlocksAccountDataSync(record, email)) {
      return;
    }
    await ref
        .read(athleteProfileSyncProvider)
        .upload(profile, replaceUser: true);
  }

  AthleteProfile? _validated(AthleteProfile profile) {
    final List<TrainingStandard> standards = orderedStandards(
      profile.standards,
    );
    if (standards.isEmpty) {
      return null;
    }
    return AthleteProfile(
      ageYears: clampHeartRateAge(profile.ageYears),
      sex: profile.sex,
      standards: standards,
      weightKg: profile.weightKg,
      restingBpm: profile.restingBpm,
    );
  }

  Future<void> _persist(AthleteProfile profile) {
    final Future<void> write = _pending.then((_) async {
      if (!ref.mounted) {
        return;
      }
      await ref.read(athleteProfileStoreProvider).save(profile);
    });
    _pending = write.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return write;
  }
}
