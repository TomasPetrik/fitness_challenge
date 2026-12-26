import 'dart:async';

import 'package:fitness_challenge/app/shell/app_tab_bar_overlay.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/premium/domain/feature_policy.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:fitness_challenge/features/premium/presentation/program_tab_reader_chrome.dart';
import 'package:fitness_challenge/features/premium/program_reading_providers.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Home, progress, standards, history, and settings.
class AppTabs extends ConsumerWidget {
  const AppTabs({required StatefulNavigationShell navigationShell, super.key})
    : _navigationShell = navigationShell,
      _frameIndex = null,
      _frameChild = null;

  /// The same tab chrome around one page, without a navigation shell.
  const AppTabs.frame({required int index, required Widget child, super.key})
    : _navigationShell = null,
      _frameIndex = index,
      _frameChild = child;

  final StatefulNavigationShell? _navigationShell;
  final int? _frameIndex;
  final Widget? _frameChild;

  static const int progressionIndex = 1;
  static const int exercisesIndex = 2;
  static const int historyIndex = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final FeaturePolicy policy = ref.watch(featurePolicyProvider);
    final bool historyOpen = policy.allows(PremiumFeature.history);
    final bool progressionOpen = policy.allows(PremiumFeature.progress);
    final bool programTab = ref.watch(ownedProgramTabIdProvider) != null;
    final int currentIndex = _navigationShell?.currentIndex ?? _frameIndex!;
    final bool onProgramTab =
        programTab && currentIndex == exercisesIndex;
    final l10n = context.l10n;
    final destinations = <_TabDestination>[
      _TabDestination(
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
        label: l10n.tabHome,
      ),
      _TabDestination(
        icon: Icons.trending_up,
        selectedIcon: Icons.trending_up,
        label: l10n.tabProgression,
        locked: !progressionOpen,
      ),
      _TabDestination(
        icon: programTab
            ? Icons.menu_book_outlined
            : Icons.accessibility_new_outlined,
        selectedIcon: programTab ? Icons.menu_book : Icons.accessibility_new,
        label: programTab ? l10n.tabProgram : l10n.tabStandards,
      ),
      _TabDestination(
        icon: Icons.history,
        selectedIcon: Icons.history,
        label: l10n.tabHistory,
        locked: !historyOpen,
      ),
      _TabDestination(
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings,
        label: l10n.tabSettings,
      ),
    ];
    final Widget tabBar = GlassBackdrop(
      edge: GlassEdge.top,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
          child: Row(
            children: <Widget>[
              for (int i = 0; i < destinations.length; i++)
                Expanded(
                  child: _TacticalTab(
                    destination: destinations[i],
                    selected: currentIndex == i,
                    onTap: () {
                      if ((i == historyIndex && !historyOpen) ||
                          (i == progressionIndex && !progressionOpen)) {
                        unawaited(
                          ref
                              .read(catalogProductsProvider.notifier)
                              .refreshForStorefront(),
                        );
                        unawaited(context.push('/paywall'));
                        return;
                      }
                      if (i == exercisesIndex && programTab) {
                        ref
                            .read(programTabBottomBarVisibleProvider.notifier)
                            .show();
                        if (i == currentIndex) {
                          ref.read(programReaderProvider.notifier).close();
                        }
                      }
                      final StatefulNavigationShell? shell = _navigationShell;
                      if (shell == null) {
                        return;
                      }
                      shell.goBranch(
                        i,
                        initialLocation: i == shell.currentIndex,
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      extendBody: true,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _navigationShell ?? _frameChild!,
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AppTabBarOverlay(
              visibleOnOtherTabs: !onProgramTab,
              child: tabBar,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabDestination {
  const _TabDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.locked = false,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool locked;
}

class _TacticalTab extends StatelessWidget {
  const _TacticalTab({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _TabDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final night = palette.brightness == Brightness.dark;
    final Color idle = palette.onSurfaceVariant;
    // Stitch HUD tab pill uses primary-container (amber), not wordmark primary (gold).
    final Color activeBg = palette.amber;
    final Color activeFg = night
        ? const Color(0xFF613B00)
        : palette.onAmber;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                selected ? destination.selectedIcon : destination.icon,
                size: 20,
                color: destination.locked
                    ? idle.withValues(alpha: 0.55)
                    : (selected ? activeFg : idle),
              ),
              const SizedBox(height: 2),
              Text(
                destination.label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppFonts.body,
                  fontSize: 10,
                  height: 14 / 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: destination.locked
                      ? idle.withValues(alpha: 0.55)
                      : (selected ? activeFg : idle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}