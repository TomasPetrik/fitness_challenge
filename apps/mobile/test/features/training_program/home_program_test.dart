import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/backend/data/training_plan_sync.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/premium/active_program_provider.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/training_program/data/program_calendar_store.dart';
import 'package:fitness_challenge/features/training_program/data/program_inputs_store.dart';
import 'package:fitness_challenge/features/training_program/data/program_tutorial_store.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/presentation/pages/program_days_page.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_day_text.dart';
import 'package:fitness_challenge/features/training_program/presentation/state/program_calendar_actions.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/home_program_section.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_day_card.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_days_wheel.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/program_week_progress.dart';
import 'package:fitness_challenge/features/training_session/data/cardio_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/emom_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/interval_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/speed_fit_plan_store.dart';
import 'package:fitness_challenge/features/training_session/data/strength_plan_store.dart';
import 'package:fitness_challenge/features/training_session/domain/cardio_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/interval_plan.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../golden/golden_test_data.dart';

/// Monday 4 January 2027.
ProgramCalendar _calendar({
  PreparationLength length = PreparationLength.threeMonths,
  int longMonths = 4,
}) {
  return ProgramCalendar(
    productId: kProfessionalProgramId,
    startDate: DateTime(2027, 1, 4),
    inputs: ProgramInputs(length: length, longPreparationMonths: longMonths),
  ).withLayout(1, const ProgramWeekLayout());
}

SavedTraining _training(TrainingKind kind, DateTime at, {String? cardioMode}) {
  return SavedTraining(
    id: '$kind $at $cardioMode',
    startedAt: at,
    endedAt: at.add(const Duration(minutes: 30)),
    samples: const [],
    kind: kind,
    cardioMode: cardioMode,
  );
}

class _Account extends AccountController {
  _Account(this._programIds);

  final List<String> _programIds;

  @override
  AccountSession? build() => AccountSession(
    email: 'a@b.c',
    premium: true,
    programs: <PurchasedProgram>[
      for (final String id in _programIds) PurchasedProgram(id: id, name: id),
    ],
  );
}

/// The program chosen for the tab, without the disk.
class _ActiveProgram extends ActiveProgramController {
  _ActiveProgram(this._initial);

  final String? _initial;

  @override
  Future<String?> build() async => _initial;

  @override
  Future<void> setActive(String productId) async {
    state = AsyncData<String?>(productId);
  }
}

Future<ProviderContainer> _open(
  WidgetTester tester, {
  required DateTime now,
  ProgramCalendar? calendar,
  List<SavedTraining> history = const <SavedTraining>[],
  List<String> ownedPrograms = const <String>[kProfessionalProgramId],
  String? activeProgram,
}) async {
  tester.view.physicalSize = const Size(390, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          appBar: AppBar(actions: const <Widget>[HomeProgramCalendarButton()]),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: const <Widget>[HomeProgramSection(), Text('LIST')],
          ),
        ),
        routes: <RouteBase>[
          GoRoute(
            path: 'personalized-plan',
            builder: (_, _) => const Text('PLÁN NA MIERU'),
          ),
          GoRoute(
            path: 'training/:kind',
            builder: (_, GoRouterState state) =>
                Text('SESSION ${state.pathParameters['kind']}'),
          ),
        ],
      ),
      GoRoute(path: '/standards', builder: (_, _) => const Text('PROGRAM')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        programClockProvider.overrideWithValue(() => now),
        accountControllerProvider.overrideWith(() => _Account(ownedPrograms)),
        activeProgramIdProvider.overrideWith(
          () => _ActiveProgram(activeProgram),
        ),
        trainingHistoryRepositoryProvider.overrideWithValue(
          MemoryTrainingHistoryRepository(history),
        ),
        trainingPlanSyncProvider.overrideWith(TrainingPlanSync.offline),
        programInputsStoreProvider.overrideWithValue(
          ProgramInputsStore.memory(),
        ),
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
  return ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
}

