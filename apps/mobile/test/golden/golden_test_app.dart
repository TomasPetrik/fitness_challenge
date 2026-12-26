import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:fitness_challenge/app/locale/locale_controller.dart';
import 'package:fitness_challenge/app/shell/app_tabs.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/theme_mode_controller.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/account/training_plan_providers.dart';
import 'package:fitness_challenge/features/app_update/domain/update_policy.dart';
import 'package:fitness_challenge/features/app_update/presentation/app_update_controller.dart';
import 'package:fitness_challenge/features/debug/api_call_log_controller.dart';
import 'package:fitness_challenge/features/device/device_providers.dart';
import 'package:fitness_challenge/features/entry/data/entry_store.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/premium/data/program_reading_store.dart';
import 'package:fitness_challenge/features/premium/data/store_purchase_service.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/domain/program_reading.dart';
import 'package:fitness_challenge/features/premium/presentation/state/catalog_products_controller.dart';
import 'package:fitness_challenge/features/premium/store_prices_provider.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/progression/data/progress_layout_store.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/timer/data/timer_cue_preference_store.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/backend/data/training_plan_sync.dart';
import 'package:fitness_challenge/features/training_program/data/program_calendar_store.dart';
import 'package:fitness_challenge/features/training_program/data/program_inputs_store.dart';
import 'package:fitness_challenge/features/training_program/data/program_tutorial_store.dart';
import 'package:fitness_challenge/features/training_program/presentation/state/program_calendar_actions.dart';
import 'package:fitness_challenge/features/training_session/data/cardio_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/interval_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_intro_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/heart_rate_monitor/fake_heart_rate_repository.dart';
import '../features/history/memory_local_history.dart';
import 'golden_screen_registry.dart';
import 'golden_test_data.dart';

const Key goldenRootKey = Key('golden-root');

const UpdatePolicy _softUpdate = UpdatePolicy(
  status: UpdateStatus.recommended,
  minSupportedBuild: 4,
  latestBuild: 9,
  latestVersion: '1.2.0',
  updateUrl: 'https://fitness.petrixon.com',
  message: 'Verzia 1.2.0 upravuje súhrn EMOM a pridáva prehľadnejší graf tepu.',
);

const UpdatePolicy _requiredUpdate = UpdatePolicy(
  status: UpdateStatus.required,
  minSupportedBuild: 8,
  latestBuild: 9,
  latestVersion: '1.2.0',
  updateUrl: 'https://fitness.petrixon.com',
  message: 'Táto verzia aplikácie už nie je podporovaná. Nainštaluj 1.2.0.',
);

final SyncPreview goldenSyncPreview = SyncPreview(
  phoneProfile: GoldenTestData.profile,
  accountProfile: GoldenTestData.accountProfile,
  history: HistoryPlan(
    phone: GoldenTestData.few,
    accountOnly: GoldenTestData.ofKind(TrainingKind.silver).take(2).toList(),
    phoneOnly: GoldenTestData.few,
    shared: const <SavedTraining>[],
    accountSessions: GoldenTestData.ofKind(
      TrainingKind.silver,
    ).take(2).toList(),
  ),
);

/// Oswald and Plus Jakarta Sans have no Arabic, and Plus Jakarta Sans has no
/// Cyrillic. A phone takes those letters from its system font. The tests have
/// no system fonts, so [everyScript] loads copies with the letters added.
Future<void> loadGoldenFonts({bool everyScript = false}) async {
  void addFamily(FontLoader loader, String name) {
    if (!everyScript) {
      loader.addFont(rootBundle.load('fonts/$name.ttf'));
      return;
    }
    for (final int weight in const <int>[400, 600, 700]) {
      final File file = File('test/golden/fonts/$name-$weight.ttf');
      loader.addFont(file.readAsBytes().then(ByteData.sublistView));
    }
  }

  final FontLoader display = FontLoader('Oswald');
  addFamily(display, 'Oswald');
  // flutter test draws text with no family as Ahem: one square per character.
  // The same file stands in for the platform monospace face used by logs and ids.
  final List<FontLoader> body = <FontLoader>[
    for (final String family in const <String>[
      'Plus Jakarta Sans',
      'Ahem',
      'monospace',
    ])
      FontLoader(family),
  ];
  for (final FontLoader loader in body) {
    addFamily(loader, 'PlusJakartaSans');
  }
  final FontLoader icons = FontLoader('MaterialIcons')
    ..addFont(_materialIconsBytes());
  await display.load();
  for (final FontLoader loader in body) {
    await loader.load();
  }
  await icons.load();
}

