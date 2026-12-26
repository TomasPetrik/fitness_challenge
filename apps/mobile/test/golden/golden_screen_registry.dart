import 'dart:async';

import 'package:fitness_challenge/app/widgets/launch_splash.dart';
import 'package:fitness_challenge/features/account/presentation/account_pages.dart';
import 'package:fitness_challenge/features/account/presentation/my_account_page.dart';
import 'package:fitness_challenge/features/account/presentation/program_plan_page.dart';
import 'package:fitness_challenge/features/app_update/presentation/update_prompt.dart';
import 'package:fitness_challenge/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:fitness_challenge/features/debug/presentation/api_call_log_entry_detail_page.dart';
import 'package:fitness_challenge/features/debug/presentation/api_call_log_page.dart';
import 'package:fitness_challenge/features/device/presentation/pages/device_page.dart';
import 'package:fitness_challenge/features/entry/presentation/sync_pages.dart';
import 'package:fitness_challenge/features/entry/presentation/welcome_page.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/pages/device_scan_page.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/presentation/pages/training_history_page.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/features/premium/presentation/pages/exercises_tab_page.dart';
import 'package:fitness_challenge/features/premium/presentation/pages/my_plans_page.dart';
import 'package:fitness_challenge/features/premium/presentation/pages/paywall_page.dart';
import 'package:fitness_challenge/features/profile/presentation/pages/onboarding_page.dart';
import 'package:fitness_challenge/features/progression/presentation/pages/progression_page.dart';
import 'package:fitness_challenge/features/progression/presentation/widgets/progress_spark.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/pages/standards_reference_page.dart';
import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:fitness_challenge/features/training_program/domain/program_inputs.dart';
import 'package:fitness_challenge/features/training_program/presentation/pages/program_days_page.dart';
import 'package:fitness_challenge/features/training_session/presentation/pages/training_session_page.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/interrupted_training_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/short_training_save_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/strength_warmup_dialog.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/training_end_screen.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_test_data.dart';

enum GoldenGroup { screens, states }

enum GoldenHistory { rich, empty, few, error, loading }

enum GoldenAccountMode { member, free, guest }

enum GoldenProfileMode { ready, goldOnly, needed }

enum GoldenUpdateMode { none, available, required }

enum GoldenHeartMode { live, ready, scanning, bluetoothOff, permissionDenied }

typedef GoldenPrepare = Future<void> Function(WidgetTester tester);

/// One screenshot of a real screen or a meaningful state of that screen.
class GoldenShot {
  const GoldenShot({
    required this.id,
    required this.title,
    required this.location,
    required this.page,
    this.group = GoldenGroup.screens,
    this.history = GoldenHistory.rich,
    this.account = GoldenAccountMode.member,
    this.profile = GoldenProfileMode.ready,
    this.update = GoldenUpdateMode.none,
    this.heart = GoldenHeartMode.live,
    this.scroll = false,
    this.keyboard = false,
    this.opensSetup = false,
    this.speedFitIntroSeen,
    this.calendar,
    this.now,
    this.prepare,
  });

  final String id;
  final String title;
  final String location;
  final Widget Function() page;
  final GoldenGroup group;
  final GoldenHistory history;
  final GoldenAccountMode account;
  final GoldenProfileMode profile;
  final GoldenUpdateMode update;
  final GoldenHeartMode heart;
  final bool scroll;
  final bool keyboard;

  /// Gold, Silver, Bronze, EMOM, cardio, and strength open a setup dialog
  /// before the work screen. The export waits for that dialog.
  final bool opensSetup;

  /// When set, writes or removes the Speed Fit intro flag before the pump.
  final bool? speedFitIntroSeen;

  /// Training plan being followed, and the day the plan is looked at.
  final ProgramCalendar? calendar;
  final DateTime? now;
  final GoldenPrepare? prepare;

  String get folder => group == GoldenGroup.screens ? 'screens' : 'states';
}

final ProgramCalendar _goldenCalendar = ProgramCalendar(
  productId: kProfessionalProgramId,
  startDate: DateTime(2027, 1, 4),
  inputs: const ProgramInputs(length: PreparationLength.threeMonths),
).withLayout(1, const ProgramWeekLayout());

/// The plan the finished trainings of the fixtures belong to.
final ProgramCalendar _progressCalendar = ProgramCalendar(
  productId: kProfessionalProgramId,
  startDate: DateTime(2026, 10, 19),
  inputs: const ProgramInputs(
    length: PreparationLength.threeMonths,
    bodyWeightKg: 78,
    lifts: <StrengthLift, LiftResult>{
      StrengthLift.pullUp: LiftResult(loadKg: 28),
      StrengthLift.dip: LiftResult(loadKg: 40),
      StrengthLift.deadlift: LiftResult(loadKg: 100),
    },
  ),
);

