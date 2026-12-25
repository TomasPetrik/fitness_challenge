import 'dart:async';
import 'dart:io';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/units/measurement_system.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/features/backend/data/training_plan_sync.dart';
import 'package:fitness_challenge/features/backend/data/training_plans.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_profile.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_history_repository.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/timer/data/timer_cue_preference_store.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/training_program/data/program_calendar_store.dart';
import 'package:fitness_challenge/features/training_program/data/program_inputs_store.dart';
import 'package:fitness_challenge/features/training_program/domain/calculate_program.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_week_plans.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/home_program_section.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_next_training.dart';
import 'package:fitness_challenge/features/training_session/data/cardio_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/interval_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_intro_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/pages/training_session_page.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/speed_fit_difference_toast.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_end_screen.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../heart_rate_monitor/fake_heart_rate_repository.dart';
import '../history/memory_local_history.dart';

class _Metric extends MeasurementSystemController {
  @override
  MeasurementSystem build() => MeasurementSystem.metric;
}

class _NoHeart extends HeartRateMonitorController {
  @override
  HeartRateMonitorState build() => const HeartRateMonitorReady();
}

/// Home and the training screens on the first day of a plan: strength, Speed
/// Fit, and sprints.
Future<ProviderContainer> _open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final void Function(FlutterErrorDetails)? report = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    if (details.exception is! MissingPluginException) {
      report?.call(details);
    }
  };
  final Directory directory = Directory.systemTemp.createTempSync('continue');
  File('${directory.path}/speed_fit_intro_seen.txt').writeAsStringSync('1');
  const ProgramInputs inputs = ProgramInputs();
  final TrainingPlans plans = programWeekPlans(
    schedule: calculateProgram(inputs),
    level: StandardLevel.gold,
    week: 1,
    current: const TrainingPlans(),
    now: DateTime.now(),
  );
  final MemoryLocalTrainingHistoryRepository history =
      MemoryLocalTrainingHistoryRepository();
  final FakeHeartRateRepository heart = FakeHeartRateRepository();
  final ProviderContainer container = ProviderContainer(
    overrides: [
      heartRateRepositoryProvider.overrideWithValue(heart),
      heartRateMonitorProvider.overrideWith(_NoHeart.new),
      heartRateZonesProvider.overrideWithValue(
        HeartRateZoneScale.fromProfile(const HeartRateProfile(ageYears: 30)),
      ),
      localTrainingHistoryRepositoryProvider.overrideWithValue(history),
      trainingHistoryRepositoryProvider.overrideWithValue(history),
      measurementSystemProvider.overrideWith(_Metric.new),
      timerCuePreferenceStoreProvider.overrideWithValue(
        TimerCuePreferenceStore(() async => directory),
      ),
      trainingPlanSyncProvider.overrideWith(TrainingPlanSync.offline),
      programCalendarStoreProvider.overrideWithValue(
        ProgramCalendarStore.memory(
          ProgramCalendar(
            productId: kProfessionalProgramId,
            startDate: DateUtils.dateOnly(DateTime.now()),
            inputs: inputs,
          ).withLayout(1, const ProgramWeekLayout()),
        ),
      ),
      programInputsStoreProvider.overrideWithValue(ProgramInputsStore.memory()),
      strengthPlanStoreProvider.overrideWithValue(
        StrengthPlanStore.memory(plans.strength!),
      ),
      emomPlanStoreProvider.overrideWithValue(
        EmomPlanStore.memory(plans.emom!),
      ),
      cardioPlanStoreProvider.overrideWithValue(
        CardioPlanStore.memory(plans.cardio!),
      ),
      speedFitIntroStoreProvider.overrideWithValue(
        SpeedFitIntroStore(() async => directory),
      ),
      speedFitPlanStoreProvider.overrideWithValue(
        SpeedFitPlanStore.memory(plans.speedFit),
      ),
      intervalPlanStoreProvider.overrideWithValue(
        IntervalPlanStore.memory(plans.intervals),
      ),
    ],
  );
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(
          body: SingleChildScrollView(child: HomeProgramSection()),
        ),
        routes: <RouteBase>[
          GoRoute(
            path: 'training/:kind',
            builder: (_, GoRouterState state) => TrainingSessionPage(
              key: state.pageKey,
              kind: TrainingKindLabel.fromSessionRoute(
                pathKind: state.pathParameters['kind'],
              ),
            ),
          ),
        ],
      ),
    ],
  );
  addTearDown(() async {
    FlutterError.onError = report;
    container.read(trainingSessionProvider.notifier).discard();
    container.dispose();
    router.dispose();
    await heart.close();
    directory.deleteSync(recursive: true);
  });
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
  await _settle(tester);
  return container;
}

