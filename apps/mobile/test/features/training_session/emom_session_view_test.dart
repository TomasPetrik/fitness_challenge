import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_session.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/heart_rate_chart.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/exercise_figure.dart';
import 'package:fitness_challenge/features/training_session/domain/emom_plan.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/training_session/domain/strength_plan.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_session_view.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('a sprint that has not started asks for a tap inside the dial', (
    WidgetTester tester,
  ) async {
    var started = 0;
    await tester.pumpWidget(
      _host(
        kind: TrainingKind.cardio,
        onStartOrPause: () => started += 1,
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.interval,
          work: Duration(seconds: 10),
          rest: Duration(seconds: 50),
          rounds: 2,
          sprintCues: true,
        ),
      ),
    );

    expect(find.text('ŤUKNI PRE ŠTART'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('ŤUKNI PRE ŠTART')).style?.fontSize,
      30,
    );
    expect(find.text('0:10'), findsNothing);
    expect(find.text('ŠPRINT'), findsNothing);

    await tester.tap(find.text('ŤUKNI PRE ŠTART'));
    await tester.pump();
    expect(started, 1);

    await tester.pumpWidget(
      _host(
        kind: TrainingKind.cardio,
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.interval,
          work: Duration(seconds: 10),
          rest: Duration(seconds: 50),
          rounds: 2,
          segment: TimerSegment.work,
          held: Duration(seconds: 10),
          sprintCues: true,
        ),
      ),
    );
    expect(find.text('0:10'), findsOneWidget);
    expect(find.text('ŠPRINT'), findsOneWidget);
    expect(find.text('ŤUKNI PRE ŠTART'), findsNothing);
  });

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
    expect(find.text('CVIK 2\nZ 4'), findsOneWidget);
    expect(find.text('7 / 10'), findsOneWidget);
    expect(find.text('17 / 40'), findsOneWidget);
    final exercise = tester.widget<Text>(find.text('CVIK 2\nZ 4'));
    final minute = tester.widget<Text>(find.text('7 / 10'));
    expect(exercise.style?.fontSize, 44);
    expect(minute.style?.fontSize, 30);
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
    final exercise = tester.widget<Text>(find.text('CVIK 1\nZ 6'));
    final minute = tester.widget<Text>(find.text('1 / 10'));
    expect(exercise.style?.fontSize, 44);
    expect(minute.style?.fontSize, 30);
  });

  testWidgets(
    'a dropped strap keeps the connect prompt until live beats return',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('sk'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.dark,
            home: Scaffold(
              body: EmomSessionView(
                timer: const AdvancedTimer(
                  mode: AdvancedTimerMode.emom,
                  exerciseCount: 4,
                  segment: TimerSegment.work,
                ),
                heart: HeartRateMonitorReconnecting(
                  device: const HeartRateDevice(
                    id: 'strap-1',
                    name: 'Polar H10',
                    connectionStatus: HeartRateConnectionStatus.disconnected,
                  ),
                  session: HeartRateSession.empty().add(
                    HeartRateMeasurement(
                      bpm: 80,
                      timestamp: DateTime(2026, 11, 29, 12, 1),
                    ),
                  ),
                  connectedAt: DateTime(2026, 11, 29, 12),
                ),
                onStartOrPause: () {},
                onReset: () {},
                chartFrom: DateTime(2026, 11, 29, 12),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Nájdi pás'), findsOneWidget);
      expect(find.text('Pripoj hrudný pás, aby si videl tep.'), findsOneWidget);
      expect(find.text('--'), findsOneWidget);
      expect(find.text('80'), findsNothing);
    },
  );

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
      expect(find.text('2 / 12'), findsOneWidget);
      expect(find.text('ODDYCH\n(REST)'), findsOneWidget);
      expect(find.text('0:00'), findsOneWidget);
      expect(find.text('PAUZA PO\nCVIKU 2'), findsOneWidget);
      expect(find.text('PRIPRAV SA\nNA CVIK 3'), findsOneWidget);
      expect(find.text('AKTUÁLNY TEP'), findsNothing);
      expect(find.text('--'), findsOneWidget);
      expect(find.text('BPM'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('POKYN TRÉNERA'), 200);
      expect(find.text('POKYN TRÉNERA'), findsOneWidget);
      expect(find.text('Hlboký nádych nosom'), findsOneWidget);
      expect(find.text('SÉRIA · WORK'), findsNothing);
    },
  );

  testWidgets('a program shows its repetitions beside the ring, not inside', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.emom,
          exerciseCount: 6,
          emomsPerExercise: 10,
          segment: TimerSegment.work,
        ),
        plan: const EmomPlan(
          level: StandardLevel.gold,
          slots: <EmomSlot>[
            EmomSlot(move: StandardMove.goldChin, emoms: 10, repetitions: 12),
          ],
          exerciseBreak: Duration.zero,
        ),
      ),
    );
    final Rect mark = tester.getRect(find.text('12'));
    final Rect minute = tester.getRect(find.text('1 / 60'));
    final Rect clock = tester.getRect(
      find.textContaining(RegExp(r'^\d+:\d\d$')),
    );
    expect(mark.right, minute.right);
    expect(mark.top, greaterThan(clock.bottom));
    expect(mark.left, greaterThan(clock.right));
    expect(find.textContaining('×'), findsNothing);
  });

  testWidgets('a shortened gold names the exercise of the program', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        kind: TrainingKind.gold,
        timer: const AdvancedTimer(
          rounds: 3,
          round: 2,
          segment: TimerSegment.work,
        ),
        standardMoves: const <StandardMove>[
          StandardMove.goldChin,
          StandardMove.goldLunge,
          StandardMove.goldToes,
        ],
      ),
    );
    final AppLocalizations l10n = lookupAppLocalizations(const Locale('sk'));
    String name(String title) => title.toUpperCase();
    expect(
      find.textContaining(name(l10n.stdGoldLungeTitle).split(' ').first),
      findsOneWidget,
    );
    expect(
      find.textContaining(name(l10n.stdGoldSquatPullTitle).split(' ').first),
      findsNothing,
    );
  });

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
    expect(find.text('ZHYBY\nNADHMATOM'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('ZHYBY\nNADHMATOM')).style?.fontSize,
      44,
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
    expect(find.text('ZHYBY\nNADHMATOM'), findsOneWidget);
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
    expect(find.text('DIPY'), findsOneWidget);
    final double restTop = tester.getCenter(find.text('ODDYCH')).dy;
    final double clockTop = tester.getCenter(find.text('0:03')).dy;
    final double exerciseTop = tester.getCenter(find.text('DIPY')).dy;
    expect(restTop, lessThan(clockTop));
    expect(exerciseTop, greaterThan(clockTop));
    expect(
      tester.widget<Text>(find.text('DIPY')).style?.color,
      const Color(0xFFFFFFFF),
    );
    final ExerciseFigure figure = tester.widget<ExerciseFigure>(
      find.byType(ExerciseFigure),
    );
    expect(figure.moves, <StandardMove>[StandardMove.goldDips]);
    expect(figure.color, const Color(0xFF818CF8));
    expect(find.text('ODDYCH\n(REST)'), findsNothing);
    expect(find.text('PAUZA PO\nCVIKU 2'), findsNothing);
    expect(find.text('PRIPRAV SA\nNA CVIK 3'), findsNothing);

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

    final name = find.text('SED-ĽAH SO\nZÁŤAŽOU');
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
    const silverName = 'SED-ĽAH SO\nZÁŤAŽOU';
    final paragraph = tester.renderObject<RenderParagraph>(name);
    expect(
      paragraph
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: silverName.length),
          )
          .length,
      lessThanOrEqualTo(2),
    );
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

    expect(find.text('ODDYCH\n(REST)'), findsOneWidget);
    expect(find.text('PAUZA PO\nKOLE 3'), findsOneWidget);
    expect(find.text('PRIPRAV SA\nNA KOLO 4'), findsOneWidget);
    expect(find.text('3 / 8'), findsOneWidget);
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

    expect(find.text('DIPY SO\nZÁŤAŽOU'), findsOneWidget);
    expect(find.text('DIPY\nSO ZÁŤAŽOU'), findsNothing);
    expect(find.text('ODDYCH'), findsOneWidget);
    expect(tester.widget<Text>(find.text('ODDYCH')).style?.fontSize, 30);
    expect(find.textContaining('ZHYBY'), findsNothing);
    expect(find.textContaining('→'), findsNothing);
    final Text label = tester.widget<Text>(find.text('DIPY SO\nZÁŤAŽOU'));
    expect(label.style?.fontSize, 44);
    expect(label.style?.color, const Color(0xFFFFFFFF));
    expect(
      tester.getCenter(find.text('ODDYCH')).dy,
      lessThan(tester.getCenter(find.text('2:47')).dy),
    );
    expect(
      tester.getCenter(find.text('DIPY SO\nZÁŤAŽOU')).dy,
      greaterThan(tester.getCenter(find.text('2:47')).dy),
    );
    final RenderBox nameBox = tester.renderObject<RenderBox>(
      find.text('DIPY SO\nZÁŤAŽOU'),
    );
    final Rect painted = MatrixUtils.transformRect(
      nameBox.getTransformTo(null),
      Offset.zero & nameBox.size,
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
    final Rect ringRect = MatrixUtils.transformRect(
      ring!.getTransformTo(null),
      Offset.zero & ring.size,
    );
    expect(painted.left, greaterThan(ringRect.left + 8));
    expect(painted.right, lessThan(ringRect.right - 8));
    expect(painted.bottom, lessThan(ringRect.bottom - 4));
    expect(
      tester.widget<ExerciseFigure>(find.byType(ExerciseFigure)).color,
      const Color(0xFF818CF8),
    );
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

    final liftFinder = find.textContaining('DIPY');
    expect(liftFinder, findsOneWidget);
    final lift = tester.widget<Text>(liftFinder);
    final set = tester.widget<Text>(find.text('SÉRIA 4 / 4'));
    expect(lift.style?.fontSize, 44);
    expect(lift.style?.color, const Color(0xFFFFFFFF));
    expect(set.style?.fontSize, 30);
    final liftCenter = tester.getCenter(liftFinder);
    final setCenter = tester.getCenter(find.text('SÉRIA 4 / 4'));
    expect(setCenter.dy, greaterThan(liftCenter.dy));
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
    final ringCenter = MatrixUtils.transformRect(
      ring!.getTransformTo(null),
      Offset.zero & ring.size,
    ).center;
    expect((liftCenter.dy - ringCenter.dy).abs(), lessThan(12));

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
          segment: TimerSegment.work,
          running: true,
        ),
      ),
    );
    final chinFinder = find.textContaining('ZHYBY');
    expect(chinFinder, findsOneWidget);
    final chinLabel = tester.widget<Text>(chinFinder).data ?? '';
    final chin = tester.renderObject<RenderParagraph>(chinFinder);
    expect(
      chin
          .getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: chinLabel.length),
          )
          .length,
      2,
    );
  });

  testWidgets('a strength set shows its load above the lift', (
    WidgetTester tester,
  ) async {
    Future<void> show(int exercise, double? kg) => tester.pumpWidget(
      _host(
        kind: TrainingKind.strength,
        strengthPlan: StrengthPlan.standard(),
        strengthLoadKg: kg,
        timer: AdvancedTimer(
          mode: AdvancedTimerMode.strength,
          exerciseCount: 3,
          rounds: 5,
          exercise: exercise,
          round: 4,
          segment: TimerSegment.work,
          running: true,
        ),
      ),
    );

    await show(3, 160);
    final Finder load = find.textContaining('160 KG');
    expect(load, findsOneWidget);
    expect(find.textContaining('+160'), findsNothing);
    expect(find.text('CVIČ'), findsNothing);
    final Rect lift = tester.getRect(find.textContaining('MŔTVY'));
    final Rect set = tester.getRect(find.text('SÉRIA 4 / 5'));
    // The load and the set keep the same distance from the name.
    expect(
      lift.top - tester.getRect(load).bottom,
      moreOrLessEquals(set.top - lift.bottom, epsilon: 1),
    );

    // Pull-ups and dips add the load to body weight.
    await show(1, 16.25);
    expect(find.textContaining('+16,25 KG'), findsOneWidget);

    // Body weight only, or a load the app does not know.
    for (final double? kg in <double?>[0, null]) {
      await show(1, kg);
      expect(find.text('CVIČ'), findsOneWidget);
      expect(find.textContaining('KG'), findsNothing);
    }
  });

  testWidgets('Arabic counts sets with a word, not a slash', (
    WidgetTester tester,
  ) async {
    // A slash does not say from which side the two numbers are read.
    await tester.pumpWidget(
      _host(
        locale: const Locale('ar'),
        kind: TrainingKind.strength,
        strengthPlan: StrengthPlan.standard(),
        timer: const AdvancedTimer(
          mode: AdvancedTimerMode.strength,
          exerciseCount: 3,
          rounds: 5,
          exercise: 1,
          round: 4,
          segment: TimerSegment.work,
          running: true,
        ),
      ),
    );

    expect(find.text('4 من 15'), findsOneWidget);
    expect(find.text('مجموعة 4 من 5'), findsOneWidget);
    expect(find.textContaining(' / '), findsNothing);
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
    expect(
      tester
          .renderObject<RenderParagraph>(find.text('VYCHLADNUTIE'))
          .getBoxesForSelection(
            const TextSelection(
              baseOffset: 0,
              extentOffset: 'VYCHLADNUTIE'.length,
            ),
          )
          .length,
      1,
    );
    expect(find.text('1:00'), findsOneWidget);
    expect(find.textContaining('→'), findsNothing);
    expect(find.text('PRESKOČIŤ ODDYCH'), findsNothing);
  });
}

Widget _host({
  required AdvancedTimer timer,
  Locale locale = const Locale('sk'),
  HeartRateMonitorState heart = const HeartRateMonitorReady(),
  TrainingKind kind = TrainingKind.emom,
  EmomPlan? plan,
  List<StandardMove> standardMoves = const <StandardMove>[],
  StrengthPlan? strengthPlan,
  double? strengthLoadKg,
  Duration? target,
  VoidCallback? onSkipRest,
  VoidCallback? onStartOrPause,
}) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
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
            plan: plan,
            standardMoves: standardMoves,
            strengthPlan: strengthPlan,
            strengthLoadKg: strengthLoadKg,
            target: target,
            heart: heart,
            onStartOrPause: onStartOrPause ?? () {},
            onReset: () {},
            onSkipRest: onSkipRest,
            chartFrom: DateTime(2026, 11, 29, 12),
          ),
        ),
      ),
    ),
  );
}
