import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/heart_rate_chart.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/exercise_figure.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_session_view.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('the work minute shows the amber dial and the heart chart', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.emom,
          exerciseCount: 4,
          emomsPerExercise: 10,
          exercise: 2,
          round: 7,
          segment: TimerSegment.work,
          running: true,
          held: Duration(seconds: 16),
        ),
      ),
    );

    expect(find.text('EMOM'), findsOneWidget);
    expect(find.text('SÉRIA · WORK'), findsNothing);
    expect(find.text('0:16'), findsOneWidget);
    expect(find.text('PAUZA'), findsOneWidget);
    expect(find.text('STOP'), findsOneWidget);
    expect(find.textContaining('CVIK 2 Z 4'), findsOneWidget);
    expect(find.textContaining('EMOM 7 Z 10'), findsOneWidget);
    expect(find.text('PRACOVNÝ INTERVAL · MAXIMÁLNE ÚSILIE'), findsNothing);
    expect(find.text('FÁZA ODPOČINOK'), findsNothing);
    expect(find.text('AKTUÁLNY TEP'), findsNothing);
    expect(find.text('NÁJDI PÁS'), findsNothing);
    expect(find.text('--'), findsOneWidget);
    expect(find.text('BPM'), findsOneWidget);
    expect(find.text('Pripoj hrudný pás, aby si videl tep.'), findsOneWidget);
    expect(find.text('Nájdi pás'), findsOneWidget);
    expect(find.textContaining('CIEĽ NA ŠTART'), findsNothing);
    expect(find.byType(HeartRateChart), findsOneWidget);
    expect(
      tester.widget<HeartRateChart>(find.byType(HeartRateChart)).chartHeight,
      160,
    );

    await tester.tap(find.text('Z1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester.widget<HeartRateChart>(find.byType(HeartRateChart)).chartHeight,
      192,
    );

    await tester.tap(find.text('Z1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester.widget<HeartRateChart>(find.byType(HeartRateChart)).chartHeight,
      160,
    );
  });

  testWidgets('finding a strap does not zoom the heart chart', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, GoRouterState state) {
            return EmomSessionView(
              timer: const AdvancedTimer(
                mode: AdvancedTimerMode.emom,
                exerciseCount: 4,
                segment: TimerSegment.work,
              ),
              heart: const HeartRateMonitorReady(),
              onStartOrPause: () {},
              onReset: () {},
              chartFrom: DateTime(2026, 11, 29, 12),
            );
          },
        ),
        GoRoute(
          path: '/heart-rate/devices',
          builder: (BuildContext context, GoRouterState state) {
            return const Text('strap-search');
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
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

    await tester.tap(find.text('Nájdi pás'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('strap-search'), findsOneWidget);
    expect(
      tester.widget<HeartRateChart>(find.byType(HeartRateChart)).chartHeight,
      160,
    );
  });

  testWidgets(
    'the break between exercises shows the rest card and heart rate',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          timer: const AdvancedTimer(
            mode: AdvancedTimerMode.emom,
            exerciseCount: 12,
            emomsPerExercise: 1,
            exercise: 2,
            round: 1,
            segment: TimerSegment.rest,
            running: true,
            exerciseBreak: Duration(seconds: 15),
            held: Duration.zero,
          ),
        ),
      );

      expect(find.text('FÁZA ODPOČINOK'), findsNothing);
      expect(find.text('02 / 12'), findsOneWidget);
      expect(find.text('ODDYCH (REST)'), findsOneWidget);
      expect(find.text('0:00'), findsOneWidget);
      expect(find.text('PAUZA PO CVIKU 2'), findsOneWidget);
      expect(find.text('PRIPRAV SA NA CVIK 3'), findsOneWidget);
      expect(find.text('AKTUÁLNY TEP'), findsNothing);
      expect(find.text('--'), findsOneWidget);
      expect(find.text('BPM'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('POKYN TRÉNERA'), 200);
      expect(find.text('POKYN TRÉNERA'), findsOneWidget);
      expect(find.text('Hlboký nádych nosom'), findsOneWidget);
      expect(find.text('SÉRIA · WORK'), findsNothing);
    },
  );

  testWidgets('gold keeps the dial, heart, figure, and chart', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        kind: TrainingKind.gold,
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.interval,
          rounds: 6,
          round: 1,
          segment: TimerSegment.work,
          running: true,
          held: Duration(seconds: 84),
        ),
      ),
    );

    expect(find.text('1:24'), findsOneWidget);
    expect(find.text('ZHYBY NADHMATOM'), findsOneWidget);
    expect(find.text('KOLO 1 Z 6'), findsOneWidget);
    expect(find.textContaining('EMOM'), findsNothing);
    expect(find.text('--'), findsOneWidget);
    expect(find.text('BPM'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byType(ExerciseFigure), findsOneWidget);
    expect(find.byType(HeartRateChart), findsOneWidget);
  });

  testWidgets('cardio uses round labels on the same rest screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        kind: TrainingKind.cardio,
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.interval,
          rounds: 8,
          round: 3,
          segment: TimerSegment.rest,
          running: true,
          rest: Duration(seconds: 15),
          held: Duration(seconds: 15),
        ),
      ),
    );

    expect(find.text('ODDYCH (REST)'), findsOneWidget);
    expect(find.text('PAUZA PO KOLE 3'), findsOneWidget);
    expect(find.text('PRIPRAV SA NA KOLO 4'), findsOneWidget);
    expect(find.text('03 / 08'), findsOneWidget);
    expect(find.textContaining('CVIK'), findsNothing);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byType(ExerciseFigure), findsOneWidget);
    expect(find.byType(HeartRateChart), findsOneWidget);
  });

  testWidgets('strength rest between lifts names only the next lift', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        kind: TrainingKind.strength,
        strengthPlan: StrengthPlan.standard(),
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.strength,
          exerciseCount: 3,
          rounds: 4,
          exercise: 1,
          round: 4,
          segment: TimerSegment.rest,
          running: true,
          held: Duration(minutes: 2, seconds: 47),
        ),
      ),
    );

    expect(find.text('DIPY SO ZÁŤAŽOU'), findsOneWidget);
    expect(find.textContaining('ZHYBY'), findsNothing);
    expect(find.textContaining('→'), findsNothing);
    final label = tester.widget<Text>(find.text('DIPY SO ZÁŤAŽOU'));
    expect(label.style?.fontSize, 30);
    expect(
      tester.widget<ExerciseFigure>(find.byType(ExerciseFigure)).moves,
      <StandardMove>[StandardMove.strengthDip],
    );
  });

  testWidgets('strength set labels match the next-lift caption size', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        kind: TrainingKind.strength,
        strengthPlan: StrengthPlan.standard(),
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.strength,
          exerciseCount: 3,
          rounds: 4,
          exercise: 1,
          round: 1,
          segment: TimerSegment.rest,
          running: true,
          held: Duration(minutes: 2, seconds: 41),
        ),
      ),
    );

    final restLabel = tester.widget<Text>(find.text('SÉRIA 1 → 2'));
    expect(restLabel.style?.fontSize, 30);

    await tester.pumpWidget(
      _host(
        kind: TrainingKind.strength,
        strengthPlan: StrengthPlan.standard(),
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.strength,
          exerciseCount: 3,
          rounds: 4,
          exercise: 2,
          round: 4,
          segment: TimerSegment.work,
          running: true,
        ),
      ),
    );

    final lift = tester.widget<Text>(find.text('DIPY SO ZÁŤAŽOU'));
    final set = tester.widget<Text>(find.text('SÉRIA 4 Z 4'));
    expect(lift.style?.fontSize, 30);
    expect(set.style?.fontSize, restLabel.style?.fontSize);
  });

  testWidgets('the last strength set shows a one-minute cooldown', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        kind: TrainingKind.strength,
        strengthPlan: StrengthPlan.standard(),
        onSkipRest: () {},
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.strength,
          exerciseCount: 3,
          rounds: 5,
          exercise: 3,
          round: 5,
          segment: TimerSegment.rest,
          running: true,
          held: Duration(minutes: 1),
        ),
      ),
    );

    expect(find.text('VYCHLADNUTIE'), findsOneWidget);
    expect(find.text('1:00'), findsOneWidget);
    expect(find.textContaining('→'), findsNothing);
    expect(find.text('PRESKOČIŤ ODDYCH'), findsNothing);
  });
}

Widget _host({
  required AdvancedTimer timer,
  TrainingKind kind = TrainingKind.emom,
  StrengthPlan? strengthPlan,
  VoidCallback? onSkipRest,
}) {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('sk'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.dark,
      home: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar.page(
          darkTitle: kind == TrainingKind.emom ? 'EMOM' : 'SESSION',
          showCrest: false,
        ),
        body: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: EmomSessionView(
            timer: timer,
            kind: kind,
            strengthPlan: strengthPlan,
            heart: const HeartRateMonitorReady(),
            onStartOrPause: () {},
            onReset: () {},
            onSkipRest: onSkipRest,
            chartFrom: DateTime(2026, 11, 29, 12),
          ),
        ),
      ),
    ),
  );
}