Future<void> _settle(WidgetTester tester) async {
  for (var frame = 0; frame < 12; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await _settle(tester);
}

Future<void> _confirmSetup(WidgetTester tester) {
  return _tap(
    tester,
    find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(FilledButton),
    ),
  );
}

/// Ends the open training as if it had run for five minutes.
Future<void> _finish(
  WidgetTester tester,
  ProviderContainer container,
  TrainingKind kind, {
  String? cardioMode,
}) async {
  final TrainingSessionController session = container.read(
    trainingSessionProvider.notifier,
  );
  session.start(
    startedAt: DateTime.now().subtract(const Duration(minutes: 5)),
    kind: kind,
    cardioMode: cardioMode,
  );
  await tester.pump();
  // The clock has run out by the time a training ends.
  container.read(advancedTimerProvider.notifier).pause();
  await session.stop(kind: kind, cardioMode: cardioMode);
  await _settle(tester);
}

Future<void> _close(WidgetTester tester, ProviderContainer container) async {
  container.read(advancedTimerProvider.notifier).reset();
  container.read(trainingSessionProvider.notifier).discard();
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('each summary leads to the next training of the day', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester);
    await _tap(tester, find.text('ŠTART: SILA'));
    await _confirmSetup(tester);
    await _finish(tester, container, TrainingKind.strength);

    // The weights come first, then the summary with the next training.
    expect(find.byType(ProgramNextTraining), findsNothing);
    await _tap(tester, find.text('Uložiť váhy'));
    expect(find.text('Hotovo: Sila'), findsOneWidget);
    expect(find.text('Ďalej v dnešnom pláne: SpeedFIT'), findsOneWidget);

    await _tap(tester, find.text('PREJSŤ NA: SPEEDFIT'));
    expect(find.byType(TrainingEndScreen), findsNothing);
    expect(find.text('POKUS 1: 6 OPAKOVANÍ'), findsOneWidget);
    await _finish(tester, container, TrainingKind.speedFit);
    expect(find.text('Hotovo: SpeedFIT'), findsOneWidget);
    expect(find.text('PREJSŤ NA: KARDIO ŠPRINTY'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ProgramNextTraining),
        matching: find.byIcon(Icons.play_arrow_outlined),
      ),
      findsNothing,
    );

    // The attempts left come one after another, the sprints stay on offer.
    await _tap(tester, find.text('POKUS 2: 5 OPAKOVANÍ'));
    expect(find.text('POKUS 2: 5 OPAKOVANÍ'), findsOneWidget);
    await _finish(tester, container, TrainingKind.speedFit);
    await _tap(tester, find.text('POKUS 3: 4 OPAKOVANIA'));
    expect(find.text('POKUS 3: 4 OPAKOVANIA'), findsOneWidget);
    await _finish(tester, container, TrainingKind.speedFit);
    expect(find.text('POKUS 3/3'), findsOneWidget);
    expect(find.textContaining('POKUS 4'), findsNothing);

    await _tap(tester, find.text('PREJSŤ NA: KARDIO ŠPRINTY'));
    final CardioSetup? cardio = await container
        .read(cardioPlanStoreProvider)
        .load();
    expect(cardio?.mode, CardioMode.sprint);
    await _confirmSetup(tester);
    await _finish(
      tester,
      container,
      TrainingKind.cardio,
      cardioMode: CardioMode.sprint.name,
    );
    // Nothing is left for today.
    expect(find.byType(TrainingEndScreen), findsOneWidget);
    expect(find.byType(ProgramNextTraining), findsNothing);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await _settle(tester);
    expect(find.text('HOTOVÉ'), findsOneWidget);
    expect(find.textContaining('ŠTART'), findsNothing);
    await _close(tester, container);
  });

  testWidgets('leaving the plan returns to Home with the training ticked', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester);
    expect(find.byIcon(Icons.check_circle), findsNothing);
    await _tap(tester, find.text('ŠTART: SILA'));
    await _confirmSetup(tester);
    await _finish(tester, container, TrainingKind.strength);
    await _tap(tester, find.text('Uložiť váhy'));
    await _tap(tester, find.text('Späť na Domov'));

    expect(find.byType(TrainingSessionPage), findsNothing);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.text('ŠTART: SPEEDFIT'), findsOneWidget);
    await _close(tester, container);
  });

  testWidgets('a training from the list is ticked and leads to the plan', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester);
    unawaited(
      tester
          .element(find.byType(HomeProgramSection))
          .push(TrainingKind.speedFit.sessionPath),
    );
    await _settle(tester);
    await _finish(tester, container, TrainingKind.speedFit);
    expect(find.text('Ďalej v dnešnom pláne: Sila'), findsOneWidget);
    await _tap(tester, find.text('Späť na Domov'));
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.text('ŠTART: SILA'), findsOneWidget);
    await _close(tester, container);
  });

  testWidgets('a short attempt is measured by its repetitions', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester);
    unawaited(
      tester
          .element(find.byType(HomeProgramSection))
          .push(TrainingKind.speedFit.sessionPath),
    );
    await _settle(tester);
    Future<void> tooShort() async {
      await _tap(tester, find.text('ŠTART'));
      container.read(advancedTimerProvider.notifier).pause();
      await container.read(trainingSessionProvider.notifier).stop();
      await _settle(tester);
    }

    await tooShort();
    expect(
      find.text('Tento tréning trval kratšie ako 18 sekúnd.'),
      findsOneWidget,
    );
    await _tap(tester, find.widgetWithText(FilledButton, 'Uložiť'));

    await _tap(tester, find.text('POKUS 2: 5 OPAKOVANÍ'));
    await tooShort();
    expect(
      find.text('Tento tréning trval kratšie ako 15 sekúnd.'),
      findsOneWidget,
    );
    await _close(tester, container);
  });

  testWidgets('Speed Fit as the last training still offers its attempts', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester);
    final TrainingHistoryRepository history = container.read(
      trainingHistoryRepositoryProvider,
    );
    final DateTime now = DateTime.now();
    for (final (TrainingKind kind, String? mode) in <(TrainingKind, String?)>[
      (TrainingKind.strength, null),
      (TrainingKind.cardio, CardioMode.sprint.name),
    ]) {
      await history.save(
        SavedTraining(
          id: kind.name,
          startedAt: now,
          endedAt: now,
          samples: const [],
          kind: kind,
          cardioMode: mode,
        ),
      );
    }
    container.invalidate(trainingHistorySummariesProvider);
    await _settle(tester);

    await _tap(tester, find.text('ŠTART: SPEEDFIT'));
    await _finish(tester, container, TrainingKind.speedFit);
    expect(find.text('POKUS 2: 5 OPAKOVANÍ'), findsOneWidget);
    expect(find.textContaining('PREJSŤ NA'), findsNothing);
    await _close(tester, container);
  });

  testWidgets('a further attempt says how its time differs', (
    WidgetTester tester,
  ) async {
    // The finished attempt takes five minutes.
    for (final (Duration previous, String text, Color color, bool smile)
        in <(Duration, String, Color, bool)>[
          (
            const Duration(minutes: 5, seconds: 30),
            '−',
            AppPalette.dark.live,
            true,
          ),
          (
            const Duration(minutes: 4, seconds: 30),
            '+',
            AppPalette.dark.rest,
            false,
          ),
        ]) {
      final ProviderContainer container = await _open(tester);
      final DateTime started = DateTime.now().subtract(
        const Duration(minutes: 11),
      );
      await container
          .read(trainingHistoryRepositoryProvider)
          .save(
            SavedTraining(
              id: 'first',
              startedAt: started,
              endedAt: started.add(previous),
              samples: const [],
              kind: TrainingKind.speedFit,
            ),
          );
      container.invalidate(trainingHistorySummariesProvider);
      await _settle(tester);
      unawaited(
        tester
            .element(find.byType(HomeProgramSection))
            .push(TrainingKind.speedFit.sessionPath),
      );
      await _settle(tester);
      await _finish(tester, container, TrainingKind.speedFit);

      final Finder toast = find.byType(SpeedFitDifferenceToast);
      expect(toast, findsOneWidget);
      expect(
        find.descendant(of: toast, matching: find.textContaining(text)),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Material>(
              find.descendant(of: toast, matching: find.byType(Material)),
            )
            .color,
        color,
      );
      expect(
        find.descendant(
          of: toast,
          matching: find.byWidgetPredicate(
            (Widget widget) =>
                widget is CustomPaint && widget.size == const Size.square(96),
          ),
        ),
        smile ? findsOneWidget : findsNothing,
      );
      // Both attempts can be turned below it.
      expect(find.text('POKUS 2/2'), findsOneWidget);

      await tester.pump(SpeedFitDifferenceToast.shownFor);
      await tester.pump();
      expect(toast, findsNothing);
      await _close(tester, container);
    }
  });

  testWidgets('the first attempt of a day has nothing to compare', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester);
    await _tap(tester, find.text('ŠTART: SILA'));
    await _confirmSetup(tester);
    await _finish(tester, container, TrainingKind.strength);
    await _tap(tester, find.text('Uložiť váhy'));
    await _tap(tester, find.text('PREJSŤ NA: SPEEDFIT'));
    await _finish(tester, container, TrainingKind.speedFit);
    expect(find.byType(TrainingEndScreen), findsOneWidget);
    expect(find.byType(SpeedFitDifferenceToast), findsNothing);
    await _close(tester, container);
  });
}