/// Widget tests do not ship the Material icon font, so `Icon` draws a box.
Future<ByteData> _materialIconsBytes() async {
  final String executable = Platform.resolvedExecutable;
  final Directory cache = Directory(executable).parent.parent.parent;
  final List<String> candidates = <String>[
    '${cache.path}/artifacts/material_fonts/MaterialIcons-Regular.otf',
    if (Platform.environment['FLUTTER_ROOT'] case final String root)
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ];
  for (final String path in candidates) {
    final File file = File(path);
    if (file.existsSync()) {
      final Uint8List bytes = await file.readAsBytes();
      return ByteData.sublistView(bytes);
    }
  }
  throw StateError(
    'MaterialIcons-Regular.otf was not next to the Flutter SDK. '
    'Looked in: ${candidates.join(', ')}',
  );
}

/// Writes the plans the session stores also keep in memory, and the
/// Speed Fit intro flag. The session screen reads the memory stores.
Future<void> seedGoldenSandbox(Directory directory) async {
  Future<Directory> open() async => directory;
  await EmomPlanStore(open).save(EmomPlan.standard(StandardLevel.gold));
  await StrengthPlanStore(open).save(StrengthPlan.standard());
  await CardioPlanStore(open).save(CardioSetup.standard());
  final IntervalPlanStore intervals = IntervalPlanStore(open);
  for (final TrainingKind kind in <TrainingKind>[
    TrainingKind.gold,
    TrainingKind.silver,
    TrainingKind.bronze,
  ]) {
    await intervals.save(kind, IntervalPlan.defaults(kind));
  }
  await SpeedFitIntroStore(open).markSeen();
}

Future<void> setSpeedFitIntroSeen(Directory directory, bool seen) async {
  final File file = File('${directory.path}/speed_fit_intro_seen.txt');
  if (seen) {
    await file.writeAsString('1');
    return;
  }
  if (file.existsSync()) {
    await file.delete();
  }
}

