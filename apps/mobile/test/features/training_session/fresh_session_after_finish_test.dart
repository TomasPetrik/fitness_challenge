import 'dart:io';

import 'package:fitness_challenge/app/locale/locale_controller.dart';
import 'package:fitness_challenge/app/locale/locale_preference_store.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/timer/data/timer_cue_preference_store.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/training_session/data/cardio_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/interval_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_intro_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/pages/training_session_page.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../heart_rate_monitor/fake_heart_rate_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late _MemoryHistory history;
  late FakeHeartRateRepository heart;
  late ProviderContainer container;
  void Function(FlutterErrorDetails)? _errors;

  setUp(() async {
    _errors = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      if (details.exception is MissingPluginException) {
        return;
      }
      _errors?.call(details);
    };
    dir = Directory.systemTemp.createTempSync('fresh-session');
    history = _MemoryHistory();
    heart = FakeHeartRateRepository();
    final directory = Future<Directory>.value(dir);
    container = ProviderContainer(
      overrides: [
        heartRateRepositoryProvider.overrideWithValue(heart),
        trainingHistoryRepositoryProvider.overrideWithValue(history),
        timerCuePreferenceStoreProvider.overrideWithValue(
          TimerCuePreferenceStore(() async => dir),
        ),
        localePreferenceStoreProvider.overrideWithValue(
          LocalePreferenceStore(() async => dir),
        ),
        heartRateZonesProvider.overrideWithValue(
          HeartRateZoneScale.fromProfile(const HeartRateProfile(ageYears: 30)),
        ),
        heartRateMonitorProvider.overrideWith(() => _FixedHeart()),
        athleteProfileProvider.overrideWith(_ReadyProfile.new),
        emomPlanStoreProvider.overrideWithValue(EmomPlanStore(() => directory)),
        strengthPlanStoreProvider.overrideWithValue(
          StrengthPlanStore(() => directory),
        ),
        cardioPlanStoreProvider.overrideWithValue(
          CardioPlanStore(() => directory),
        ),
        intervalPlanStoreProvider.overrideWithValue(
          IntervalPlanStore(() => directory),
        ),
        speedFitIntroStoreProvider.overrideWithValue(
          SpeedFitIntroStore(() => directory),
        ),
      ],
    );
    File('${dir.path}/speed_fit_intro_seen.txt').writeAsStringSync('1');
    await EmomPlanStore(
      () => directory,
    ).save(EmomPlan.standard(StandardLevel.gold));
    await StrengthPlanStore(() => directory).save(StrengthPlan.standard());
  });

  tearDown(() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    container.dispose();
    FlutterError.onError = _errors;
    await heart.close();
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });

  testWidgets('a finished strength session stays on its own summary', (
    tester,
  ) async {
    await tester.pumpWidget(_app(container, TrainingKind.strength));
    await tester.pump();

    await _finishStrength(container);
    await tester.pump();

    expect(find.text('STRENGTH'), findsWidgets);
  });

  testWidgets('saving a short EMOM opens the repetition log', (tester) async {
    final GoRouter router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, GoRouterState state) {
            return const TrainingSessionPage(kind: TrainingKind.emom);
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('sk'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.dark,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();

    final DateTime started = DateTime.now().subtract(
      const Duration(seconds: 40),
    );
    container.read(trainingSessionProvider.notifier).start(startedAt: started);
    await container
        .read(trainingSessionProvider.notifier)
        .stop(
          kind: TrainingKind.emom,
          exerciseCount: 1,
          emomCounts: const <int>[1],
        );
    await tester.pump();
    await tester.pump();

    expect(find.text('Uložiť tento tréning?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Uložiť'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Opakovania'), findsOneWidget);
    expect(find.text('Uložiť opakovania'), findsOneWidget);
  });

  testWidgets('system back on the work dialog opens the summary', (
    tester,
  ) async {
    final GoRouter router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, GoRouterState state) {
            return const TrainingSessionPage(kind: TrainingKind.emom);
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('sk'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.dark,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();

    final DateTime started = DateTime.now().subtract(
      const Duration(seconds: 40),
    );
    container.read(trainingSessionProvider.notifier).start(startedAt: started);
    await container
        .read(trainingSessionProvider.notifier)
        .stop(
          kind: TrainingKind.emom,
          exerciseCount: 1,
          emomCounts: const <int>[1],
        );
    await tester.pump();
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Uložiť'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Opakovania'), findsOneWidget);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pump();

    expect(find.text('Opakovania'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('EMOM'), findsWidgets);
  });

  testWidgets('opening EMOM does not show the strength summary', (
    tester,
  ) async {
    await _finishStrength(container);

    await tester.pumpWidget(_app(container, TrainingKind.emom));

    expect(find.text('STRENGTH'), findsNothing);
    await tester.pump();
    expect(find.text('STRENGTH'), findsNothing);
    expect(find.text('EMOM'), findsWidgets);
  });

  testWidgets('opening Speed Fit does not show the strength summary', (
    tester,
  ) async {
    await _finishStrength(container);

    await tester.pumpWidget(_app(container, TrainingKind.speedFit));

    expect(find.text('STRENGTH'), findsNothing);
    await tester.pump();
    expect(find.text('STRENGTH'), findsNothing);
    expect(find.text('ŠTART'), findsOneWidget);
  });
}

Future<void> _finishStrength(ProviderContainer container) async {
  final started = DateTime.now().subtract(const Duration(minutes: 40));
  container.read(trainingSessionProvider.notifier).start(startedAt: started);
  await container
      .read(trainingSessionProvider.notifier)
      .stop(kind: TrainingKind.strength, exerciseCount: 3);
  final timer = container.read(advancedTimerProvider.notifier);
  timer.setMode(AdvancedTimerMode.strength);
  timer.applyStrengthPlan(
    sets: 1,
    setLength: const Duration(seconds: 30),
    setRest: const Duration(seconds: 30),
    exerciseRest: const Duration(seconds: 30),
  );
  timer.start(immediate: true);
  timer.completeStrengthSet();
  timer.skipStrengthRest();
  timer.completeStrengthSet();
  timer.skipStrengthRest();
  timer.completeStrengthSet();
  timer.skipStrengthRest();
  expect(
    container.read(trainingSessionProvider),
    isA<TrainingSessionFinished>(),
  );
  expect(container.read(advancedTimerProvider).segment, TimerSegment.finished);
}

Widget _app(ProviderContainer container, TrainingKind kind) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: const Locale('sk'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.dark,
      home: TrainingSessionPage(kind: kind),
    ),
  );
}

class _FixedHeart extends HeartRateMonitorController {
  @override
  HeartRateMonitorState build() => const HeartRateMonitorReady();
}

class _ReadyProfile extends AthleteProfileController {
  @override
  AthleteProfileState build() {
    return const AthleteProfileReady(
      AthleteProfile(
        ageYears: 30,
        sex: Sex.male,
        standards: <TrainingStandard>[TrainingStandard.gold],
      ),
    );
  }
}

final class _MemoryHistory implements TrainingHistoryRepository {
  final List<SavedTraining> items = <SavedTraining>[];

  @override
  Future<List<SavedTraining>> loadAll() async => items;

  @override
  Future<List<SavedTraining>> loadDeleted() async => const <SavedTraining>[];

  @override
  Future<SavedTraining?> load(String id) async {
    for (final SavedTraining item in items) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  @override
  Future<void> save(
    SavedTraining training, {
    bool replaceLoggedWork = false,
  }) async {
    items.add(training);
  }

  @override
  Future<void> delete(String id) async {}
}
