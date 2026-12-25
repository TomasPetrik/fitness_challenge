import 'package:fitness_challenge/app/shell/app_tabs.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/account/training_plan_providers.dart';
import 'package:fitness_challenge/features/backend/data/training_plan_sync.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/features/premium/presentation/pages/program_tab_page.dart';
import 'package:fitness_challenge/features/premium/presentation/program_tab_reader_chrome.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/data/program_calendar_store.dart';
import 'package:fitness_challenge/features/training_program/data/program_inputs_store.dart';
import 'package:fitness_challenge/features/training_program/data/program_tutorial_store.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/domain/program_period.dart';
import 'package:fitness_challenge/features/training_program/presentation/pages/program_days_page.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_calculator.dart';
import 'package:fitness_challenge/features/training_program/presentation/state/program_calculator_controller.dart';
import 'package:fitness_challenge/features/training_session/data/cardio_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/interval_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/speed_fit_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../golden/golden_test_data.dart';

const String _calculatorTitle = 'Kalkulačka plánu';

TrainingPlanBlock _heading(String text) {
  return TrainingPlanBlock(type: 'heading', level: 3, text: text);
}

/// Chapter 3.1 the way the server sends it, without the form and tables.
final TrainingPlanDocument _plan = TrainingPlanDocument(
  title: 'Plán',
  license: '',
  chapters: const <TrainingPlanChapter>[
    TrainingPlanChapter(
      id: 'intro',
      title: 'Úvod',
      group: 0,
      startPage: 0,
      pageCount: 1,
    ),
    TrainingPlanChapter(
      id: 'plan',
      title: 'Tréningový plán',
      group: 3,
      startPage: 1,
      pageCount: 1,
    ),
  ],
  pages: <TrainingPlanPage>[
    const TrainingPlanPage(
      blocks: <TrainingPlanBlock>[
        TrainingPlanBlock(type: 'paragraph', text: 'Úvodný text'),
      ],
    ),
    TrainingPlanPage(
      blocks: <TrainingPlanBlock>[
        _heading('3.1 Zostav si tréningový plán'),
        const TrainingPlanBlock(
          type: 'paragraph',
          text: 'Tu si vygeneruješ plán.',
        ),
        _heading('3.1.1 Silový tréning'),
        _heading('3.2 Charakteristika plánu'),
      ],
    ),
  ],
);

class _Account extends AccountController {
  _Account(this._productId);

  final String _productId;

  @override
  AccountSession? build() => AccountSession(
    email: 'a@b.c',
    premium: true,
    programs: <PurchasedProgram>[
      PurchasedProgram(id: _productId, name: 'PLÁN'),
    ],
  );

  @override
  Future<TrainingPlanDocument> programPlan(String productId) async => _plan;
}

class _PlanCache extends TrainingPlanMemoryCache {
  @override
  Map<String, TrainingPlanDocument> build() => <String, TrainingPlanDocument>{
    kProfessionalProgramId: _plan,
    kAdvancedProgramId: _plan,
  };
}

class _Athlete extends AthleteProfileController {
  _Athlete(this._initial);

  final AthleteProfileState _initial;

  @override
  AthleteProfileState build() => _initial;

  void finishLoading(AthleteProfile profile) {
    state = AthleteProfileReady(profile);
  }
}

const AthleteProfile _profile = AthleteProfile(
  ageYears: 30,
  sex: Sex.female,
  standards: <TrainingStandard>[
    TrainingStandard.bronze,
    TrainingStandard.silver,
  ],
  weightKg: 62,
);

