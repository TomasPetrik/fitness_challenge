import 'package:fitness_challenge/app/router/app_router.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/device/device_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class FitnessChallengeApp extends ConsumerStatefulWidget {
  const FitnessChallengeApp({super.key});

  @override
  ConsumerState<FitnessChallengeApp> createState() =>
      _FitnessChallengeAppState();
}

class _FitnessChallengeAppState extends ConsumerState<FitnessChallengeApp> {
  final GoRouter _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(installationIdProvider);
    return MaterialApp.router(
      title: 'Fitness Challenge',
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
