import 'package:fitness_challenge/app/router/app_router.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/training_session/presentation/interrupted_training_gate.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../history/memory_local_history.dart';

void main() {
  testWidgets('saving an interrupted training writes it to history', (
    WidgetTester tester,
  ) async {
    final MemoryLocalTrainingHistoryRepository history =
        MemoryLocalTrainingHistoryRepository();
    final DateTime started = DateTime.utc(2026, 6, 1, 8);
    await history.beginActive(
      id: started.millisecondsSinceEpoch.toString(),
      startedAt: started,
      kind: TrainingKind.gold,
    );
    await history.appendActiveSamples(
      started.millisecondsSinceEpoch.toString(),
      <HeartRateMeasurement>[
        HeartRateMeasurement(
          bpm: 128,
          timestamp: started.add(const Duration(minutes: 5)),
        ),
      ],
    );

    final GoRouter router = GoRouter(
      navigatorKey: rootNavigatorKey,
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, GoRouterState state) {
            return const Scaffold(body: Text('home'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localTrainingHistoryRepositoryProvider.overrideWithValue(history),
          trainingHistoryRepositoryProvider.overrideWithValue(history),
        ],
        child: MaterialApp.router(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (BuildContext context, Widget? child) {
            return InterruptedTrainingGate(
              child: child ?? const SizedBox.shrink(),
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Interrupted training'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(history.active, isNull);
    expect(history.items, hasLength(1));
    expect(history.items.single.samples.single.bpm, 128);
    expect(
      history.items.single.endedAt,
      started.add(const Duration(minutes: 5)),
    );
  });
}