/// The tutorial plays only when it was not [wasSeen].
Widget _withTutorial(Widget app, {bool wasSeen = true}) {
  return ProviderScope(
    overrides: [
      programTutorialStoreProvider.overrideWithValue(
        ProgramTutorialStore.memory(wasSeen: wasSeen),
      ),
    ],
    child: app,
  );
}

Future<ProgramCalendar?> _saved(ProviderContainer container) {
  return container.read(programCalendarStoreProvider).load();
}

/// A day of the week in one row with [text] in it.
Finder _row(int dayOfMonth, String text) => find.descendant(
  of: find.ancestor(
    of: find.text('$dayOfMonth'),
    matching: find.byType(ProgramDayRow),
  ),
  matching: find.text(text),
);

void main() {
  testWidgets('without a plan the owner can create it or read the program', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(
      tester,
      now: DateTime(2027, 1, 7),
      ownedPrograms: <String>[kAdvancedProgramId, kProfessionalProgramId],
      activeProgram: kAdvancedProgramId,
    );
    expect(find.text('Vytvor si plán na mieru'), findsOneWidget);
    expect(find.text('LIST'), findsOneWidget);
    final Finder create = find.widgetWithText(FilledButton, 'VYTVORIŤ PLÁN');
    final Finder read = find.widgetWithText(
      OutlinedButton,
      'Prečítať tréningový program',
    );
    expect(
      tester.getTopLeft(read).dy,
      greaterThan(tester.getBottomLeft(create).dy),
    );

    await tester.tap(create);
    await tester.pumpAndSettle();
    expect(find.text('PLÁN NA MIERU'), findsOneWidget);
    expect(
      await container.read(activeProgramIdProvider.future),
      kAdvancedProgramId,
    );
    GoRouter.of(tester.element(find.text('PLÁN NA MIERU'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(read);
    await tester.pumpAndSettle();
    expect(find.text('PROGRAM'), findsOneWidget);
    expect(container.read(ownedProgramTabIdProvider), kProfessionalProgramId);
  });

  testWidgets('a running plan hides the card and ending it brings it back', (
    WidgetTester tester,
  ) async {
    await _open(tester, calendar: _calendar(), now: DateTime(2027, 1, 7));
    expect(find.text('Vytvor si plán na mieru'), findsNothing);

    await tester.tap(find.byTooltip('Možnosti plánu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ukončiť plán'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Ukončiť plán'));
    await tester.pumpAndSettle();
    expect(find.text('Vytvor si plán na mieru'), findsOneWidget);
  });

  testWidgets(
    'a running plan opens the personalized plan screen from its menu',
    (WidgetTester tester) async {
      await _open(tester, calendar: _calendar(), now: DateTime(2027, 1, 7));
      await tester.tap(find.byTooltip('Možnosti plánu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Plán na mieru'));
      await tester.pumpAndSettle();
      expect(find.text('PLÁN NA MIERU'), findsOneWidget);
    },
  );

  testWidgets('without the program only the trainings are shown', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      now: DateTime(2027, 1, 7),
      ownedPrograms: <String>[kAdvancedProgramId],
    );
    expect(find.text('Vytvor si plán na mieru'), findsNothing);
    expect(find.text('LIST'), findsOneWidget);
    expect(find.text('Všetky tréningy'), findsNothing);
    expect(find.byTooltip('Zobraziť tréningový kalendár'), findsNothing);
  });

  testWidgets('a day trained in part fills a part of its piece', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      calendar: _calendar(),
      now: DateTime(2027, 1, 6, 9),
      history: <SavedTraining>[
        // One of the three parts of Monday, and the whole Tuesday.
        _training(TrainingKind.strength, DateTime(2027, 1, 4, 18)),
        _training(
          TrainingKind.lightCardio,
          DateTime(2027, 1, 5, 18),
          cardioMode: 'zone2',
        ),
      ],
    );
    final Finder bar = find.byType(ProgramWeekProgress);
    expect(tester.widget<ProgramWeekProgress>(bar).days, hasLength(6));
    expect(
      tester
          .widgetList<FractionallySizedBox>(
            find.descendant(
              of: bar,
              matching: find.byType(FractionallySizedBox),
            ),
          )
          .map((FractionallySizedBox box) => box.widthFactor),
      <Matcher>[closeTo(1 / 3, 0.001), equals(1)],
    );
    // Less than half of a day is not missed, but it is not done either.
    expect(_row(4, 'Čiastočne · 1 z 3'), findsOneWidget);
    expect(find.text('Vynechané'), findsNothing);
    expect(find.text('1/6'), findsOneWidget);
  });

  testWidgets('half of the parts is enough for a done day', (
    WidgetTester tester,
  ) async {
    List<SavedTraining> trained(int day) => <SavedTraining>[
      _training(TrainingKind.strength, DateTime(2027, 1, day, 17)),
      _training(TrainingKind.speedFit, DateTime(2027, 1, day, 18)),
    ];
    await _open(
      tester,
      calendar: _calendar(),
      now: DateTime(2027, 1, 5, 9),
      history: trained(4),
    );
    expect(_row(4, 'Hotové · 2 z 3'), findsOneWidget);
    expect(find.text('1/6'), findsOneWidget);
    // The bar still shows that a part is missing.
    final Finder filled = find.descendant(
      of: find.byType(ProgramWeekProgress),
      matching: find.byType(FractionallySizedBox),
    );
    expect(
      tester.widget<FractionallySizedBox>(filled).widthFactor,
      closeTo(2 / 3, 0.001),
    );
  });

  testWidgets('today counts after half and still offers the rest', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      calendar: _calendar(),
      now: DateTime(2027, 1, 4, 20),
      history: <SavedTraining>[
        _training(TrainingKind.strength, DateTime(2027, 1, 4, 17)),
        _training(TrainingKind.speedFit, DateTime(2027, 1, 4, 18)),
      ],
    );
    expect(find.text('1/6'), findsOneWidget);
    expect(find.text('ŠTART: ŠPRINTY'), findsOneWidget);
  });

  testWidgets('the week shows done, missed, today, and planned days', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(
      tester,
      calendar: _calendar(),
      now: DateTime(2027, 1, 6, 9),
      history: <SavedTraining>[
        _training(
          TrainingKind.lightCardio,
          DateTime(2027, 1, 5, 18),
          cardioMode: 'zone2',
        ),
      ],
    );
    expect(find.text('TÝŽDEŇ 1 Z 12'), findsOneWidget);
    expect(find.text('1/6'), findsOneWidget);
    expect(find.text('tento týždeň'), findsOneWidget);
    expect(find.bySemanticsLabel('1/6 hotových'), findsOneWidget);
    expect(find.text('Celý plán'), findsOneWidget);
    expect(_row(4, 'Sila + SpeedFIT + Šprinty'), findsOneWidget);
    expect(_row(4, 'Vynechané'), findsOneWidget);
    expect(_row(5, 'Hotové'), findsOneWidget);
    expect(find.text('DNES, STREDA 6. JANUÁRA'), findsOneWidget);
    expect(_row(10, 'Voľno'), findsOneWidget);

    // The setups of Wednesday are already in the trainings.
    expect((await _saved(container))?.applied, (week: 1, day: 2));
    final CardioSetup? cardio = await container
        .read(cardioPlanStoreProvider)
        .load();
    expect(cardio?.mode, CardioMode.steady);

    await tester.tap(find.text('ŠTART: EMOM'));
    await tester.pumpAndSettle();
    expect(find.text('SESSION emom'), findsOneWidget);
  });

  testWidgets('a training from the list moves the plan to its next part', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      calendar: _calendar(),
      now: DateTime(2027, 1, 6, 9),
      history: <SavedTraining>[
        _training(TrainingKind.emom, DateTime(2027, 1, 6, 8)),
      ],
    );
    expect(find.text('Presunúť na iný deň'), findsNothing);
    await tester.tap(find.text('ŠTART: TEMPO 70–80 %'));
    await tester.pumpAndSettle();
    expect(find.text('SESSION cardio'), findsOneWidget);
  });

  testWidgets('strength shows the planned weights, today and in the detail', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      calendar: _calendar(),
      now: DateTime(2027, 1, 5, 9),
      history: <SavedTraining>[
        _training(TrainingKind.strength, DateTime(2027, 1, 4, 9)),
      ],
    );
    expect(find.text('16,25 kg'), findsNothing);

    // A past day opens in the card of today, without the move when trained.
    await tester.tap(_row(4, 'Čiastočne · 1 z 3'));
    await tester.pumpAndSettle();
    final Finder card = find.byType(ProgramDayCard).last;
    Finder shown(String text) =>
        find.descendant(of: card, matching: find.text(text));
    expect(shown('PONDELOK 4. JANUÁRA'), findsOneWidget);
    expect(shown('16,25 kg'), findsOneWidget);
    expect(shown('145 kg'), findsOneWidget);
    expect(shown('ČIASTOČNE · 1 Z 3'), findsOneWidget);
    expect(
      find.text('Dva dni si vymenia miesto, len v tomto týždni.'),
      findsNothing,
    );
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();

    // A coming one can be moved.
    await tester.tap(_row(9, 'Kratšia sila + Kratší EMOM'));
    await tester.pumpAndSettle();
    expect(shown('SOBOTA 9. JANUÁRA'), findsOneWidget);
    expect(shown('16,25 kg'), findsOneWidget);
    expect(
      find.text('Dva dni si vymenia miesto, len v tomto týždni.'),
      findsOneWidget,
    );
  });

  test('strength counts the warm-up of 30 minutes and of each next lift', () {
    final AppLocalizations l10n = lookupAppLocalizations(const Locale('sk'));
    int minutes(PreparationLength length, int week, List<ProgramPart> parts) {
      final ProgramCalendar calendar = _calendar(length: length);
      return programDayMinutes(<ProgramPartDetail>[
        for (final ProgramPart part in parts)
          ProgramPartDetail.of(
            l10n,
            part: part,
            week: week,
            schedule: calendar.scheduleOf(week),
            level: calendar.inputs.level,
          ),
      ]);
    }

    // The same as the strength training in the list of all trainings.
    expect(
      minutes(PreparationLength.fourMonthsOrMore, 1, <ProgramPart>[
        ProgramPart.strengthA,
      ]),
      90,
    );
    expect(l10n.durationStrength, '90 min');
    expect(
      minutes(PreparationLength.threeMonths, 1, <ProgramPart>[
        ProgramPart.strength,
        ProgramPart.speedFit,
        ProgramPart.sprint,
      ]),
      120,
    );
    expect(
      minutes(PreparationLength.threeMonths, 1, <ProgramPart>[
        ProgramPart.halfStrength,
        ProgramPart.halfEmom,
      ]),
      80,
    );
  });

  testWidgets('today with strength has the weights on Home', (
    WidgetTester tester,
  ) async {
    await _open(tester, calendar: _calendar(), now: DateTime(2027, 1, 4, 9));
    expect(find.text('DNES, PONDELOK 4. JANUÁRA'), findsOneWidget);
    expect(find.text('16,25 kg'), findsOneWidget);
    expect(find.text('145 kg'), findsOneWidget);
  });

  testWidgets('the calendar opens from the app bar and from the menu', (
    WidgetTester tester,
  ) async {
    await _open(tester, calendar: _calendar(), now: DateTime(2027, 1, 6, 9));
    final Finder today = find.byKey(
      const ValueKey<String>('plan-day-2027-01-06'),
    );
    expect(today, findsNothing);
    await tester.tap(find.byTooltip('Zobraziť tréningový kalendár'));
    await tester.pumpAndSettle();
    expect(today, findsOneWidget);
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(today, findsNothing);

    await tester.tap(find.byTooltip('Možnosti plánu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zobraziť tréningový kalendár'));
    await tester.pumpAndSettle();
    expect(today, findsOneWidget);
  });

  testWidgets('the calendar ends above the home indicator of an iPhone', (
    WidgetTester tester,
  ) async {
    await _open(tester, calendar: _calendar(), now: DateTime(2027, 1, 4, 9));
    tester.view.physicalSize = const Size(393, 852);
    tester.view.padding = const FakeViewPadding(top: 59, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 59, bottom: 34);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Zobraziť tréningový kalendár'));
    await tester.pumpAndSettle();
    expect(
      tester
          .getBottomLeft(
            find.descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(SingleChildScrollView),
            ),
          )
          .dy,
      852 - 34,
    );
  });

  testWidgets('today changes places with another day of the week', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(
      tester,
      calendar: _calendar(),
      now: DateTime(2027, 1, 6, 9),
    );
    await tester.tap(find.text('Presunúť na iný deň'));
    await tester.pumpAndSettle();
    await tester.tap(_row(7, 'Ľahké kardio').last);
    await tester.pumpAndSettle();

    expect((await _saved(container))?.moves, <int, List<int>>{
      1: <int>[0, 1, 3, 2, 4, 5, 6],
    });
    expect(_row(7, 'EMOM + Tempo 70–80 %'), findsOneWidget);
    expect(find.text('ĽAHKÉ KARDIO'), findsOneWidget);
    // The cardio screen follows the new content of the day.
    expect(
      (await container.read(cardioPlanStoreProvider).load())?.mode,
      CardioMode.zone2,
    );
  });

  testWidgets('a new phase explains itself and waits for its days', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(
      tester,
      calendar: _calendar(length: PreparationLength.fourMonthsOrMore),
      now: DateTime(2027, 2, 2, 9),
    );
    // Four strength weeks are over. The page opens by itself.
    expect(find.byType(ProgramDaysPage), findsOneWidget);
    expect(find.textContaining('Komplexná fáza ·'), findsOneWidget);
    expect(
      find.textContaining('Plán prechádza do ďalšej časti'),
      findsOneWidget,
    );
    expect(find.text('Pondelok 1. februára'), findsOneWidget);
    await tester.tap(find.byTooltip('Späť'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgramDaysPage), findsNothing);
    expect(find.text('Nový formát plánu'), findsOneWidget);
    expect(find.textContaining('DNES'), findsNothing);

    await tester.tap(find.text('VYBRAŤ TRÉNINGOVÉ DNI'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ProgramDaysWheel), const Offset(88, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ULOŽIŤ ROZVRH'));
    await tester.pumpAndSettle();

    expect(find.text('DNES, UTOROK 2. FEBRUÁRA'), findsOneWidget);
    expect(find.text('ŠTART: SILA'), findsOneWidget);
    final ProgramCalendar? saved = await _saved(container);
    expect(saved?.layouts.keys, <int>[1, 5]);
    expect(
      (await container.read(strengthPlanStoreProvider).load())?.program?.week,
      5,
    );
  });

  testWidgets('ending the plan clears Home and keeps the setups', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(
      tester,
      calendar: _calendar(),
      now: DateTime(2027, 1, 6, 9),
    );
    await tester.tap(find.byTooltip('Možnosti plánu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ukončiť plán'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Ukončiť plán'));
    await tester.pumpAndSettle();
    expect(find.text('Všetky tréningy'), findsNothing);
    expect(find.byTooltip('Zobraziť tréningový kalendár'), findsNothing);
    expect((await _saved(container))?.isEnded, isTrue);
    expect(
      (await container.read(strengthPlanStoreProvider).load())?.program,
      isNotNull,
    );
  });

  testWidgets('a finished plan says so', (WidgetTester tester) async {
    await _open(
      tester,
      calendar: _calendar(length: PreparationLength.oneMonth),
      now: DateTime(2027, 2, 1),
    );
    expect(find.text('Plán je dokončený'), findsOneWidget);
  });

  testWidgets('days are dragged, rotated, and changed to a day off', (
    WidgetTester tester,
  ) async {
    // Short enough for the page to scroll.
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    ProgramCalendar? result;
    await tester.pumpWidget(
      _withTutorial(
        MaterialApp(
          locale: const Locale('sk'),
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () async => result = await showProgramDays(
                context,
                calendar: _calendar(),
                week: 1,
                reason: ProgramDaysReason.newPlan,
                now: DateTime(2027),
              ),
              child: const Text('OPEN'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    expect(find.text('Komplexná fáza · 6 tréningov týždenne'), findsOneWidget);
    expect(find.text('Pondelok 4. januára'), findsOneWidget);
    expect(find.text('Nedeľa 28. marca'), findsOneWidget);

    Finder tile(int position) =>
        find.byKey(ValueKey<String>('program-day-$position'));
    final Finder reset = find.byTooltip('Obnoviť predvolené').hitTestable();
    expect(reset, findsNothing);
    // Moved days and a day off both return.
    await tester.tap(tile(1));
    await tester.drag(find.byType(ProgramDaysWheel), const Offset(88, 0));
    await tester.pumpAndSettle();
    expect(find.text('Komplexná fáza · 5 tréningov týždenne'), findsOneWidget);
    await tester.tap(reset);
    await tester.pumpAndSettle();
    expect(find.text('Komplexná fáza · 6 tréningov týždenne'), findsOneWidget);
    expect(
      find.descendant(of: tile(0), matching: find.text('SILA')),
      findsOneWidget,
    );
    expect(reset, findsNothing);

    // Dragging down moves the day, not the page, and needs no hold.
    expect(
      Scrollable.of(tester.element(tile(0))).position.maxScrollExtent,
      greaterThan(0),
    );
    for (var time = 0; time < 2; time++) {
      final Offset from = tester.getCenter(tile(0));
      final TestGesture down = await tester.startGesture(from);
      await down.moveBy(const Offset(0, 20));
      await down.moveTo(tester.getCenter(tile(4)));
      await tester.pump();
      await down.up();
      await tester.pumpAndSettle();
      expect(tester.getCenter(tile(0)), from);
      expect(
        find.descendant(of: tile(4), matching: find.text('SILA')),
        time == 0 ? findsOneWidget : findsNothing,
      );
      expect(reset, time == 0 ? findsOneWidget : findsNothing);
    }

    // Strength cannot be given up, light cardio can.
    await tester.tap(tile(0));
    await tester.tap(tile(1));
    await tester.pumpAndSettle();
    expect(find.text('Komplexná fáza · 5 tréningov týždenne'), findsOneWidget);

    final TestGesture drag = await tester.startGesture(
      tester.getCenter(tile(2)),
    );
    await drag.moveBy(const Offset(20, 0));
    await drag.moveTo(tester.getCenter(tile(3)));
    await tester.pump();
    await drag.up();
    await tester.pumpAndSettle();
    // EMOM now touches the simulation.
    expect(find.textContaining('Ťažké tréningy idú po sebe'), findsOneWidget);

    // Between two days the training is on its way out of one and into the next.
    Finder label(int position, String text) =>
        find.descendant(of: tile(position), matching: find.text(text));
    final double before = tester.getCenter(label(0, 'SILA')).dx;
    final TestGesture turn = await tester.startGesture(
      tester.getCenter(find.byType(ProgramDaysWheel)),
    );
    await turn.moveBy(const Offset(20, 0));
    await turn.moveBy(const Offset(35, 0));
    await tester.pump();
    final double out = tester.getCenter(label(0, 'SILA')).dx;
    final double into = tester.getCenter(label(1, 'SILA')).dx;
    expect(out, greaterThan(before));
    expect(into, greaterThan(out));
    expect(into, lessThan(tester.getCenter(tile(1)).dx));
    // The name of the day does not move.
    expect(
      tester
          .widgetList(label(0, 'Po'))
          .indexed
          .map((entry) => tester.getCenter(label(0, 'Po').at(entry.$1)))
          .toSet(),
      hasLength(1),
    );
    // Released before the half, it returns.
    await tester.pump(const Duration(seconds: 1));
    await turn.up();
    await tester.pumpAndSettle();
    expect(tester.getCenter(label(0, 'SILA')).dx, before);
    expect(label(1, 'SILA'), findsNothing);

    await tester.drag(find.byType(ProgramDaysWheel), const Offset(88, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('VYTVORIŤ ROZVRH'));
    await tester.pumpAndSettle();
    final ProgramWeekLayout? layout = result?.confirmedLayoutOf(1);
    expect(layout?.order, <int>[6, 0, 1, 3, 2, 4, 5]);
    expect(layout?.restDays, <int>{1});
  });

  testWidgets('the whole plan opens by months with the chosen days', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _withTutorial(
        MaterialApp(
          locale: const Locale('sk'),
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ProgramDaysPage(
            calendar: ProgramCalendar(
              productId: kProfessionalProgramId,
              startDate: DateTime(2027, 1, 4),
              inputs: const ProgramInputs(),
            ),
            week: 1,
            reason: ProgramDaysReason.newPlan,
            now: DateTime(2027),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // One day later: strength from Monday goes to Tuesday.
    await tester.drag(find.byType(ProgramDaysWheel), const Offset(88, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prezrieť celý plán'));
    await tester.pumpAndSettle();

    Finder day(String date) => find.byKey(ValueKey<String>('plan-day-$date'));
    Finder inDay(String date, String text) =>
        find.descendant(of: day(date), matching: find.text(text));
    expect(find.text('Január 2027'), findsOneWidget);
    expect(inDay('2027-01-05', 'Sila'), findsOneWidget);
    // Before the plan there is only the date.
    expect(
      find.descendant(of: day('2027-01-01'), matching: find.byType(Text)),
      findsOneWidget,
    );
    await tester.tap(day('2027-01-05'));
    await tester.pumpAndSettle();
    expect(find.text('UTOROK 5. JANUÁRA'), findsOneWidget);
    expect(find.text('Týždeň 1 z 8 · Komplexná fáza'), findsOneWidget);

    // The plan has no December, and it ends on 28 February.
    IconButton arrow(IconData icon) =>
        tester.widget<IconButton>(find.widgetWithIcon(IconButton, icon));
    expect(arrow(Icons.chevron_left).onPressed, isNull);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('Február 2027'), findsOneWidget);
    expect(arrow(Icons.chevron_right).onPressed, isNull);
    expect(inDay('2027-02-26', 'Test'), findsOneWidget);
    await tester.tap(day('2027-02-28'));
    await tester.pumpAndSettle();
    expect(find.text('Deň súťaže'), findsOneWidget);
    await tester.fling(day('2027-02-10'), const Offset(200, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Január 2027'), findsOneWidget);
  });

  testWidgets('the end of a running plan changes from this week on', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(
      tester,
      calendar: _calendar(),
      now: DateTime(2027, 2, 1, 9),
    );
    await tester.tap(find.byTooltip('Možnosti plánu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upraviť tréningové dni'));
    await tester.pumpAndSettle();
    expect(find.text('KONIEC PLÁNU · 12 TÝŽDŇOV'), findsOneWidget);
    expect(find.textContaining('prepočítajú na nový koniec'), findsNothing);
    await tester.tap(find.byTooltip('Zmeniť koniec plánu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Sobota 20. marca'), findsOneWidget);
    expect(find.text('KONIEC PLÁNU · 10 TÝŽDŇOV A 6 DNÍ'), findsOneWidget);
    expect(find.textContaining('prepočítajú na nový koniec'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ULOŽIŤ ROZVRH'));
    await tester.pumpAndSettle();

    expect(find.text('TÝŽDEŇ 5 Z 11'), findsOneWidget);
    final ProgramCalendar? saved = await _saved(container);
    expect(saved?.endDate, DateTime(2027, 3, 20));
    // It was on, the tap turned it off.
    expect(saved?.inputs.endsWithCompetition, isFalse);
    expect(saved?.pastEnds.keys, <int>[4]);
    expect(saved?.applied, (week: 5, day: 0));
    expect(
      (await container.read(strengthPlanStoreProvider).load())?.program?.week,
      5,
    );
  });

  testWidgets('the last week ends with the competition', (
    WidgetTester tester,
  ) async {
    await _open(
      tester,
      calendar:
          ProgramCalendar(
                productId: kProfessionalProgramId,
                startDate: DateTime(2027, 1, 4),
                inputs: const ProgramInputs().withEnd(
                  DateTime(2027, 3, 20),
                  from: DateTime(2027, 1, 4),
                  isCompetition: true,
                ),
              )
              .withLayout(1, const ProgramWeekLayout())
              .withLayout(8, const ProgramWeekLayout()),
      now: DateTime(2027, 3, 18, 9),
    );
    expect(find.text('TÝŽDEŇ 11 Z 11'), findsOneWidget);
    expect(_row(17, 'Kratšia sila + Šprinty'), findsOneWidget);
    // The test is today. Its day is fixed.
    expect(find.text('TEST FITNESS CHALLENGE'), findsOneWidget);
    expect(find.textContaining('22 min'), findsOneWidget);
    expect(find.text('Choď na 90 %, nie na maximum.'), findsOneWidget);
    expect(find.text('Presunúť na iný deň'), findsNothing);
    expect(_row(19, 'Mobilita + Ľahké kardio'), findsOneWidget);
    expect(_row(20, 'Deň súťaže'), findsOneWidget);
    expect(find.text('21'), findsNothing);
  });

  testWidgets('the tutorial plays once and again from the info icon', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    ProgramCalendar? result;
    await tester.pumpWidget(
      _withTutorial(
        wasSeen: false,
        MaterialApp(
          locale: const Locale('sk'),
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () async => result = await showProgramDays(
                context,
                calendar: _calendar(),
                week: 1,
                reason: ProgramDaysReason.newPlan,
                now: DateTime(2027),
              ),
              child: const Text('OPEN'),
            ),
          ),
        ),
      ),
    );
    // The gestures repeat, so nothing settles while the tutorial is open.
    Future<void> wait([int milliseconds = 600]) async {
      for (var passed = 0; passed < milliseconds; passed += 100) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    // The copy over the page is the last one.
    Finder shown(int position, String text) => find.descendant(
      of: find.byKey(ValueKey<String>('program-day-$position')).last,
      matching: find.text(text),
    );
    final Finder turn = find.text('Otoč koliesko a posunieš celý týždeň');
    final Finder swap = find.text('Potiahni deň na iný a vymenia sa');
    final Finder rest = find.text('Ťukni na ľahké kardio a zmeníš ho na voľno');

    await tester.tap(find.text('OPEN'));
    await wait(1500);
    expect(turn, findsOneWidget);
    expect(
      tester.getTopLeft(
        find.byKey(const ValueKey<String>('program-day-0')).last,
      ),
      tester.getTopLeft(
        find.byKey(const ValueKey<String>('program-day-0')).first,
      ),
    );
    // The week turns by two days.
    await wait(1800);
    expect(shown(2, 'SILA'), findsOneWidget);

    await tester.tap(find.text('Ďalej'));
    await wait(2500);
    expect(swap, findsOneWidget);
    // Monday and Sunday changed places.
    expect(shown(6, 'SILA'), findsOneWidget);

    await tester.tap(find.text('Ďalej'));
    await wait(300);
    expect(rest, findsOneWidget);
    expect(shown(1, 'VOĽNO'), findsNothing);
    await wait(1200);
    expect(shown(1, 'VOĽNO'), findsOneWidget);
    expect(find.text('Preskočiť'), findsNothing);
    await tester.tap(find.text('Rozumiem'));
    await tester.pumpAndSettle();
    expect(rest, findsNothing);
    // Nothing of it stayed in the plan.
    expect(find.byTooltip('Obnoviť predvolené').hitTestable(), findsNothing);

    await tester.tap(find.byTooltip('Ako upraviť dni'));
    await wait();
    expect(turn, findsOneWidget);
    await tester.tap(find.text('Preskočiť'));
    await tester.pumpAndSettle();
    expect(turn, findsNothing);

    await tester.tap(find.text('VYTVORIŤ ROZVRH'));
    await tester.pumpAndSettle();
    expect(result?.confirmedLayoutOf(1)?.isStandard, isTrue);
    await tester.tap(find.text('OPEN'));
    await wait(1500);
    expect(turn, findsNothing);
  });
}
