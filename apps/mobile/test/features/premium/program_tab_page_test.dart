import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/account/training_plan_providers.dart';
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
      title: 'Ako sa skladá tréningový plán',
      group: 3,
      startPage: 1,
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

void main() {
  testWidgets('the professional program is only for reading', (
    WidgetTester tester,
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
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('Úvodný text'), findsOneWidget);
    expect(find.byType(ProgramCalculator), findsNothing);

    // The rail: last of two pages.
    await tester.tapAt(const Offset(385, 844 - 90));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('Text kapitoly 3.1'), findsOneWidget);
  });
}
