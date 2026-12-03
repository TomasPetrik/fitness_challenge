import 'dart:async';

import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/premium/domain/feature_policy.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Training, standards, history, and settings.
class AppTabs extends ConsumerWidget {
  const AppTabs({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const int historyIndex = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool historyOpen = ref
        .watch(featurePolicyProvider)
        .allows(PremiumFeature.history);
    final Color historyColor = historyOpen
        ? AppPalette.of(context).onSurface
        : AppPalette.of(context).onSurfaceVariant;
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: GlassBackdrop(
        edge: GlassEdge.top,
        child: NavigationBar(
          backgroundColor: const Color(0x00000000),
          elevation: 0,
          shadowColor: const Color(0x00000000),
          surfaceTintColor: const Color(0x00000000),
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (int index) {
            if (index == historyIndex && !historyOpen) {
              unawaited(context.push('/paywall'));
              return;
            }
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          destinations: <NavigationDestination>[
            NavigationDestination(
              icon: const Icon(Icons.timer_outlined),
              selectedIcon: const Icon(Icons.timer),
              label: context.l10n.tabTraining.toUpperCase(),
            ),
            NavigationDestination(
              icon: const Icon(Icons.accessibility_new_outlined),
              selectedIcon: const Icon(Icons.accessibility_new),
              label: context.l10n.tabStandards.toUpperCase(),
            ),
            NavigationDestination(
              icon: Icon(Icons.history, color: historyColor),
              selectedIcon: Icon(Icons.history, color: historyColor),
              label: context.l10n.tabHistory.toUpperCase(),
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings),
              label: context.l10n.tabSettings.toUpperCase(),
            ),
          ],
        ),
      ),
    );
  }
}
