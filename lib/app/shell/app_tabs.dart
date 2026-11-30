import 'package:fitness_challenge/app/theme/glass_bar.dart';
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
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.timer_outlined),
              selectedIcon: Icon(Icons.timer),
              label: 'TRAINING',
            ),
            NavigationDestination(icon: Icon(Icons.history), label: 'HISTORY'),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'SETTINGS',
            ),
          ],
        ),
      ),
    );
  }
}
