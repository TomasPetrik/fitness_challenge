import 'dart:async';

import 'package:fitness_challenge/app/app_audio.dart';
import 'package:fitness_challenge/app/app_orientation.dart';
import 'package:fitness_challenge/app/keyboard_dismiss.dart';
import 'package:fitness_challenge/app/locale/locale_controller.dart';
import 'package:fitness_challenge/app/router/app_router.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/theme_mode_controller.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/emailed_code_inbox.dart';
import 'package:fitness_challenge/features/app_update/presentation/app_update_controller.dart';
import 'package:fitness_challenge/features/backend/app_lifecycle_sync.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/device/device_providers.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/entry/entry_flow.dart';
import 'package:fitness_challenge/features/premium/data/store_purchase_service.dart';
import 'package:fitness_challenge/features/premium/store_prices_provider.dart';
import 'package:fitness_challenge/features/premium/domain/feature_policy.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/timer/data/training_runtime.dart';
import 'package:fitness_challenge/features/timer/presentation/state/advanced_timer_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/interrupted_training_gate.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/state/training_session_state.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class FitnessChallengeApp extends ConsumerStatefulWidget {
  const FitnessChallengeApp({super.key});

  @override
  ConsumerState<FitnessChallengeApp> createState() =>
      _FitnessChallengeAppState();
}

class _FitnessChallengeAppState extends ConsumerState<FitnessChallengeApp>
    with WidgetsBindingObserver {
  GoRouter? _router;
  var _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router?.dispose();
    super.dispose();
  }

  /// Runs before the router, so the code screen and the pages under it stay.
  @override
  Future<bool> didPushRouteInformation(
    RouteInformation routeInformation,
  ) async {
    return ref.read(emailedCodeInboxProvider).deliver(routeInformation.uri);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    TrainingRuntime.instance.setLifecycle(state);
    if (state == AppLifecycleState.resumed) {
      unawaited(allowMixedAppAudio());
      unawaited(AppOrientation.reapply());
      unawaited(ref.read(appLaunchSyncProvider)(AppLaunchKind.foreground));
    } else {
      unawaited(ref.read(trainingSessionProvider.notifier).flushLive());
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = _router ??= createAppRouter(
      refresh: ref.read(routerRefreshProvider),
      updateState: () => ref.read(appUpdateControllerProvider),
      profileState: () => ref.read(athleteProfileProvider),
      entry: () => ref.read(entryDestinationProvider),
      historyOpen: () =>
          ref.read(featurePolicyProvider).allows(PremiumFeature.history),
      progressOpen: () =>
          ref.read(featurePolicyProvider).allows(PremiumFeature.progress),
    );
    ref.listen(entryDestinationProvider, (
      EntryDestination? previous,
      EntryDestination next,
    ) {
      if (previous != next) {
        ref.read(routerRefreshProvider).ping();
      }
    });
    if (!_started) {
      _started = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        unawaited(ref.read(appLaunchSyncProvider)(AppLaunchKind.coldStart));
      });
    }
    ref.watch(installationIdProvider);
    ref.watch(storePurchaseServiceProvider);
    // Loads store prices ahead of the paywall.
    ref.listen(storePricesProvider, (_, _) {});
    final runtime = TrainingRuntime.instance;
    runtime.bind();
    runtime.onPause = () {
      ref.read(advancedTimerProvider.notifier).pause();
    };
    runtime.onStop = () {
      ref.read(advancedTimerProvider.notifier).pause();
      if (ref.read(trainingSessionProvider) is TrainingSessionRecording) {
        unawaited(ref.read(trainingSessionProvider.notifier).stop());
      }
    };
    return MaterialApp.router(
      title: 'Petrik Fitness',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeResolutionCallback: (Locale? locale, Iterable<Locale> supported) {
        return resolveAppLocale(locale);
      },
      builder: (BuildContext context, Widget? child) {
        return KeyboardDismiss(
          child: InterruptedTrainingGate(
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      routerConfig: router,
    );
  }
}
