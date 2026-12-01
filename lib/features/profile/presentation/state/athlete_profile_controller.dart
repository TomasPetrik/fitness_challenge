import 'dart:async';
import 'dart:io';

import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/profile/data/athlete_profile_store.dart';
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

  @override
  AthleteProfileState build() {
    unawaited(_restore());
    return const AthleteProfileLoading();
  }

  Future<void> _restore() async {
    final StoredAthleteProfile stored = await ref
        .read(athleteProfileStoreProvider)
        .load();
    if (!ref.mounted) {
      return;
    }
    state = switch (stored) {
      StoredAthleteReady(:final profile) => AthleteProfileReady(profile),
      StoredAthleteMissing(:final suggested) => AthleteProfileNeeded(
        suggested: suggested,
      ),
    };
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
