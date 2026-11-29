import 'package:fitness_challenge/app/app.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_adapter_status.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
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
        overrides: [heartRateRepositoryProvider.overrideWithValue(repository)],
        child: const FitnessChallengeApp(),
      ),
    );
    repository.adapter.add(HeartRateAdapterStatus.on);
    await tester.pump();

    expect(find.text('Fitness Challenge'), findsOneWidget);
    expect(find.text('Heart rate'), findsOneWidget);
    expect(find.text('Training'), findsOneWidget);
    expect(find.text('Timer'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
  });
}
