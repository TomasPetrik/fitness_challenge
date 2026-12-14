import 'package:fitness_challenge/features/premium/presentation/program_tab_reader_chrome.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Program-tab chrome only: animates the shell tab bar without rebuilding tabs.
class AppTabBarOverlay extends ConsumerWidget {
  const AppTabBarOverlay({
    required this.visibleOnOtherTabs,
    required this.child,
    super.key,
  });

  /// When false, the bar is always shown (Training, History, …).
  final bool visibleOnOtherTabs;

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool showBar = visibleOnOtherTabs ||
        ref.watch(programTabBottomBarVisibleProvider);
    return RepaintBoundary(
      child: IgnorePointer(
        ignoring: !showBar,
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          offset: showBar ? Offset.zero : const Offset(0, 1),
          child: child,
        ),
      ),
    );
  }
}