import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/app_update/domain/update_policy.dart';
import 'package:fitness_challenge/features/app_update/presentation/app_update_controller.dart';
import 'package:fitness_challenge/features/app_update/presentation/update_prompt.dart';
import 'package:fitness_challenge/features/device/device_providers.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('required update shows the name, versions, and button', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const UpdatePolicy(
        status: UpdateStatus.required,
        minSupportedBuild: 5,
        latestBuild: 9,
        latestVersion: '1.0.2',
        updateUrl: 'https://example.test/app',
        message: 'Please update PETRIK FITNESS CHALLENGE to keep using the app.',
      ),
    );

    expect(find.text('REQUIRED APP UPDATE'), findsOneWidget);
    expect(find.text('1.0.0 → 1.0.2'), findsOneWidget);
    expect(find.textContaining('(1)'), findsNothing);
    expect(find.text('UPDATE THE APP'), findsOneWidget);
    expect(find.byIcon(Icons.system_update_alt), findsWidgets);
    expect(find.textContaining('Google Play'), findsNothing);
    expect(find.textContaining('App Store'), findsNothing);
    expect(find.textContaining('MB'), findsNothing);
    expect(find.text('New timer'), findsNothing);
    expect(find.textContaining('keep using the app'), findsOneWidget);
  });

  testWidgets('a console note is the only change text', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const UpdatePolicy(
        status: UpdateStatus.required,
        minSupportedBuild: 5,
        latestBuild: 9,
        updateUrl: 'https://example.test/app',
        message: 'New timer',
      ),
    );

    expect(find.text('New timer'), findsOneWidget);
    expect(find.textContaining('Polar'), findsNothing);
    expect(find.textContaining('→'), findsNothing);
  });
}

Future<void> _pump(WidgetTester tester, UpdatePolicy policy) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appVersionProvider.overrideWith((Ref ref) async => '1.0.0 (1)'),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.dark,
        home: const UpdateRequiredPage(),
      ),
    ),
  );
  ProviderScope.containerOf(
    tester.element(find.byType(UpdateRequiredPage)),
  ).read(appUpdateControllerProvider.notifier).apply(policy);
  await tester.pump();
}
