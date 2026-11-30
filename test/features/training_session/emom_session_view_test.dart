import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/widgets/heart_rate_chart.dart';
import 'package:fitness_challenge/features/timer/domain/advanced_timer.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_session_view.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
    expect(find.text('SÉRIA · WORK'), findsOneWidget);
    expect(find.text('0:16'), findsOneWidget);
    expect(find.text('PAUZA'), findsOneWidget);
    expect(find.textContaining('CVIK 2 Z 4'), findsOneWidget);
    expect(find.textContaining('EMOM 7 Z 10'), findsOneWidget);
    expect(find.text('PRACOVNÝ INTERVAL · MAXIMÁLNE ÚSILIE'), findsOneWidget);
    expect(find.text('FÁZA ODPOČINOK'), findsNothing);
    expect(find.text('AKTUÁLNY TEP'), findsOneWidget);
    expect(find.text('NÁJDI PÁS'), findsWidgets);
    expect(find.byType(HeartRateChart), findsOneWidget);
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

      expect(find.text('FÁZA ODPOČINOK'), findsOneWidget);
      expect(find.text('02 / 12'), findsOneWidget);
      expect(find.text('ODDYCH (REST)'), findsOneWidget);
      expect(find.text('0:00'), findsOneWidget);
      expect(find.text('PAUZA PO CVIKU 2'), findsOneWidget);
      expect(find.text('PRIPRAV SA NA CVIK 3'), findsOneWidget);
      expect(find.text('AKTUÁLNY TEP'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('POKYN TRÉNERA'), 200);
      expect(find.text('POKYN TRÉNERA'), findsOneWidget);
      expect(find.text('Hlboký nádych nosom'), findsOneWidget);
      expect(find.text('SÉRIA · WORK'), findsNothing);
    },
  );
}

Widget _host({required AdvancedTimer timer}) {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('sk'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.dark,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: EmomSessionView(
          timer: timer,
          now: DateTime(2026, 11, 29, 12),
          heart: const HeartRateMonitorReady(),
          finished: null,
          onStartOrPause: () {},
          onReset: () {},
          onSaveReps: (_) async {},
          onBack: () {},
          onProfile: () {},
          chartFrom: DateTime(2026, 11, 29, 12),
        ),
      ),
    ),
  );
}
