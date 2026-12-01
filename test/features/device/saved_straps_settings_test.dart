import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/device/device_providers.dart';
import 'package:fitness_challenge/features/device/presentation/pages/device_page.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/last_strap_store.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/data/saved_straps_store.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_zones.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/heart_rate_providers.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/profile/domain/athlete_profile.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../heart_rate_monitor/fake_heart_rate_repository.dart';

void main() {
  testWidgets('settings lists straps, opens one to unpair, and adds another', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = FakeHeartRateRepository();
    addTearDown(repository.close);
    final straps = MemorySavedStrapsStore(const <SavedStrap>[
      SavedStrap(id: 'strap-1', name: 'Polar H10'),
      SavedStrap(id: 'strap-2', name: 'TICKR'),
    ]);
    final container = ProviderContainer(
      overrides: [
        heartRateRepositoryProvider.overrideWithValue(repository),
        lastStrapStoreProvider.overrideWithValue(MemoryLastStrapStore()),
        savedStrapsStoreProvider.overrideWithValue(straps),
        installationIdProvider.overrideWith((Ref ref) async => 'installation'),
        appVersionProvider.overrideWith((Ref ref) async => '1.0.0'),
        athleteProfileProvider.overrideWith(_ReadyProfile.new),
      ],
    );
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/settings',
      routes: <RouteBase>[
        GoRoute(
          path: '/settings',
          builder: (BuildContext context, GoRouterState state) {
            return const DevicePage();
          },
        ),
        GoRoute(
          path: '/heart-rate/devices',
          builder: (BuildContext context, GoRouterState state) {
            return const Scaffold(body: Text('scan'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.dark,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('CONNECTED DEVICES'), findsOneWidget);
    expect(find.text('Polar H10'), findsOneWidget);
    expect(find.text('TICKR'), findsOneWidget);
    expect(find.text('Add a device'), findsOneWidget);

    await tester.tap(find.text('Polar H10'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Remove pairing'), findsOneWidget);

    await tester.tap(find.text('Remove pairing'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(repository.unpaired, <String>['strap-1']);
    expect(find.text('Polar H10'), findsNothing);
    expect(find.text('TICKR'), findsOneWidget);

    await tester.tap(find.text('Add a device'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('scan'), findsOneWidget);
  });
}

class _ReadyProfile extends AthleteProfileController {
  @override
  AthleteProfileState build() {
    return const AthleteProfileReady(
      AthleteProfile(
        ageYears: 30,
        sex: Sex.male,
        standards: <TrainingStandard>[TrainingStandard.gold],
      ),
    );
  }
}
