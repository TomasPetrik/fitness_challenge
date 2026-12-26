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
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/timer/data/timer_cue_preference_store.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/training_program/data/program_inputs_store.dart';
import 'package:fitness_challenge/features/training_program/domain/calculate_program.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_week_plans.dart';
import 'package:fitness_challenge/features/training_session/data/cardio_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/interval_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_intro_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/presentation/pages/training_session_page.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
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

/// Second week of the default program, opened the way an athlete does.
Future<ProviderContainer> _open(WidgetTester tester, TrainingKind kind) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final void Function(FlutterErrorDetails)? report = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    if (details.exception is! MissingPluginException) {
      report?.call(details);
    }
  };
  final Directory directory = Directory.systemTemp.createTempSync('week');
  File('${directory.path}/speed_fit_intro_seen.txt').writeAsStringSync('1');
  final TrainingPlans plans = programWeekPlans(
    schedule: calculateProgram(const ProgramInputs()),
    level: StandardLevel.gold,
    week: 2,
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
        builder: (_, _) => TrainingSessionPage(kind: kind),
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

Future<void> _confirmSetup(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(FilledButton),
    ),
  );
  await _settle(tester);
}

Future<void> _close(WidgetTester tester, ProviderContainer container) async {
  container.read(advancedTimerProvider.notifier).reset();
  container.read(trainingSessionProvider.notifier).discard();
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('strength opens its warm-up with the load of the week', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(
      tester,
      TrainingKind.strength,
    );
    await _confirmSetup(tester);

    expect(find.widgetWithText(TextField, '17,5'), findsOneWidget);
    // The setup dialog saves a plan of its own and must keep the loads.
    expect(
      (await container.read(strengthPlanStoreProvider).load())?.program?.week,
      2,
    );

    // The dial names the same load, and follows what the athlete types.
    expect(find.textContaining('+17,5 KG'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, '17,5'), '20');
    await tester.pump();
    expect(find.textContaining('+20 KG'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, '20'), '');
    await tester.pump();
    expect(find.text('CVIČ'), findsOneWidget);
    await _close(tester, container);
  });

  testWidgets('EMOM opens with the repetitions of the week', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester, TrainingKind.emom);
    expect(find.text('Zhyby nadhmatom (4)'), findsOneWidget);
    await _confirmSetup(tester);

    expect(find.text('OPAKOVANIA'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    await _close(tester, container);
  });

  testWidgets('Speed Fit names the attempt with its repetitions', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(
      tester,
      TrainingKind.speedFit,
    );

    expect(find.text('POKUS 1: 7 OPAKOVANÍ'), findsOneWidget);
    await _close(tester, container);
  });

  testWidgets('the simulation keeps the exercises of the week', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester, TrainingKind.gold);
    await _confirmSetup(tester);

    final plan = await container
        .read(intervalPlanStoreProvider)
        .load(TrainingKind.gold);
    expect(plan?.moves, const <StandardMove>[
      StandardMove.goldChin,
      StandardMove.goldLunge,
      StandardMove.goldToes,
    ]);
    await _close(tester, container);
  });
}