Widget goldenTestApp({
  required GoldenShot shot,
  required Directory sandbox,
  Locale locale = const Locale('sk'),
}) {
  final AccountSession? session = switch (shot.account) {
    GoldenAccountMode.member => GoldenTestData.member,
    GoldenAccountMode.free => GoldenTestData.free,
    GoldenAccountMode.guest => null,
  };
  final AthleteProfileState athlete = switch (shot.profile) {
    GoldenProfileMode.ready => const AthleteProfileReady(
      GoldenTestData.profile,
    ),
    GoldenProfileMode.goldOnly => const AthleteProfileReady(
      GoldenTestData.profileGoldOnly,
    ),
    GoldenProfileMode.needed => const AthleteProfileNeeded(
      suggested: <TrainingStandard>[TrainingStandard.bronze],
    ),
  };
  final AppUpdateState update = switch (shot.update) {
    GoldenUpdateMode.none => const AppUpdateUpToDate(),
    GoldenUpdateMode.available => const AppUpdateAvailable(_softUpdate),
    GoldenUpdateMode.required => const AppUpdateRequired(_requiredUpdate),
  };
  final TrainingHistoryRepository history = switch (shot.history) {
    GoldenHistory.rich => MemoryTrainingHistoryRepository(
      GoldenTestData.trainings,
    ),
    GoldenHistory.empty => MemoryTrainingHistoryRepository(
      const <SavedTraining>[],
    ),
    GoldenHistory.few => MemoryTrainingHistoryRepository(GoldenTestData.few),
    GoldenHistory.error => const ThrowingTrainingHistoryRepository(),
    GoldenHistory.loading => const HangingTrainingHistoryRepository(),
  };
  final MemoryEntryStore entryStore = MemoryEntryStore(
    session == null
        ? const EntryRecord(guest: true)
        : EntryRecord(
            sync: EntryRecord.syncSynced,
            reconciledEmail: session.email,
          ),
  );
  Future<Directory> openSandbox() async => sandbox;

  return ProviderScope(
    overrides: [
      themeModeProvider.overrideWith(GoldenThemeMode.new),
      measurementSystemProvider.overrideWith(GoldenUnits.new),
      localeProvider.overrideWith(() => GoldenLocale(locale)),
      athleteProfileProvider.overrideWith(() => GoldenAthlete(athlete)),
      appUpdateControllerProvider.overrideWith(() => GoldenUpdate(update)),
      goldenAccountSessionProvider.overrideWithValue(session),
      accountControllerProvider.overrideWith(GoldenAccount.new),
      catalogProductsProvider.overrideWith(GoldenCatalog.new),
      trainingPlanCacheProvider.overrideWith(GoldenPlanCache.new),
      heartRateRepositoryProvider.overrideWith((Ref ref) {
        final FakeHeartRateRepository repository = FakeHeartRateRepository();
        ref.onDispose(() {
          unawaited(repository.close());
        });
        return repository;
      }),
      heartRateMonitorProvider.overrideWith(
        () => GoldenHeart(_heart(shot.heart)),
      ),
      savedStrapsProvider.overrideWith(
        (Ref ref) async => GoldenTestData.straps,
      ),
      installationIdProvider.overrideWith(
        (Ref ref) async => 'golden-installation',
      ),
      appVersionProvider.overrideWith((Ref ref) async => '1.0.1 (5)'),
      trainingHistoryRepositoryProvider.overrideWithValue(history),
      localTrainingHistoryRepositoryProvider.overrideWithValue(
        MemoryLocalTrainingHistoryRepository(),
      ),
      entryStoreProvider.overrideWithValue(entryStore),
      entryRecordProvider.overrideWith(() => GoldenEntryRecord(entryStore)),
      syncPreviewProvider.overrideWith(GoldenSyncPreview.new),
      apiCallLogProvider.overrideWith(GoldenApiLog.new),
      storePricesProvider.overrideWith(
        (Ref ref) async => GoldenTestData.storePrices,
      ),
      storePurchaseServiceProvider.overrideWith(
        (Ref ref) => StorePurchaseService(ref),
      ),
      timerCuePreferenceStoreProvider.overrideWithValue(
        TimerCuePreferenceStore(openSandbox),
      ),
      trainingPlanSyncProvider.overrideWith(TrainingPlanSync.offline),
      emomPlanStoreProvider.overrideWithValue(
        EmomPlanStore.memory(EmomPlan.standard(StandardLevel.gold)),
      ),
      strengthPlanStoreProvider.overrideWithValue(
        StrengthPlanStore.memory(StrengthPlan.standard()),
      ),
      cardioPlanStoreProvider.overrideWithValue(
        CardioPlanStore.memory(CardioSetup.standard()),
      ),
      intervalPlanStoreProvider.overrideWithValue(
        IntervalPlanStore.memory(<TrainingKind, IntervalPlan>{
          for (final TrainingKind kind in <TrainingKind>[
            TrainingKind.gold,
            TrainingKind.silver,
            TrainingKind.bronze,
          ])
            kind: IntervalPlan.defaults(kind),
        }),
      ),
      speedFitPlanStoreProvider.overrideWithValue(SpeedFitPlanStore.memory()),
      progressLayoutStoreProvider.overrideWithValue(
        ProgressLayoutStore.memory(),
      ),
      programCalendarStoreProvider.overrideWithValue(
        ProgramCalendarStore.memory(shot.calendar),
      ),
      programInputsStoreProvider.overrideWithValue(ProgramInputsStore.memory()),
      programTutorialStoreProvider.overrideWithValue(
        ProgramTutorialStore.memory(),
      ),
      homeTutorialStoreProvider.overrideWithValue(
        ProgramTutorialStore.memory(),
      ),
      programReadingStoreProvider.overrideWithValue(
        ProgramReadingStore.memory(const <String, ProgramReading>{
          GoldenTestData.planProductId: ProgramReading(
            read: <String>{'intro/1.1', 'intro/1.2', 'testing/2.1'},
            partId: 'testing/2.1',
          ),
        }),
      ),
      // The scope is reused by the next screen, so it always has the same
      // number of overrides.
      programClockProvider.overrideWithValue(() => shot.now ?? DateTime.now()),
      speedFitIntroStoreProvider.overrideWithValue(
        SpeedFitIntroStore(openSandbox),
      ),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: GoRouter(
        initialLocation: shot.location,
        routes: <RouteBase>[
          for (final String path in _routes(shot.location))
            GoRoute(
              path: path,
              builder: (BuildContext context, GoRouterState state) {
                if (path != shot.location) {
                  return const Scaffold();
                }
                final Widget page = shot.page();
                final int? tab = _tabIndex(shot.location);
                if (tab == null) {
                  return page;
                }
                return AppTabs.frame(index: tab, child: page);
              },
            ),
        ],
      ),
      builder: (BuildContext context, Widget? child) {
        return RepaintBoundary(
          key: goldenRootKey,
          child: child ?? const SizedBox.shrink(),
        );
      },
    ),
  );
}

