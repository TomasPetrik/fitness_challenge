import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Training, history, and settings. The heart-rate screen stays inside training.
class AppTabs extends StatelessWidget {
  const AppTabs({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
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
              icon: const Icon(Icons.history),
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
