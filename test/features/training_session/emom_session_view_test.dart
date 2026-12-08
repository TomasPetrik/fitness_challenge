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
    expect(find.text('7 / 10'), findsOneWidget);
    expect(find.text('17 / 40'), findsOneWidget);
    final exercise = tester.widget<Text>(find.textContaining('CVIK 2 Z 4'));
    final minute = tester.widget<Text>(find.text('7 / 10'));
    expect(minute.style?.fontSize, exercise.style?.fontSize);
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

  testWidgets('the corner counts the minute now playing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.emom,
          exerciseCount: 6,
          emomsPerExercise: 10,
          exercise: 1,
          round: 1,
          segment: TimerSegment.work,
          running: true,
        ),
      ),
    );

    expect(find.text('1 / 60'), findsOneWidget);
    expect(find.text('10 / 60'), findsNothing);
    final exercise = tester.widget<Text>(find.textContaining('CVIK 1 Z 6'));
    final minute = tester.widget<Text>(find.text('1 / 10'));
    expect(minute.style?.fontSize, exercise.style?.fontSize);
    expect(minute.style?.fontSize, 30);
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
    expect(
      tester.widget<Text>(find.text('ZHYBY NADHMATOM')).style?.fontSize,
      30,
    );
    expect(find.text('ŠPRINT'), findsNothing);
    expect(find.text('KOLO 1 Z 6'), findsNothing);
    expect(find.textContaining('EMOM'), findsNothing);
    expect(find.text('--'), findsOneWidget);
    expect(find.text('BPM'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byType(ExerciseFigure), findsOneWidget);
    expect(find.byType(HeartRateChart), findsOneWidget);

    await tester.pumpWidget(
      _host(
        kind: TrainingKind.gold,
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.interval,
          rounds: 6,
          round: 1,
          segment: TimerSegment.work,
          running: true,
          sprintCues: true,
          restFirst: true,
          held: Duration(seconds: 84),
        ),
      ),
    );
    expect(find.text('ZHYBY NADHMATOM'), findsOneWidget);
    expect(find.text('ŠPRINT'), findsNothing);

    await tester.pumpWidget(
      _host(
        kind: TrainingKind.gold,
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.interval,
          rounds: 6,
          round: 2,
          segment: TimerSegment.rest,
          running: true,
          held: Duration(seconds: 3),
        ),
      ),
    );

    expect(find.text('ODDYCH'), findsOneWidget);
    expect(find.text('ODDYCH (REST)'), findsNothing);
    expect(find.text('PAUZA PO CVIKU 2'), findsNothing);
    expect(find.text('PRIPRAV SA NA CVIK 3'), findsNothing);

    await tester.pumpWidget(
      _host(
        kind: TrainingKind.gold,
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.interval,
          segment: TimerSegment.intro,
          running: true,
          held: Duration(seconds: 4),
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('PRÍPRAVA')).style?.fontSize, 30);
  });

  testWidgets('a standard name stays inside the ring', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(
        kind: TrainingKind.silver,
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.interval,
          rounds: 6,
          round: 5,
          segment: TimerSegment.work,
          running: true,
          held: Duration(seconds: 84),
        ),
      ),
    );

    final name = find.text('SED-ĽAH SO ZÁŤAŽOU');
    final box = tester.renderObject<RenderBox>(name);
    final painted = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    RenderBox? ring;
    for (final element in find.byType(CustomPaint).evaluate()) {
      final paint = element.renderObject! as RenderBox;
      final side = paint.size.shortestSide;
      if ((paint.size.width - paint.size.height).abs() < 1 &&
          side > 80 &&
          side < 500) {
        ring = paint;
        break;
      }
    }
    expect(ring, isNotNull);
    final ringRect = MatrixUtils.transformRect(
      ring!.getTransformTo(null),
      Offset.zero & ring.size,
    );
    expect(painted.left, greaterThan(ringRect.left + 10));
    expect(painted.right, lessThan(ringRect.right - 10));
    final style = tester.widget<Text>(name).style!;
    final natural = TextPainter(
      text: TextSpan(text: 'SED-ĽAH SO ZÁŤAŽOU', style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    if (natural.width > painted.width + 1) {
      expect(painted.height, greaterThan((style.fontSize ?? 30) * 1.5));
    }
    natural.dispose();
  });

  testWidgets('light cardio shows the chosen time beside the ring', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(
        kind: TrainingKind.lightCardio,
        target: const Duration(minutes: 45),
        timer: const AdvancedTimer(mode: AdvancedTimerMode.stopwatch),
      ),
    );

    expect(find.text('TRVANIE'), findsOneWidget);
    expect(find.text('45:00'), findsOneWidget);
    final clock = tester.getCenter(find.text('0:00'));
    final goal = tester.getCenter(find.text('45:00'));
    expect(goal.dx, greaterThan(clock.dx));
    expect(goal.dy, lessThan(clock.dy));
    final goalStyle = tester.widget<Text>(find.text('45:00')).style;

    await tester.pumpWidget(
      _host(
        kind: TrainingKind.cardio,
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.interval,
          rounds: 2,
          round: 1,
          segment: TimerSegment.work,
          running: true,
        ),
      ),
    );

    final round = tester.widget<Text>(find.text('1 / 2'));
    expect(goalStyle?.fontSize, round.style?.fontSize);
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

    expect(find.text('DIPY\nSO ZÁŤAŽOU'), findsOneWidget);
    expect(find.textContaining('ZHYBY'), findsNothing);
    expect(find.textContaining('→'), findsNothing);
    final label = tester.widget<Text>(find.text('DIPY\nSO ZÁŤAŽOU'));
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

    final restLabel = tester.widget<Text>(find.text('SÉRIA 1'));
    expect(restLabel.style?.fontSize, 30);
    expect(find.text('2'), findsOneWidget);
    expect(find.textContaining('→'), findsNothing);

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

    final lift = tester.widget<Text>(find.text('DIPY\nSO ZÁŤAŽOU'));
    final set = tester.widget<Text>(find.text('SÉRIA 4 / 4'));
    expect(lift.style?.fontSize, 30);
    expect(set.style?.fontSize, restLabel.style?.fontSize);
  });

  testWidgets('the corner steps up when the rest between sets ends', (
    WidgetTester tester,
  ) async {
    final plan = StrengthPlan.standard();
    await tester.pumpWidget(
      _host(
        kind: TrainingKind.strength,
        strengthPlan: plan,
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.strength,
          exerciseCount: 3,
          rounds: 5,
          exercise: 1,
          round: 1,
          segment: TimerSegment.rest,
          running: true,
          held: Duration(seconds: 1),
        ),
      ),
    );

    expect(find.text('HOTOVÉ SÉRIE'), findsOneWidget);
    expect(find.text('1 / 15'), findsOneWidget);

    await tester.pumpWidget(
      _host(
        kind: TrainingKind.strength,
        strengthPlan: plan,
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.strength,
          exerciseCount: 3,
          rounds: 5,
          exercise: 1,
          round: 2,
          segment: TimerSegment.work,
          running: true,
        ),
      ),
    );

    expect(find.text('2 / 15'), findsOneWidget);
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
  Duration? target,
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
            target: target,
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
