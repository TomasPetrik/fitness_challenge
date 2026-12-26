import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/account/presentation/training_plan_reader.dart';
import 'package:fitness_challenge/features/account/training_plan_providers.dart';
import 'package:fitness_challenge/features/premium/data/program_reading_store.dart';
import 'package:fitness_challenge/features/premium/domain/program_reading.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/features/premium/presentation/pages/program_tab_page.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_calculator.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const TrainingPlanDocument _plan = TrainingPlanDocument(
  title: 'Plán',
  license: '',
  chapters: <TrainingPlanChapter>[
    TrainingPlanChapter(
      id: 'intro',
      title: 'Úvod',
      group: 0,
      startPage: 0,
      pageCount: 1,
    ),
    TrainingPlanChapter(
      id: 'plan',
      title: '3. Ako sa skladá tréningový plán',
      group: 3,
      startPage: 1,
      pageCount: 1,
    ),
    TrainingPlanChapter(
      id: 'discipline',
      title: '4. Športová disciplína',
      group: 4,
      startPage: 2,
      pageCount: 1,
    ),
    TrainingPlanChapter(
      id: 'tests',
      title: 'Príloha A – Testovacie protokoly',
      group: 5,
      startPage: 3,
      pageCount: 1,
    ),
  ],
  pages: <TrainingPlanPage>[
    TrainingPlanPage(
      blocks: <TrainingPlanBlock>[
        TrainingPlanBlock(type: 'paragraph', text: 'Úvodný text'),
      ],
    ),
    TrainingPlanPage(
      blocks: <TrainingPlanBlock>[
        TrainingPlanBlock(
          type: 'heading',
          level: 3,
          text: '3.1 Charakteristika plánu',
        ),
        TrainingPlanBlock(type: 'paragraph', text: 'Text kapitoly 3.1'),
        TrainingPlanBlock(type: 'heading', level: 3, text: '3.2 Fázy'),
      ],
    ),
    TrainingPlanPage(
      blocks: <TrainingPlanBlock>[
        TrainingPlanBlock(
          type: 'heading',
          level: 3,
          text: '4.1 Charakteristika disciplíny',
        ),
      ],
    ),
    TrainingPlanPage(
      blocks: <TrainingPlanBlock>[
        TrainingPlanBlock(type: 'heading', level: 3, text: 'A.1 Hodnoty'),
      ],
    ),
  ],
);

class _Account extends AccountController {
  @override
  AccountSession? build() => const AccountSession(
    email: 'a@b.c',
    premium: true,
    programs: <PurchasedProgram>[
      PurchasedProgram(id: kProfessionalProgramId, name: 'PLÁN'),
    ],
  );

  @override
  Future<TrainingPlanDocument> programPlan(String productId) async => _plan;
}

class _PlanCache extends TrainingPlanMemoryCache {
  @override
  Map<String, TrainingPlanDocument> build() => <String, TrainingPlanDocument>{
    kProfessionalProgramId: _plan,
  };
}

Future<GoRouter> _pumpTab(
  WidgetTester tester,
  ProgramReadingStore store,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (_, _) =>
            const ProgramTabPage(productId: kProfessionalProgramId),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        accountControllerProvider.overrideWith(_Account.new),
        trainingPlanCacheProvider.overrideWith(_PlanCache.new),
        programReadingStoreProvider.overrideWithValue(store),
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
  return router;
}

void main() {
  testWidgets('the contents list collapsed chapters in their groups', (
    WidgetTester tester,
  ) async {
    await _pumpTab(tester, ProgramReadingStore.memory());
    expect(find.text('Rýchly štart'), findsOneWidget);
    expect(find.text('Metodika'), findsOneWidget);
    expect(find.text('Prílohy'), findsOneWidget);
    expect(find.text('Ako sa skladá tréningový plán'), findsOneWidget);
    expect(find.text('2 časti · 1 min'), findsOneWidget);
    // The cover has no chapter of its own.
    expect(find.text('Úvod'), findsNothing);
    expect(find.text('Fázy'), findsNothing);
    expect(find.byType(TrainingPlanReader), findsNothing);
    expect(find.byType(ProgramCalculator), findsNothing);

    await tester.tap(find.text('Ako sa skladá tréningový plán'));
    await tester.pumpAndSettle();
    expect(find.text('Fázy'), findsOneWidget);

    // Opening another chapter closes this one, and a second tap closes it.
    await tester.tap(find.text('Športová disciplína'));
    await tester.pumpAndSettle();
    expect(find.text('Fázy'), findsNothing);
    expect(find.text('Charakteristika disciplíny'), findsOneWidget);
    await tester.tap(find.text('Športová disciplína'));
    await tester.pumpAndSettle();
    expect(find.text('Charakteristika disciplíny'), findsNothing);
  });

  testWidgets('reading marks parts and goes on where it stopped', (
    WidgetTester tester,
  ) async {
    final ProgramReadingStore store = ProgramReadingStore.memory();
    final GoRouter router = await _pumpTab(tester, store);
    expect(find.text('Začať čítať'), findsOneWidget);
    await tester.tap(find.text('3.1 Charakteristika plánu'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 4'), findsOneWidget);
    expect(find.text('Text kapitoly 3.1'), findsOneWidget);

    // Both parts are on one short page, which counts when it is left ahead.
    await tester.tap(
      find.widgetWithText(OutlinedButton, '4.1 Charakteristika disciplíny'),
    );
    await tester.pumpAndSettle();
    expect(find.text('3 / 4'), findsOneWidget);
    expect((await store.load())[kProfessionalProgramId]!.read, <String>{
      'plan/3.1',
      'plan/3.2',
    });

    // The system back returns to the contents with the chapter open.
    await router.routerDelegate.popRoute();
    await tester.pumpAndSettle();
    expect(find.byType(TrainingPlanReader), findsNothing);
    expect(find.text('Prečítané'), findsOneWidget);
    expect(find.text('Charakteristika disciplíny'), findsOneWidget);
    expect(find.text('Pokračovať v čítaní'), findsOneWidget);
    expect(find.text('4.1 Charakteristika disciplíny'), findsOneWidget);
  });

  testWidgets('the button continues the unread part on its page', (
    WidgetTester tester,
  ) async {
    await _pumpTab(
      tester,
      ProgramReadingStore.memory(const <String, ProgramReading>{
        kProfessionalProgramId: ProgramReading(
          read: <String>{'plan/3.1'},
          partId: 'discipline/4.1',
        ),
      }),
    );
    expect(find.text('Prečítané 1 z 2 · 1 min'), findsOneWidget);
    await tester.tap(find.text('4.1 Charakteristika disciplíny'));
    await tester.pumpAndSettle();
    expect(find.text('3 / 4'), findsOneWidget);
    await tester.tap(find.byTooltip('Späť na obsah'));
    await tester.pumpAndSettle();
    expect(find.text('Rýchly štart'), findsOneWidget);
  });
}