/// Shell tabs only. Pushed routes keep the root app bar without the tab bar.
int? _tabIndex(String location) {
  return switch (location) {
    '/' => 0,
    '/progression' => AppTabs.progressionIndex,
    '/standards' => AppTabs.exercisesIndex,
    '/history' => AppTabs.historyIndex,
    '/settings' => 4,
    _ => null,
  };
}

Set<String> _routes(String location) {
  return <String>{location, '/', '/settings', '/debug/api-log'};
}

HeartRateMonitorState _heart(GoldenHeartMode mode) {
  return switch (mode) {
    GoldenHeartMode.live => HeartRateMonitorLive(
      device: GoldenTestData.polarH10,
      session: GoldenTestData.liveSession,
      connectedAt: GoldenTestData.anchor,
    ),
    GoldenHeartMode.ready => const HeartRateMonitorReady(),
    GoldenHeartMode.scanning => const HeartRateMonitorScanning(
      devices: <HeartRateDevice>[
        GoldenTestData.polarH10,
        GoldenTestData.polarH9,
      ],
    ),
    GoldenHeartMode.bluetoothOff => const HeartRateMonitorBluetoothOff(),
    GoldenHeartMode.permissionDenied =>
      const HeartRateMonitorPermissionDenied(),
  };
}

class MemoryEntryStore extends EntryStore {
  MemoryEntryStore(this.record) : super(() async => Directory.systemTemp);

  EntryRecord record;

  @override
  Future<EntryRecord> load() async => record;

  @override
  Future<void> save(EntryRecord next) async {
    record = next;
  }
}

class GoldenThemeMode extends ThemeModeController {
  @override
  ThemeMode build() => ThemeMode.dark;
}

class GoldenUnits extends MeasurementSystemController {
  @override
  MeasurementSystem build() => MeasurementSystem.metric;
}

class GoldenLocale extends LocaleController {
  GoldenLocale(this.value);

  final Locale value;

  @override
  Locale? build() => value;
}

class GoldenAthlete extends AthleteProfileController {
  GoldenAthlete(this.value);

  final AthleteProfileState value;

  @override
  AthleteProfileState build() => value;
}

class GoldenUpdate extends AppUpdateController {
  GoldenUpdate(this.value);

  final AppUpdateState value;

  @override
  AppUpdateState build() => value;
}

/// Per-shot account. [overrideWithValue] updates it without disposing the scope.
final Provider<AccountSession?> goldenAccountSessionProvider =
    Provider<AccountSession?>((Ref ref) => null);

class GoldenAccount extends AccountController {
  AccountSession? get _session => ref.read(goldenAccountSessionProvider);

  @override
  AccountSession? build() => ref.watch(goldenAccountSessionProvider);

  @override
  Future<void> refresh({bool force = false}) async {
    state = AsyncData<AccountSession?>(_session);
  }

  @override
  Future<TrainingPlanDocument> programPlan(String productId) async {
    return GoldenTestData.planDocument;
  }

  @override
  Future<void> requestCode(String email, String purpose) async {
    throw const AuthFailure('invalid_request');
  }
}

class GoldenCatalog extends CatalogProductsController {
  @override
  Future<List<CatalogProduct>> build() async => GoldenTestData.catalog;

  @override
  Future<void> refreshForStorefront() async {}

  @override
  Future<void> refreshOnColdStartIfNeeded({
    required int configCatalogEpoch,
  }) async {}

  @override
  Future<List<CatalogProduct>> waitForCatalog() async => GoldenTestData.catalog;
}

class GoldenPlanCache extends TrainingPlanMemoryCache {
  @override
  Map<String, TrainingPlanDocument> build() {
    ref.keepAlive();
    return <String, TrainingPlanDocument>{
      GoldenTestData.planProductId: GoldenTestData.planDocument,
    };
  }

  @override
  Future<void> warmFromDisk(String productId) async {}
}

class GoldenHeart extends HeartRateMonitorController {
  GoldenHeart(this.value);

  final HeartRateMonitorState value;

  @override
  HeartRateMonitorState build() => value;
}

class GoldenEntryRecord extends EntryRecordController {
  GoldenEntryRecord(this.store);

  final MemoryEntryStore store;

  @override
  Future<EntryRecord> build() async => store.record;

  @override
  Future<void> write(EntryRecord record) async {
    await store.save(record);
    state = AsyncData<EntryRecord>(record);
  }
}

class GoldenSyncPreview extends SyncPreviewController {
  @override
  SyncPreview? build() => goldenSyncPreview;
}

class GoldenApiLog extends ApiCallLogController {
  @override
  ApiCallLogUiState build() {
    return ApiCallLogUiState(entries: GoldenTestData.apiCalls);
  }
}
