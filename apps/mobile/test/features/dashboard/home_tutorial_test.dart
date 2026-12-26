import 'dart:async';

import 'package:fitness_challenge/app/router/screen_visibility.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/widgets/gesture_tutorial.dart';
import 'package:fitness_challenge/app/widgets/info_bottom_sheet.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/app_update/presentation/app_update_controller.dart';
import 'package:fitness_challenge/features/backend/data/training_plan_sync.dart';
import 'package:fitness_challenge/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/training_program/data/program_calendar_store.dart';
import 'package:fitness_challenge/features/training_program/data/program_tutorial_store.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../golden/golden_test_data.dart';

class _Account extends AccountController {
  _Account({required this.owns});

  final bool owns;

  @override
  AccountSession? build() => _session(owns: owns);

  void buy() => state = AsyncData<AccountSession?>(_session(owns: true));

  static AccountSession _session({required bool owns}) => AccountSession(
    email: 'a@b.c',
    premium: owns,
    programs: <PurchasedProgram>[
      if (owns) const PurchasedProgram(id: kProfessionalProgramId, name: 'P'),
    ],
  );
}

class _Athlete extends AthleteProfileController {
  @override
  AthleteProfileState build() => const AthleteProfileLoading();
}

class _NoUpdate extends AppUpdateController {
  @override
  AppUpdateState build() => const AppUpdateUnknown();
}

final Finder _read = find.text('Najprv si prečítaj tréningový program');
final Finder _create = find.text('Potom si vytvor plán na mieru');
final Finder _info = find.byTooltip('Ako začať');

Future<ProviderContainer> _open(
  WidgetTester tester, {
  bool owns = true,
  bool wasSeen = false,
  Size size = const Size(390, 844),
  Locale locale = const Locale('sk'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // Home is a tab inside the page with all tabs, as in the app.
  final GoRouter router = GoRouter(
    observers: <NavigatorObserver>[rootRouteObserver],
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (_, _, StatefulNavigationShell shell) => shell,
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(path: '/', builder: (_, _) => const DashboardPage()),
            ],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        accountControllerProvider.overrideWith(() => _Account(owns: owns)),
        athleteProfileProvider.overrideWith(_Athlete.new),
        appUpdateControllerProvider.overrideWith(_NoUpdate.new),
        trainingHistoryRepositoryProvider.overrideWithValue(
          MemoryTrainingHistoryRepository(const []),
        ),
        trainingPlanSyncProvider.overrideWith(TrainingPlanSync.offline),
        programCalendarStoreProvider.overrideWithValue(
          ProgramCalendarStore.memory(),
        ),
        homeTutorialStoreProvider.overrideWithValue(
          ProgramTutorialStore.memory(wasSeen: wasSeen),
        ),
      ],
      child: MaterialApp.router(
        locale: locale,
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await _wait(tester);
  return ProviderScope.containerOf(tester.element(find.byType(DashboardPage)));
}

/// The finger repeats, so nothing settles while the tutorial is open.
Future<void> _wait(WidgetTester tester, [int milliseconds = 1000]) async {
  for (var passed = 0; passed < milliseconds; passed += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Where the finger points while it is down.
Future<Offset> _touch(WidgetTester tester) async {
  while (tester.widget<TutorialFinger>(find.byType(TutorialFinger)).press < 1) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  // A frame later the finger is where the last one put it.
  return tester.getTopLeft(find.byType(TutorialFinger)) + TutorialFinger.tip;
}

void main() {
  testWidgets('shows reading the program first, then creating the plan', (
    WidgetTester tester,
  ) async {
    await _open(tester);
    expect(_read, findsOneWidget);
    // The copy lies exactly over the card.
    final Finder readButton = find.byType(OutlinedButton);
    final Finder createButton = find.text('VYTVORIŤ PLÁN');
    expect(readButton, findsNWidgets(2));
    expect(tester.getRect(readButton.last), tester.getRect(readButton.first));
    expect(
      tester.getRect(readButton.first).contains(await _touch(tester)),
      isTrue,
    );

    await tester.tap(find.text('Ďalej'));
    await tester.pump();
    expect(_create, findsOneWidget);
    expect(find.text('Preskočiť'), findsNothing);
    final Rect create = tester.getRect(
      find.ancestor(
        of: createButton.first,
        matching: find.byType(FilledButton),
      ),
    );
    expect(create.contains(await _touch(tester)), isTrue);

    await tester.tap(find.text('Rozumiem'));
    await tester.pumpAndSettle();
    expect(_create, findsNothing);

    // Again from the info icon, also when the card is scrolled away.
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.tap(_info);
    await _wait(tester);
    expect(_read, findsOneWidget);
    await tester.tap(find.text('Preskočiť'));
    await tester.pumpAndSettle();
    expect(_read, findsNothing);
  });

  testWidgets('plays only once', (WidgetTester tester) async {
    await _open(tester, wasSeen: true);
    expect(_read, findsNothing);
    expect(_info, findsOneWidget);
  });

  testWidgets('waits until the message about the purchase is closed', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await _open(tester, owns: false);
    expect(_read, findsNothing);
    expect(_info, findsNothing);

    (container.read(accountControllerProvider.notifier) as _Account).buy();
    unawaited(
      showInfoBottomSheet(
        tester.element(find.byType(DashboardPage)),
        title: 'KÚPENÉ',
        message: '',
        actionLabel: 'POKRAČOVAŤ',
      ),
    );
    // Nothing repeats under the sheet.
    await tester.pumpAndSettle();
    expect(find.text('KÚPENÉ'), findsOneWidget);
    expect(_read, findsNothing);

    await tester.tap(find.text('POKRAČOVAŤ'));
    await _wait(tester);
    expect(find.text('KÚPENÉ'), findsNothing);
    expect(_read, findsOneWidget);
  });

  testWidgets('the buttons stay above the step card on a small phone', (
    WidgetTester tester,
  ) async {
    await _open(tester, size: const Size(320, 568));
    expect(
      tester.getBottomLeft(find.byType(OutlinedButton).last).dy,
      lessThan(tester.getTopLeft(_read).dy),
    );
  });
}
