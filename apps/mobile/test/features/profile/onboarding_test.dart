import 'package:fitness_challenge/app/app.dart';
import 'package:fitness_challenge/app/locale/locale_controller.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/backend/app_startup.dart';
import 'package:fitness_challenge/features/device/device_providers.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/entry/presentation/welcome_page.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/profile/data/athlete_profile_store.dart';
import 'package:fitness_challenge/features/profile/data/athlete_profile_sync.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/pages/onboarding_page.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../heart_rate_monitor/fake_heart_rate_repository.dart';
import '../history/memory_local_history.dart';

void main() {
  testWidgets('onboarding sets max heart rate and the dashboard standards', (
    WidgetTester tester,
  ) async {
    final _MemoryAthleteStore store = _MemoryAthleteStore();
    await _pumpApp(tester, store: store);

    expect(find.textContaining('maximum heart rate'), findsOneWidget);
    expect(find.text('FITNESS CHALLENGE GOLD'), findsNothing);

    await tester.enterText(find.byKey(OnboardingPage.ageFieldKey), '40');
    await tester.enterText(find.byKey(OnboardingPage.weightFieldKey), '62');
    await tester.pump();
    await tester.tap(find.text('Female'));
    await tester.pump();
    expect(find.text('171'), findsOneWidget);

    await tester.tap(find.text('BRONZE'));
    await tester.pump();
    await tester.tap(find.text('GOLD'));
    await tester.pump();
    await tester.ensureVisible(find.text('CONTINUE'));
    await tester.tap(find.text('CONTINUE'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(store.profile?.sex, Sex.female);
    expect(store.profile?.standards, <TrainingStandard>[
      TrainingStandard.bronze,
      TrainingStandard.gold,
    ]);

    expect(find.text('FITNESS CHALLENGE GOLD'), findsOneWidget);
    expect(find.text('FITNESS CHALLENGE BRONZE'), findsOneWidget);
    expect(find.text('FITNESS CHALLENGE SILVER'), findsNothing);
    expect(find.text('EMOM'), findsOneWidget);
  });

  testWidgets('settings reopen the saved profile', (WidgetTester tester) async {
    await _pumpApp(
      tester,
      store: _MemoryAthleteStore(
        initial: const AthleteProfile(
          ageYears: 30,
          sex: Sex.male,
          standards: <TrainingStandard>[
            TrainingStandard.bronze,
            TrainingStandard.silver,
            TrainingStandard.gold,
          ],
          weightKg: 80,
        ),
      ),
    );

    await tester.tap(find.text('SETTINGS').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    GoRouter.of(
      tester.element(find.text('SETTINGS').last),
    ).push('/onboarding?edit=1');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final TextField age = tester.widget<TextField>(
      find.byKey(OnboardingPage.ageFieldKey),
    );
    expect(age.controller?.text, '30');
    expect(find.text('SAVE'), findsOneWidget);
    expect(find.byIcon(Icons.check_box), findsNWidgets(4));

    await tester.ensureVisible(find.text('SAVE'));
    await tester.tap(find.text('SAVE'));
    await tester.pumpAndSettle();

    expect(find.text('SAVE').hitTestable(), findsNothing);
    expect(find.text('SETTINGS').hitTestable(), findsWidgets);
  });

  testWidgets('a profile stored for this device opens the four tabs', (
    WidgetTester tester,
  ) async {
    const AthleteProfile remote = AthleteProfile(
      ageYears: 34,
      sex: Sex.female,
      standards: <TrainingStandard>[TrainingStandard.gold],
      weightKg: 61,
    );
    final _MemoryAthleteStore store = _MemoryAthleteStore();
    final _FixedSync sync = _FixedSync(remote);
    await _pumpApp(tester, store: store, sync: sync);

    for (var attempt = 0; attempt < 40; attempt++) {
      if (sync.downloads >= 1 &&
          find.text('TRAINING').hitTestable().evaluate().isNotEmpty) {
        break;
      }
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(sync.downloads, 1);
    expect(store.profile, remote);
    expect(find.text('CONTINUE').hitTestable(), findsNothing);
    expect(find.text('TRAINING').hitTestable(), findsWidgets);
    expect(find.text('EXERCISES').hitTestable(), findsWidgets);
    expect(find.text('HISTORY').hitTestable(), findsWidgets);
    expect(find.text('SETTINGS').hitTestable(), findsWidgets);
    expect(find.text('FITNESS CHALLENGE GOLD').hitTestable(), findsOneWidget);
  });
}

const _syncTestEmail = 'athlete@fitness.test';

Future<void> _pumpApp(
  WidgetTester tester, {
  required _MemoryAthleteStore store,
  AthleteProfileSync? sync,
}) async {
  final repository = FakeHeartRateRepository();
  addTearDown(repository.close);
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final _MemoryEntryStore entryStore = _MemoryEntryStore();
  if (sync != null) {
    entryStore.record = const EntryRecord(reconciledEmail: _syncTestEmail);
  } else if (store.initial != null) {
    entryStore.record = const EntryRecord(guest: true);
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        heartRateRepositoryProvider.overrideWithValue(repository),
        installationIdProvider.overrideWith((Ref ref) async => 'installation'),
        appVersionProvider.overrideWith((Ref ref) async => '1.0.0 (1)'),
        appBootstrapProvider.overrideWith((Ref ref) => () async {}),
        accountControllerProvider.overrideWith(
          sync != null ? _SignedInAccount.new : _SignedOutAccount.new,
        ),
        entryStoreProvider.overrideWithValue(entryStore),
        localeProvider.overrideWith(_EnglishLocale.new),
        athleteProfileStoreProvider.overrideWithValue(store),
        if (sync == null)
          athleteProfileProvider.overrideWith(
            () => _StoreAthleteProfile(store),
          ),
        if (sync != null) athleteProfileSyncProvider.overrideWithValue(sync),
        localTrainingHistoryRepositoryProvider.overrideWithValue(
          MemoryLocalTrainingHistoryRepository(),
        ),
      ],
      child: const FitnessChallengeApp(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  final ProviderContainer container = ProviderScope.containerOf(
    tester.element(find.byType(FitnessChallengeApp)),
  );
  await container.read(accountControllerProvider.future);
  for (var attempt = 0; attempt < 20; attempt++) {
    if (find.byKey(WelcomePage.guestKey).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(WelcomePage.guestKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      return;
    }
    if (find.byKey(OnboardingPage.ageFieldKey).evaluate().isNotEmpty ||
        find.text('SETTINGS').evaluate().isNotEmpty) {
      return;
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
}

class _MemoryEntryStore extends EntryStore {
  _MemoryEntryStore() : super(() async => throw StateError('unused'));

  EntryRecord record = const EntryRecord();

  @override
  Future<EntryRecord> load() async => record;

  @override
  Future<void> save(EntryRecord next) async {
    record = next;
  }
}

class _SignedOutAccount extends AccountController {
  @override
  Future<AccountSession?> build() async => null;
}

class _SignedInAccount extends AccountController {
  @override
  Future<AccountSession?> build() async => const AccountSession(
    email: _syncTestEmail,
    premium: false,
    programs: <PurchasedProgram>[],
  );
}

class _StoreAthleteProfile extends AthleteProfileController {
  _StoreAthleteProfile(this._store);

  final _MemoryAthleteStore _store;

  @override
  AthleteProfileState build() {
    final AthleteProfile? profile = _store.initial;
    if (profile != null) {
      return AthleteProfileReady(profile);
    }
    return const AthleteProfileNeeded();
  }
}

class _MemoryAthleteStore extends AthleteProfileStore {
  _MemoryAthleteStore({this.initial}) : super(() async => throw StateError(''));

  AthleteProfile? initial;

  AthleteProfile? get profile => initial;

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
    initial = profile;
  }
}

class _FixedSync implements AthleteProfileSync {
  _FixedSync(this.profile);

  final AthleteProfile? profile;
  int downloads = 0;

  @override
  Future<AthleteProfile?> download() async {
    downloads++;
    return profile;
  }

  @override
  Future<void> upload(
    AthleteProfile profile, {
    bool replaceUser = false,
    bool reportFailure = false,
  }) async {}
}

class _EnglishLocale extends LocaleController {
  @override
  Locale? build() => const Locale('en');
}
