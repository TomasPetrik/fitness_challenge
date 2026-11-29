import 'package:fitness_challenge/app/app.dart';
import 'package:fitness_challenge/features/backend/app_startup.dart';
import 'package:fitness_challenge/features/device/device_providers.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_adapter_status.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'features/heart_rate_monitor/fake_heart_rate_repository.dart';

void main() {
  testWidgets('shows each feature on the dashboard', (
    WidgetTester tester,
  ) async {
    final repository = FakeHeartRateRepository();
    addTearDown(repository.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          heartRateRepositoryProvider.overrideWithValue(repository),
          installationIdProvider.overrideWith(
            (Ref ref) async => 'installation',
          ),
          appVersionProvider.overrideWith((Ref ref) async => '1.0.0 (1)'),
          appBootstrapProvider.overrideWith((Ref ref) => () async {}),
        ],
        child: const FitnessChallengeApp(),
      ),
    );
    repository.adapter.add(HeartRateAdapterStatus.on);
    await tester.pump();

    expect(find.text('Fitness Challenge'), findsOneWidget);
    expect(find.text('Heart rate'), findsOneWidget);
    expect(find.text('Training'), findsOneWidget);
    expect(find.text('Timer'), findsOneWidget);
    expect(find.text('TRAINING'), findsOneWidget);
    expect(find.text('HISTORY'), findsOneWidget);
    expect(find.text('SETTINGS'), findsOneWidget);

    await tester.tap(find.text('SETTINGS'));
    await tester.pumpAndSettle();

    expect(find.text('APPEARANCE'), findsOneWidget);
    expect(find.text('Sound'), findsOneWidget);
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    final settings = tester.element(find.text('Settings'));
    expect(Theme.of(settings).brightness, Brightness.light);
    expect(Theme.of(settings).scaffoldBackgroundColor, const Color(0xFFF8FAFC));
    expect(find.text('Vibration'), findsOneWidget);
    expect(find.textContaining('Start countdown'), findsOneWidget);
    await tester.drag(find.text('Sound'), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Environment'), findsOneWidget);
    expect(find.text('dev'), findsOneWidget);
    expect(find.text('API'), findsOneWidget);
    expect(find.text('Device ID'), findsOneWidget);
    expect(find.text('installation'), findsOneWidget);
    expect(find.text('App version'), findsOneWidget);
    expect(find.text('1.0.0 (1)'), findsOneWidget);
  });
}