Future<void> _tapGolden(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

/// Every screen the export pumps. The same list is used on every device.
List<GoldenShot> goldenScreenRegistry() {
  final shots = <GoldenShot>[
    const GoldenShot(
      id: 'launch_splash',
      title: 'Launch splash',
      location: '/start',
      page: LaunchSplash.new,
    ),
    const GoldenShot(
      id: 'welcome',
      title: 'Welcome',
      location: '/welcome',
      account: GoldenAccountMode.guest,
      profile: GoldenProfileMode.needed,
      page: WelcomePage.new,
    ),
    const GoldenShot(
      id: 'welcome_email',
      title: 'Continue with email',
      location: '/welcome/email',
      account: GoldenAccountMode.guest,
      profile: GoldenProfileMode.needed,
      page: EmailContinuePage.new,
    ),
    GoldenShot(
      id: 'welcome_email_keyboard',
      title: 'Email form with keyboard',
      location: '/welcome/email',
      group: GoldenGroup.states,
      account: GoldenAccountMode.guest,
      profile: GoldenProfileMode.needed,
      keyboard: true,
      page: EmailContinuePage.new,
      prepare: (WidgetTester tester) async {
        await tester.enterText(
          find.byType(TextField).first,
          'mara.novak@example.com',
        );
        await tester.pump();
      },
    ),
    GoldenShot(
      id: 'welcome_email_error',
      title: 'Email form validation error',
      location: '/welcome/email',
      group: GoldenGroup.states,
      account: GoldenAccountMode.guest,
      profile: GoldenProfileMode.needed,
      page: EmailContinuePage.new,
      prepare: (WidgetTester tester) async {
        await tester.enterText(find.byType(TextField).first, 'mara.novak');
        await tester.tap(find.byType(FilledButton));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      },
    ),
    const GoldenShot(
      id: 'verification_code',
      title: 'Verification code',
      location: '/welcome/code',
      account: GoldenAccountMode.guest,
      profile: GoldenProfileMode.needed,
      page: _codePage,
    ),
    const GoldenShot(
      id: 'sync_profile',
      title: 'Choose profile',
      location: '/sync/profile',
      page: ProfileChoicePage.new,
    ),
    const GoldenShot(
      id: 'sync_history',
      title: 'Choose history',
      location: '/sync/history',
      scroll: true,
      page: HistoryChoicePage.new,
    ),
    const GoldenShot(
      id: 'sync_retry',
      title: 'Sync failed',
      location: '/sync/retry',
      page: SyncRetryPage.new,
    ),
    const GoldenShot(
      id: 'onboarding',
      title: 'Onboarding',
      location: '/onboarding',
      profile: GoldenProfileMode.needed,
      account: GoldenAccountMode.guest,
      scroll: true,
      page: OnboardingPage.new,
    ),
    GoldenShot(
      id: 'onboarding_invalid_age',
      title: 'Onboarding age error',
      location: '/onboarding',
      group: GoldenGroup.states,
      profile: GoldenProfileMode.needed,
      account: GoldenAccountMode.guest,
      page: OnboardingPage.new,
      prepare: (WidgetTester tester) async {
        await tester.enterText(find.byKey(OnboardingPage.ageFieldKey), '10');
        await tester.pump();
      },
    ),
    const GoldenShot(
      id: 'onboarding_edit',
      title: 'Edit profile',
      location: '/onboarding',
      scroll: true,
      page: _editOnboarding,
    ),
    const GoldenShot(
      id: 'dashboard',
      title: 'Dashboard',
      location: '/',
      scroll: true,
      page: DashboardPage.new,
    ),
    GoldenShot(
      id: 'dashboard_plan',
      title: 'Dashboard with a training plan',
      location: '/',
      scroll: true,
      page: DashboardPage.new,
      calendar: _goldenCalendar,
      now: DateTime(2027, 1, 20, 9),
    ),
    GoldenShot(
      id: 'program_days',
      title: 'Training days',
      location: '/program-days',
      scroll: true,
      page: () => ProgramDaysPage(
        calendar: _goldenCalendar,
        week: 1,
        reason: ProgramDaysReason.newPlan,
        now: DateTime(2027),
      ),
    ),
    const GoldenShot(
      id: 'dashboard_free',
      title: 'Dashboard, no Premium',
      location: '/',
      group: GoldenGroup.states,
      account: GoldenAccountMode.free,
      scroll: true,
      page: DashboardPage.new,
    ),
    const GoldenShot(
      id: 'dashboard_gold_only',
      title: 'Dashboard, Gold only',
      location: '/',
      group: GoldenGroup.states,
      profile: GoldenProfileMode.goldOnly,
      scroll: true,
      page: DashboardPage.new,
    ),
    const GoldenShot(
      id: 'dashboard_update',
      title: 'Dashboard, update available',
      location: '/',
      group: GoldenGroup.states,
      update: GoldenUpdateMode.available,
      scroll: true,
      page: DashboardPage.new,
    ),
    const GoldenShot(
      id: 'device_scan',
      title: 'Strap search',
      location: '/heart-rate/devices',
      heart: GoldenHeartMode.scanning,
      page: DeviceScanPage.new,
    ),
    const GoldenShot(
      id: 'device_scan_bluetooth_off',
      title: 'Strap search, Bluetooth off',
      location: '/heart-rate/devices',
      group: GoldenGroup.states,
      heart: GoldenHeartMode.bluetoothOff,
      page: DeviceScanPage.new,
    ),
    const GoldenShot(
      id: 'device_scan_permission',
      title: 'Strap search, permission denied',
      location: '/heart-rate/devices',
      group: GoldenGroup.states,
      heart: GoldenHeartMode.permissionDenied,
      page: DeviceScanPage.new,
    ),
    const GoldenShot(
      id: 'progression',
      title: 'Progression',
      location: '/progression',
      scroll: true,
      page: ProgressionPage.new,
    ),
    GoldenShot(
      id: 'progression_plan',
      title: 'Progression with a running plan',
      location: '/progression',
      group: GoldenGroup.states,
      calendar: _progressCalendar,
      now: GoldenTestData.anchor,
      scroll: true,
      page: ProgressionPage.new,
    ),
    GoldenShot(
      id: 'progression_grid',
      title: 'Progression, small charts',
      location: '/progression',
      group: GoldenGroup.states,
      calendar: _progressCalendar,
      now: GoldenTestData.anchor,
      scroll: true,
      page: ProgressionPage.new,
      prepare: (WidgetTester tester) =>
          _tapGolden(tester, find.byIcon(Icons.grid_view_outlined)),
    ),
    GoldenShot(
      id: 'progression_lift',
      title: 'Progress of one lift',
      location: '/progression',
      group: GoldenGroup.states,
      calendar: _progressCalendar,
      now: GoldenTestData.anchor,
      scroll: true,
      page: ProgressionPage.new,
      prepare: (WidgetTester tester) =>
          _tapGolden(tester, find.byType(ProgressSpark).first),
    ),
    const GoldenShot(
      id: 'progression_free',
      title: 'Progression, no Premium',
      location: '/progression',
      group: GoldenGroup.states,
      account: GoldenAccountMode.free,
      scroll: true,
      page: ProgressionPage.new,
    ),
    const GoldenShot(
      id: 'progression_empty',
      title: 'Progression, no history',
      location: '/progression',
      group: GoldenGroup.states,
      history: GoldenHistory.empty,
      page: ProgressionPage.new,
    ),
    const GoldenShot(
      id: 'progression_few',
      title: 'Progression, a few sessions',
      location: '/progression',
      group: GoldenGroup.states,
      history: GoldenHistory.few,
      scroll: true,
      page: ProgressionPage.new,
    ),
    const GoldenShot(
      id: 'standards',
      title: 'Standards',
      location: '/standards',
      account: GoldenAccountMode.guest,
      scroll: true,
      page: ExercisesTabPage.new,
    ),
    const GoldenShot(
      id: 'standards_free',
      title: 'Standards, signed in without a plan',
      location: '/standards',
      group: GoldenGroup.states,
      account: GoldenAccountMode.free,
      scroll: true,
      page: ExercisesTabPage.new,
    ),
    const GoldenShot(
      id: 'standards_reference',
      title: 'Standards reference',
      location: '/standards/reference',
      scroll: true,
      page: StandardsReferencePage.new,
    ),
    const GoldenShot(
      id: 'program_tab',
      title: 'Owned program',
      location: '/standards',
      scroll: true,
      page: ExercisesTabPage.new,
    ),
    const GoldenShot(
      id: 'history',
      title: 'History',
      location: '/history',
      scroll: true,
      page: TrainingHistoryPage.new,
    ),
    const GoldenShot(
      id: 'history_free',
      title: 'History, no Premium',
      location: '/history',
      group: GoldenGroup.states,
      account: GoldenAccountMode.free,
      scroll: true,
      page: TrainingHistoryPage.new,
    ),
    const GoldenShot(
      id: 'history_empty',
      title: 'History, empty',
      location: '/history',
      group: GoldenGroup.states,
      history: GoldenHistory.empty,
      page: TrainingHistoryPage.new,
    ),
    const GoldenShot(
      id: 'history_few',
      title: 'History, a few sessions',
      location: '/history',
      group: GoldenGroup.states,
      history: GoldenHistory.few,
      page: TrainingHistoryPage.new,
    ),
    const GoldenShot(
      id: 'history_loading',
      title: 'History, loading',
      location: '/history',
      group: GoldenGroup.states,
      history: GoldenHistory.loading,
      page: TrainingHistoryPage.new,
    ),
    const GoldenShot(
      id: 'history_error',
      title: 'History, load failed',
      location: '/history',
      group: GoldenGroup.states,
      history: GoldenHistory.error,
      page: TrainingHistoryPage.new,
    ),
    const GoldenShot(
      id: 'settings',
      title: 'Settings',
      location: '/settings',
      scroll: true,
      page: DevicePage.new,
    ),
    const GoldenShot(
      id: 'settings_free',
      title: 'Settings, no Premium',
      location: '/settings',
      group: GoldenGroup.states,
      account: GoldenAccountMode.free,
      scroll: true,
      page: DevicePage.new,
    ),
    const GoldenShot(
      id: 'settings_signed_out',
      title: 'Settings, signed out',
      location: '/settings',
      group: GoldenGroup.states,
      account: GoldenAccountMode.guest,
      scroll: true,
      page: DevicePage.new,
    ),
    const GoldenShot(
      id: 'my_plans',
      title: 'My plans',
      location: '/settings/plans',
      scroll: true,
      page: MyPlansPage.new,
    ),
    const GoldenShot(
      id: 'my_plans_free',
      title: 'My plans, none owned',
      location: '/settings/plans',
      group: GoldenGroup.states,
      account: GoldenAccountMode.free,
      scroll: true,
      page: MyPlansPage.new,
    ),
    const GoldenShot(
      id: 'paywall',
      title: 'Paywall',
      location: '/paywall',
      scroll: true,
      page: PaywallPage.new,
    ),
    const GoldenShot(
      id: 'my_account',
      title: 'My account',
      location: '/account',
      scroll: true,
      page: MyAccountPage.new,
    ),
    const GoldenShot(
      id: 'my_account_free',
      title: 'My account, no plan',
      location: '/account',
      group: GoldenGroup.states,
      account: GoldenAccountMode.free,
      scroll: true,
      page: MyAccountPage.new,
    ),
    const GoldenShot(
      id: 'my_account_guest',
      title: 'My account, guest',
      location: '/account',
      group: GoldenGroup.states,
      account: GoldenAccountMode.guest,
      profile: GoldenProfileMode.needed,
      scroll: true,
      page: MyAccountPage.new,
    ),
    const GoldenShot(
      id: 'program_plan',
      title: 'Program plan',
      location: '/settings/programs/01a2f3c0-7c11-7a11-9c01-000000000049',
      scroll: true,
      page: _programPlan,
    ),
    const GoldenShot(
      id: 'update_required',
      title: 'Update required',
      location: '/update-required',
      update: GoldenUpdateMode.required,
      page: UpdateRequiredPage.new,
    ),
    const GoldenShot(
      id: 'api_log',
      title: 'API log',
      location: '/debug/api-log',
      page: ApiCallLogPage.new,
    ),
    const GoldenShot(
      id: 'api_log_detail',
      title: 'API log detail',
      location: '/debug/api-log/detail',
      page: _apiDetail,
    ),
    GoldenShot(
      id: 'dialog_short_training',
      title: 'Short training dialog',
      location: '/',
      group: GoldenGroup.states,
      page: DashboardPage.new,
      prepare: (WidgetTester tester) async {
        final BuildContext context = tester.element(find.byType(DashboardPage));
        unawaited(showShortTrainingSaveDialog(context));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      },
    ),
    GoldenShot(
      id: 'sheet_interrupted_training',
      title: 'Interrupted training saved',
      location: '/',
      group: GoldenGroup.states,
      page: DashboardPage.new,
      prepare: (WidgetTester tester) async {
        final BuildContext context = tester.element(find.byType(DashboardPage));
        unawaited(
          showInterruptedTrainingSheet(
            context,
            training: GoldenTestData.ofKind(
              TrainingKind.cardio,
            ).firstWhere((training) => training.cardioMode == 'sprint'),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      },
    ),
    const GoldenShot(
      id: 'strength_warmup',
      title: 'Strength warmup',
      location: '/',
      group: GoldenGroup.states,
      page: _warmup,
    ),
  ];

  for (final TrainingKind kind in TrainingKind.values) {
    final String slug = kind.name;
    final bool setup = _opensSetup(kind);
    shots.add(
      GoldenShot(
        id: 'session_$slug',
        title: kind.label,
        location: '/training/$slug',
        opensSetup: setup,
        speedFitIntroSeen: kind == TrainingKind.speedFit ? true : null,
        prepare: setup ? confirmGoldenSessionSetup : null,
        page: () => TrainingSessionPage(kind: kind),
      ),
    );
    if (setup) {
      shots.add(
        GoldenShot(
          id: 'session_${slug}_setup',
          title: '${kind.label} setup',
          location: '/training/$slug',
          group: GoldenGroup.states,
          opensSetup: true,
          page: () => TrainingSessionPage(kind: kind),
        ),
      );
    }
    final training = GoldenTestData.newest(kind);
    shots.add(
      GoldenShot(
        id: 'history_$slug',
        title: '${kind.label} detail',
        location: '/history/${training.id}',
        scroll: true,
        page: () => TrainingHistoryDetailPage(id: training.id),
      ),
    );
    shots.add(
      GoldenShot(
        id: 'finished_$slug',
        title: '${kind.label} finished',
        location: '/history/${training.id}',
        group: GoldenGroup.states,
        scroll: true,
        page: () => TrainingEndScreen(training: training, onBack: () {}),
      ),
    );
  }

  shots.add(
    const GoldenShot(
      id: 'session_speed_fit_course',
      title: 'Speed Fit course',
      location: '/training/speedFit',
      group: GoldenGroup.states,
      speedFitIntroSeen: false,
      page: _speedFit,
    ),
  );
  return shots;
}

Widget _codePage() {
  return const VerificationCodePage(
    email: 'mara.novak@example.com',
    purpose: 'login',
  );
}

Widget _editOnboarding() => const OnboardingPage(editing: true);

Widget _programPlan() {
  return const ProgramPlanPage(productId: GoldenTestData.planProductId);
}

Widget _apiDetail() {
  return ApiCallLogEntryDetailPage(entry: GoldenTestData.apiCalls.first);
}

Widget _warmup() {
  return const Scaffold(
    body: StrengthWarmupCard(
      move: StandardMove.strengthChin,
      initialPlannedKg: 16,
      onPlannedKg: _ignoreLoad,
      onClose: _ignore,
    ),
  );
}

Widget _speedFit() => const TrainingSessionPage(kind: TrainingKind.speedFit);

bool _opensSetup(TrainingKind kind) {
  return switch (kind) {
    TrainingKind.speedFit || TrainingKind.lightCardio => false,
    _ => true,
  };
}

/// The button that confirms a setup dialog, in the language of the app.
Finder goldenSetupButton(WidgetTester tester) {
  final Finder dialog = find.byType(Dialog);
  if (dialog.evaluate().isEmpty) {
    return dialog;
  }
  final AppLocalizations l10n = tester.element(dialog.first).l10n;
  return find.widgetWithText(FilledButton, l10n.emomSet.toUpperCase());
}

/// Pumps until the setup dialog's confirm button is in the tree.
Future<void> waitForGoldenSessionSetup(WidgetTester tester) async {
  for (var attempt = 0; attempt < 20; attempt++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (goldenSetupButton(tester).evaluate().isNotEmpty) {
      return;
    }
  }
  throw StateError('Setup dialog did not open.');
}

/// Confirms the open setup dialog so the work screen is what gets captured.
Future<void> confirmGoldenSessionSetup(WidgetTester tester) async {
  final Finder set = goldenSetupButton(tester);
  final Finder scrollable = find.descendant(
    of: find.byType(Dialog),
    matching: find.byType(Scrollable),
  );
  if (set.hitTestable().evaluate().isEmpty &&
      scrollable.evaluate().isNotEmpty) {
    await tester.scrollUntilVisible(set, 120, scrollable: scrollable.first);
  }
  await tester.tap(set);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void _ignore() {}

void _ignoreLoad(double value) {}