Future<ProviderContainer> _open(
  WidgetTester tester, {
  String productId = kProfessionalProgramId,
  ProgramInputsStore? store,
  ProgramCalendar? calendar,
  List<SavedTraining> history = const <SavedTraining>[],
  AthleteProfileState profile = const AthleteProfileLoading(),
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final GoRouter router = GoRouter(
    initialLocation: '/standards',
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (_, _) => const Text('HOME')),
      GoRoute(
        path: '/standards',
        builder: (_, _) => AppTabs.frame(
          index: AppTabs.exercisesIndex,
          child: ProgramTabPage(productId: productId),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        accountControllerProvider.overrideWith(() => _Account(productId)),
        trainingPlanCacheProvider.overrideWith(_PlanCache.new),
        athleteProfileProvider.overrideWith(() => _Athlete(profile)),
        trainingHistoryRepositoryProvider.overrideWithValue(
          MemoryTrainingHistoryRepository(history),
        ),
        trainingPlanSyncProvider.overrideWith(TrainingPlanSync.offline),
        strengthPlanStoreProvider.overrideWithValue(
          StrengthPlanStore.memory(StrengthPlan.standard()),
        ),
        emomPlanStoreProvider.overrideWithValue(
          EmomPlanStore.memory(EmomPlan.standard(StandardLevel.gold)),
        ),
        cardioPlanStoreProvider.overrideWithValue(
          CardioPlanStore.memory(CardioSetup.standard()),
        ),
        speedFitPlanStoreProvider.overrideWithValue(SpeedFitPlanStore.memory()),
        intervalPlanStoreProvider.overrideWithValue(
          IntervalPlanStore.memory(const <TrainingKind, IntervalPlan>{}),
        ),
        programCalendarStoreProvider.overrideWithValue(
          ProgramCalendarStore.memory(calendar),
        ),
        programTutorialStoreProvider.overrideWithValue(
          ProgramTutorialStore.memory(),
        ),
        programInputsStoreProvider.overrideWithValue(
          store ?? ProgramInputsStore.memory(),
        ),
      ],
      child: MaterialApp.router(
        locale: const Locale('sk'),
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(ProgramTabPage)));
}

Finder _field(String label) => find.widgetWithText(TextField, label);

Future<void> _type(WidgetTester tester, String label, String text) async {
  await tester.ensureVisible(_field(label));
  await tester.enterText(_field(label), text);
  await tester.pumpAndSettle();
}

String _textIn(WidgetTester tester, String label) {
  return tester.widget<TextField>(_field(label)).controller!.text;
}

Future<void> _choose(WidgetTester tester, String current, String next) async {
  await tester.ensureVisible(find.text(current).first);
  await tester.tap(find.text(current).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text(next).last);
  await tester.pumpAndSettle();
}

Future<void> _openSetPlan(WidgetTester tester) async {
  final Finder button = find.widgetWithText(FilledButton, 'NASTAVIŤ PLÁN');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Finder _inDialog(String text) {
  return find.descendant(
    of: find.byType(AlertDialog),
    matching: find.text(text),
  );
}

PreparationLength _dialogLength(WidgetTester tester) {
  return tester
      .widget<SegmentedButton<PreparationLength>>(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(SegmentedButton<PreparationLength>),
        ),
      )
      .selected
      .single;
}

void main() {
  testWidgets('the calculator is page one of the professional plan', (
    WidgetTester tester,
  ) async {
    await _open(tester);

    expect(find.byType(ProgramCalculator), findsOneWidget);
    expect(find.text(_calculatorTitle), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);
    // First week of the default two months.
    expect(find.text('16,25 kg'), findsOneWidget);
    expect(find.text('145 kg'), findsOneWidget);
  });

  testWidgets('a request from Home returns the reader to the calculator', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester);
    await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Úvod'));
    await tester.tap(find.widgetWithText(OutlinedButton, 'Úvod'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);

    container.read(programCalculatorRequestProvider.notifier).open();
    await tester.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.byType(ProgramCalculator), findsOneWidget);
  });

  testWidgets('other plans open without the calculator', (
    WidgetTester tester,
  ) async {
    await _open(tester, productId: kAdvancedProgramId);

    expect(find.byType(ProgramCalculator), findsNothing);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('Úvodný text'), findsOneWidget);
  });

  testWidgets('a typed maximum recalculates the table at once', (
    WidgetTester tester,
  ) async {
    await _open(tester);

    await _type(tester, 'Mŕtvy ťah (kg)', '200');
    expect(find.text('160 kg'), findsOneWidget);

    await _type(tester, 'Mŕtvy ťah (kg)', '');
    expect(_textIn(tester, 'Mŕtvy ťah (kg)'), isEmpty);
    expect(find.text('0 kg'), findsWidgets);
  });

  testWidgets('an endurance test sets the EMOM start', (
    WidgetTester tester,
  ) async {
    await _open(tester);
    Finder start(int index) => _field('Štart EMOM').at(index);
    String startText() => tester.widget<TextField>(start(0)).controller!.text;
    expect(startText(), '3');
    expect(find.text('9 ÷ 3'), findsOneWidget);
    expect(find.byTooltip('Vrátiť vypočítaný počet'), findsNothing);

    await _type(tester, 'Zhyby nadhmatom', '30');
    expect(startText(), '10');
    expect(find.text('30 ÷ 3'), findsNWidgets(2));
    expect(
      tester.getTopLeft(start(0)).dx,
      greaterThan(tester.getTopRight(_field('Zhyby nadhmatom')).dx),
    );

    await _type(tester, 'Angličák a tlak', '40');
    expect(tester.widget<TextField>(start(2)).controller!.text, '5');
    expect(find.text('40 ÷ 4, max. 5'), findsOneWidget);
  });

  testWidgets('the pencil changes the calculated start and undo returns it', (
    WidgetTester tester,
  ) async {
    await _open(tester);
    await _type(tester, 'Zhyby nadhmatom', '30');
    final Finder start = _field('Štart EMOM').first;
    String startText() => tester.widget<TextField>(start).controller!.text;
    Future<void> leave() async {
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byTooltip('Zmeniť vypočítaný počet').first);
    await tester.pumpAndSettle();
    final TextField focused = tester.widget<TextField>(start);
    expect(focused.focusNode!.hasFocus, isTrue);
    expect(focused.controller!.selection.textInside('10'), '10');

    await tester.enterText(start, '8');
    await leave();
    expect(startText(), '8');
    expect(find.text('30 ÷ 3 → 10'), findsOneWidget);
    expect(find.textContaining('Zhyby nadhmatom: 8'), findsWidgets);

    // Also while the field is still being typed into.
    await tester.tap(start);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Vrátiť vypočítaný počet'));
    await tester.pumpAndSettle();
    expect(startText(), '10');
    expect(find.byTooltip('Vrátiť vypočítaný počet'), findsNothing);
    expect(find.textContaining('Zhyby nadhmatom: 10'), findsWidgets);

    // A higher count stays as well, and an empty field is the calculated one.
    await tester.enterText(start, '14');
    await leave();
    expect(startText(), '14');
    expect(find.text('30 ÷ 3 → 10'), findsOneWidget);
    expect(find.textContaining('Zhyby nadhmatom: 14'), findsWidgets);
    await tester.enterText(start, '');
    await leave();
    expect(startText(), '10');
  });

  testWidgets('every EMOM start keeps a higher typed count', (
    WidgetTester tester,
  ) async {
    await _open(tester);
    final int count = tester.widgetList(_field('Štart EMOM')).length;
    expect(count, 6);
    for (var index = 0; index < count; index++) {
      final Finder start = _field('Štart EMOM').at(index);
      await tester.ensureVisible(start);
      await tester.enterText(start, '12');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(start).controller!.text, '12');
    }
  });

  testWidgets('the button asks for the length and starts from week 1', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester);
    Future<StrengthPlan?> strength() =>
        container.read(strengthPlanStoreProvider).load();

    await _openSetPlan(tester);
    expect(_dialogLength(tester), PreparationLength.twoMonths);
    expect(find.textContaining('Predošlý plán'), findsNothing);
    await tester.tap(_inDialog('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zrušiť'));
    await tester.pumpAndSettle();
    expect((await strength())?.program, isNull);
    expect(
      container.read(programInputsProvider).requireValue.length,
      PreparationLength.twoMonths,
    );

    // Leaving the training days sets nothing either.
    await _openSetPlan(tester);
    await tester.tap(_inDialog('1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Potvrdiť'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgramDaysPage), findsOneWidget);
    await tester.tap(find.byTooltip('Späť'));
    await tester.pumpAndSettle();
    expect((await strength())?.program, isNull);
    expect(await container.read(programCalendarProvider.future), isNull);

    await _openSetPlan(tester);
    await tester.tap(_inDialog('1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Potvrdiť'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('VYTVORIŤ ROZVRH'));
    await tester.pumpAndSettle();

    expect(find.text('HOME'), findsOneWidget);
    expect(
      container.read(programInputsProvider).requireValue.length,
      PreparationLength.oneMonth,
    );
    final ProgramCalendar? calendar = await container.read(
      programCalendarProvider.future,
    );
    expect(calendar?.weekCount, 4);
    expect(calendar?.startDate, addDays(DateTime.now(), 0));
    expect(calendar?.confirmedLayoutOf(1), isNotNull);
    expect((await strength())?.program?.loadsKg.values, <double>[
      16.25,
      47.5,
      145,
    ]);
    final EmomPlan? emom = await container.read(emomPlanStoreProvider).load();
    expect(emom?.slots, hasLength(3));
    expect(emom?.slots.first.emoms, 5);
    final CardioSetup? cardio = await container
        .read(cardioPlanStoreProvider)
        .load();
    expect(cardio?.sprint.rounds, 5);
    final IntervalPlan? gold = await container
        .read(intervalPlanStoreProvider)
        .load(TrainingKind.gold);
    expect(gold?.work, const Duration(minutes: 1));
    final SpeedFitPlan? speedFit = await container
        .read(speedFitPlanStoreProvider)
        .load();
    expect(speedFit?.repetitions, <int>[6, 5, 4]);
  });

  testWidgets('an end date replaces the months and sets the plan', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester);
    final DateTime start = addDays(DateTime.now(), 0);
    ProgramInputs inputs() =>
        container.read(programInputsProvider).requireValue;
    Set<PreparationLength> months() => tester
        .widget<SegmentedButton<PreparationLength>>(
          find.byType(SegmentedButton<PreparationLength>),
        )
        .selected;
    expect(find.text('KONIEC PLÁNU · 8 TÝŽDŇOV'), findsOneWidget);
    expect(months(), <PreparationLength>{PreparationLength.twoMonths});

    // Ten weeks and three days: the tables have ten weeks.
    final DateTime end = addDays(start, 10 * 7 + 2);
    container
        .read(programInputsProvider.notifier)
        .edit((ProgramInputs current) => current.withEnd(end, from: start));
    await tester.pumpAndSettle();
    expect(find.text('KONIEC PLÁNU · 10 TÝŽDŇOV A 3 DNI'), findsOneWidget);
    expect(months(), isEmpty);
    expect(
      container.read(programScheduleProvider)?.complexWeeks,
      hasLength(10),
    );

    await _openSetPlan(tester);
    expect(_inDialog('KONIEC PLÁNU · 10 TÝŽDŇOV A 3 DNI'), findsOneWidget);
    await tester.tap(find.text('Potvrdiť'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.textContaining('tréningov týždenne'),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(find.text('KONIEC PLÁNU · 10 TÝŽDŇOV A 3 DNI'), findsOneWidget);
    await tester.tap(find.text('VYTVORIŤ ROZVRH'));
    await tester.pumpAndSettle();
    final ProgramCalendar? calendar = await container.read(
      programCalendarProvider.future,
    );
    expect(calendar?.endDate, end);
    expect(calendar?.weekCount, 11);
    expect(inputs().endDate, end);
    expect(inputs().endsWithCompetition, isTrue);
  });

  testWidgets('the start and the months are set together and reset', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester);
    ProgramInputs inputs() =>
        container.read(programInputsProvider).requireValue;
    final DateTime today = addDays(DateTime.now(), 0);
    final DateTime later = addDays(today, 3);
    final Finder reset = find.byTooltip('Obnoviť predvolené').hitTestable();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(reset, findsNothing);

    container
        .read(programInputsProvider.notifier)
        .edit((ProgramInputs current) => current.withStart(later, from: today));
    await tester.pumpAndSettle();
    final Finder one = find.descendant(
      of: find.byType(SegmentedButton<PreparationLength>),
      matching: find.text('1'),
    );
    await tester.ensureVisible(one);
    await tester.tap(one);
    await tester.pumpAndSettle();
    expect(inputs().startDate, later);
    expect(inputs().length, PreparationLength.oneMonth);
    expect(find.text('KONIEC PLÁNU · 4 TÝŽDNE'), findsOneWidget);
    expect(container.read(programScheduleProvider)?.complexWeeks, hasLength(4));

    await tester.ensureVisible(find.byTooltip('Obnoviť predvolené'));
    await tester.pumpAndSettle();
    await tester.tap(reset);
    await tester.pumpAndSettle();
    expect(inputs().hasDefaultPeriod(today), isTrue);
    expect(find.text('KONIEC PLÁNU · 8 TÝŽDŇOV'), findsOneWidget);
    expect(reset, findsNothing);
  });

  testWidgets('four months and more ask for the exact number', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester);
    await _openSetPlan(tester);
    await tester.tap(_inDialog('4+'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(DropdownButton<int>),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('6').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Potvrdiť'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Silová fáza ·'), findsOneWidget);
    await tester.tap(find.text('VYTVORIŤ ROZVRH'));
    await tester.pumpAndSettle();

    expect(container.read(programInputsProvider).requireValue.totalMonths, 6);
  });

  testWidgets('a new plan warns only when the previous one was trained', (
    WidgetTester tester,
  ) async {
    final DateTime now = DateTime.now();
    final DateTime started = now.subtract(const Duration(days: 15));
    SavedTraining training(int daysAgo) {
      final DateTime at = now.subtract(Duration(days: daysAgo));
      return SavedTraining(
        id: '$daysAgo',
        startedAt: at,
        endedAt: at.add(const Duration(minutes: 30)),
        samples: const [],
      );
    }

    for (final (int daysAgo, bool warns) in <(int, bool)>[
      (20, false),
      (10, true),
    ]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await _open(
        tester,
        calendar: ProgramCalendar(
          productId: kProfessionalProgramId,
          startDate: DateTime(started.year, started.month, started.day),
          inputs: const ProgramInputs(),
        ).withLayout(1, const ProgramWeekLayout()),
        history: <SavedTraining>[training(daysAgo)],
      );
      expect(find.textContaining('Tvoj plán beží od'), findsOneWidget);
      await _openSetPlan(tester);
      expect(
        find.textContaining('Predošlý plán bude ukončený.'),
        warns ? findsOneWidget : findsNothing,
      );
      await tester.tap(find.text('Zrušiť'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('comma and point mean the same and the text stays', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester);
    double weight() =>
        container.read(programInputsProvider).requireValue.bodyWeightKg;

    await _type(tester, 'Hmotnosť (kg)', '82,5');
    expect(weight(), 82.5);
    await _type(tester, 'Hmotnosť (kg)', '83.5');
    expect(weight(), 83.5);
    await _type(tester, 'Hmotnosť (kg)', '8');
    expect(weight(), 30);
    expect(_textIn(tester, 'Hmotnosť (kg)'), '8');

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(_textIn(tester, 'Hmotnosť (kg)'), '30');
  });

  testWidgets('squat is asked and shown only from four months', (
    WidgetTester tester,
  ) async {
    await _open(tester);
    expect(_field('Drep (kg)'), findsNothing);
    expect(find.text('DREP'), findsNothing);
    expect(find.text('Drep'), findsNothing);

    await tester.tap(find.text('4+'));
    await tester.pumpAndSettle();
    expect(_field('Drep (kg)'), findsOneWidget);
    expect(find.text('Drep'), findsOneWidget);
    expect(find.text('Silová'), findsNWidgets(4));

    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<PreparationLength>),
        matching: find.text('3'),
      ),
    );
    await tester.pumpAndSettle();
    expect(_field('Drep (kg)'), findsNothing);
    expect(find.text('Drep'), findsNothing);
  });

  testWidgets('a repetition test shows the estimated 1RM', (
    WidgetTester tester,
  ) async {
    await _open(tester);
    expect(_field('Opakovania'), findsNothing);

    await _choose(tester, '1RM (odhad)', 'Test 3–5RM');

    expect(_field('Opakovania'), findsNWidgets(3));
    expect(find.text('1RM ≈ 106,5 kg'), findsOneWidget);
  });

  testWidgets('silver names the exercises of the app', (
    WidgetTester tester,
  ) async {
    await _open(tester);
    await _choose(tester, 'Zlato', 'Striebro');

    expect(_field('Príťahy v ľahu'), findsOneWidget);
    expect(find.textContaining('Trh kettlebellom: podľa výkonu'), findsWidgets);
  });

  testWidgets('the profile fills the first opening and is not overwritten', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester);
    final _Athlete athlete =
        container.read(athleteProfileProvider.notifier) as _Athlete;

    athlete.finishLoading(_profile);
    await tester.pumpAndSettle();
    expect(_textIn(tester, 'Hmotnosť (kg)'), '62');
    expect(find.text('Žena'), findsOneWidget);
    expect(find.text('Striebro'), findsOneWidget);

    await _type(tester, 'Hmotnosť (kg)', '70');
    athlete.finishLoading(_profile);
    await tester.pumpAndSettle();
    expect(_textIn(tester, 'Hmotnosť (kg)'), '70');
    expect(container.read(athleteProfileProvider), isA<AthleteProfileReady>());
    expect(
      (container.read(athleteProfileProvider) as AthleteProfileReady)
          .profile
          .weightKg,
      62,
    );
  });

  testWidgets('saved inputs win over the profile after a restart', (
    WidgetTester tester,
  ) async {
    final ProgramInputsStore store = ProgramInputsStore.memory();
    await _open(tester, store: store);
    await _type(tester, 'Hmotnosť (kg)', '91,5');
    await tester.pumpWidget(const SizedBox.shrink());

    await _open(
      tester,
      store: store,
      profile: const AthleteProfileReady(_profile),
    );

    expect(_textIn(tester, 'Hmotnosť (kg)'), '91,5');
  });

  testWidgets('typing and side scrolling keep the page and the tab bar', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester);
    bool barVisible() => container.read(programTabBottomBarVisibleProvider);

    // The right edge of a field lies next to the rail.
    final Rect field = tester.getRect(_field('Hmotnosť (kg)'));
    await tester.tapAt(field.centerRight - const Offset(2, 0));
    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
    expect(barVisible(), isTrue);

    await _type(tester, 'Výpady v chôdzi', '9');
    expect(find.text('1 / 3'), findsOneWidget);
    expect(barVisible(), isTrue);
    expect(
      tester.getRect(_field('Výpady v chôdzi')).bottom,
      lessThanOrEqualTo(844 - 336),
    );

    tester.view.resetViewInsets();
    await tester.ensureVisible(find.text('Čo sa zmenilo'));
    await tester.pumpAndSettle();
    final Finder table = find.ancestor(
      of: find.text('Dĺžka bloku na cvik'),
      matching: find.byType(DataTable),
    );
    await tester.dragFrom(
      tester.getTopLeft(table) + const Offset(150, 20),
      const Offset(-120, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
    expect(barVisible(), isTrue);
  });

  testWidgets('a tap in the calculator does not bring the hidden bar back', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester);
    await tester.dragFrom(const Offset(8, 500), const Offset(0, -360));
    await tester.pumpAndSettle();
    expect(container.read(programTabBottomBarVisibleProvider), isFalse);

    await tester.tap(_field('Zhyby, závažie (kg)'));
    await tester.pumpAndSettle();
    expect(container.read(programTabBottomBarVisibleProvider), isFalse);
    expect(find.text('1 / 3'), findsOneWidget);
  });

  testWidgets('chapter 3.1 links back to the calculator', (
    WidgetTester tester,
  ) async {
    await _open(tester);
    // The rail: last of three pages.
    await tester.tapAt(const Offset(385, 800 - 90));
    await tester.pumpAndSettle();
    expect(find.text('3 / 3'), findsOneWidget);
    expect(find.text('Tréningový plán'), findsOneWidget);
    expect(find.text('Tu si vygeneruješ plán.'), findsNothing);
    expect(find.text('3.1.1 Silový tréning'), findsNothing);
    expect(find.text('3.2 Charakteristika plánu'), findsOneWidget);

    await tester.tap(find.text('Otvoriť kalkulačku'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.byType(ProgramCalculator), findsOneWidget);
  });
}
