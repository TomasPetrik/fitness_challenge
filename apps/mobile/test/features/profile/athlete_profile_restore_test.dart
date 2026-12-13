import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/profile/data/athlete_profile_store.dart';
import 'package:fitness_challenge/features/profile/data/athlete_profile_sync.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const AthleteProfile remote = AthleteProfile(
    ageYears: 34,
    sex: Sex.female,
    standards: <TrainingStandard>[TrainingStandard.gold],
    weightKg: 61,
  );

  test('a server profile is shown when the phone has none', () async {
    final _MemoryStore store = _MemoryStore();
    final _ScriptedSync sync = _ScriptedSync(remote);
    final ProviderContainer container = _container(store, sync);
    addTearDown(container.dispose);

    await container.read(athleteProfileProvider.notifier).syncFromServer();

    expect(_profile(container), remote);
    expect(store.saved, remote);
    expect(sync.uploads, isEmpty);
  });

  test(
    'the startup retry still opens a profile the first read missed',
    () async {
      final _MemoryStore store = _MemoryStore();
      final _ScriptedSync sync = _ScriptedSync(remote, failures: 1);
      final ProviderContainer container = _container(store, sync);
      addTearDown(container.dispose);

      container.read(athleteProfileProvider);
      await container.read(athleteProfileProvider.notifier).syncFromServer();

      expect(_profile(container), remote);
      expect(sync.downloads, 2);
    },
  );

  test('an older phone profile does not overwrite the server copy', () async {
    const AthleteProfile local = AthleteProfile(
      ageYears: 30,
      sex: Sex.male,
      standards: <TrainingStandard>[TrainingStandard.bronze],
    );
    final _MemoryStore store = _MemoryStore(local);
    final _ScriptedSync sync = _ScriptedSync(remote);
    final ProviderContainer container = _container(store, sync);
    addTearDown(container.dispose);

    await container.read(athleteProfileProvider.notifier).syncFromServer();

    expect(_profile(container), remote);
    expect(store.saved, remote);
    expect(sync.uploads, isEmpty);
  });
}

AthleteProfile? _profile(ProviderContainer container) {
  final AthleteProfileState state = container.read(athleteProfileProvider);
  return state is AthleteProfileReady ? state.profile : null;
}

ProviderContainer _container(_MemoryStore store, AthleteProfileSync sync) {
  return ProviderContainer(
    overrides: [
      athleteProfileStoreProvider.overrideWithValue(store),
      athleteProfileSyncProvider.overrideWithValue(sync),
    ],
  );
}

class _ScriptedSync implements AthleteProfileSync {
  _ScriptedSync(this.profile, {this.failures = 0});

  final AthleteProfile? profile;
  int failures;
  int downloads = 0;
  final List<AthleteProfile> uploads = <AthleteProfile>[];

  @override
  Future<AthleteProfile?> download() async {
    downloads++;
    if (failures > 0) {
      failures--;
      throw StateError('offline');
    }
    return profile;
  }

  @override
  Future<void> upload(
    AthleteProfile profile, {
    bool replaceUser = false,
    bool reportFailure = false,
  }) async {
    uploads.add(profile);
  }
}

class _MemoryStore extends AthleteProfileStore {
  _MemoryStore([this.initial]) : super(() async => throw StateError('disk'));

  AthleteProfile? initial;
  AthleteProfile? saved;

  @override
  Future<StoredAthleteProfile> load() async {
    final AthleteProfile? stored = initial;
    if (stored == null) {
      return const StoredAthleteMissing();
    }
    return StoredAthleteReady(stored);
  }

  @override
  Future<void> save(AthleteProfile profile) async {
    saved = profile;
  }
}
