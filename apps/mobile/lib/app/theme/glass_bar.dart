import 'dart:ui';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/features/premium/presentation/widgets/premium_header_button.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Which edge of a glass bar keeps a hairline against the content.
enum GlassEdge { none, top, bottom }

/// Frosted glass for bars that sit over scrolling content.
class GlassBackdrop extends StatelessWidget {
  const GlassBackdrop({
    required this.child,
    this.edge = GlassEdge.none,
    super.key,
  });

  final Widget child;
  final GlassEdge edge;

  /// Mild frost: enough to keep titles readable, still clearly glass.
  static const double blurSigma = 18;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final night = palette.brightness == Brightness.dark;
    // Translucent wash over the blur. Dark stays dark enough for titles;
    // daylight stays milky so content shows through.
    final tint = night
        ? const Color(0xFF9AABBE).withValues(alpha: 0.06)
        : const Color(0xFFFFFFFF).withValues(alpha: 0.28);
    final line = night
        ? const Color(0xFFFFFFFF).withValues(alpha: 0.16)
        : palette.outlineVariant;
    final borderSide = BorderSide(color: line);
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tint,
            border: Border(
              top: edge == GlassEdge.top ? borderSide : BorderSide.none,
              bottom: edge == GlassEdge.bottom ? borderSide : BorderSide.none,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Action bar whose background is transparent, slightly blurred glass.
///
/// Tab screens use [GlassAppBar.tabs]. Pushed screens use [GlassAppBar.page].
/// Daylight uses the same header as night: a crest and wordmark on tabs, and
/// a crest beside the title on pushed screens.
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassAppBar.tabs({
    required this.darkSubtitle,
    required this.lightTitle,
    this.implyLeading = false,
    this.actions,
    this.onBack,
    this.bottom,
    super.key,
  }) : darkTitle = null,
       lightPageTitle = null,
       subtitle = null,
       onProfile = null,
       showCrest = false,
       showProfile = false,
       accentTitle = false;

  const GlassAppBar.page({
    required this.darkTitle,
    String? lightTitle,
    this.subtitle,
    this.actions,
    this.onProfile,
    this.onBack,
    this.bottom,
    this.showCrest = true,
    this.showProfile = true,
    this.accentTitle = false,
    this.implyLeading = true,
    super.key,
  }) : darkSubtitle = null,
       lightTitle = null,
       lightPageTitle = lightTitle;

  /// Line under FITNESS CHALLENGE on a tab. Settings uses this too.
  final String? darkSubtitle;

  /// Daylight line under FITNESS CHALLENGE on a tab.
  final String? lightTitle;

  final bool implyLeading;

  /// Pushed-screen title at night.
  final String? darkTitle;

  /// Crest beside a pushed title. Training screens leave this off.
  final bool showCrest;

  /// Person mark at the end of a pushed screen. Tab screens leave this off,
  /// because settings is already a bottom tab.
  final bool showProfile;

  /// Pushed-screen title in daylight. Falls back to [darkTitle].
  final String? lightPageTitle;

  /// Short line under a pushed title, such as the training date.
  final String? subtitle;

  /// Gold title like the Petrik Fitness wordmark on the dashboard.
  final bool accentTitle;

  final List<Widget>? actions;

  /// Replaces the default jump to Settings. Session screens confirm first.
  final VoidCallback? onProfile;

  /// Replaces the default back pop. Session screens confirm before leaving.
  final VoidCallback? onBack;
  final PreferredSizeWidget? bottom;

  static const double barHeight = 64;

  @override
  Size get preferredSize {
    return Size.fromHeight(barHeight + (bottom?.preferredSize.height ?? 0));
  }

  @override
  Widget build(BuildContext context) {
    final night = Theme.of(context).brightness == Brightness.dark;
    final palette = AppPalette.of(context);
    final wordmark = darkSubtitle != null;
    final Widget title;
    if (wordmark) {
      title = _Wordmark(
        subtitle: (night ? darkSubtitle : lightTitle)!,
        accentColor: _wordmarkAccent(palette),
        subtitleColor: palette.onSurfaceVariant,
      );
    } else {
      title = _PageTitle(
        label: night ? darkTitle! : (lightPageTitle ?? darkTitle!),
        subtitle: subtitle,
        showCrest: showCrest,
        titleColor: accentTitle ? _wordmarkAccent(palette) : null,
      );
    }
    return Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {
        final String location = GoRouter.of(context).state.matchedLocation;
        final bool paywallCrown =
            wordmark && showPremiumPaywallCrown(ref, location);
        return AppBar(
      toolbarHeight: barHeight,
      automaticallyImplyLeading: onBack == null && implyLeading,
      leading: onBack != null
          ? IconButton(
              tooltip: context.l10n.back,
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
            )
          : null,
      titleSpacing: 12,
      title: title,
      actions: <Widget>[
        ...?actions,
        if (AppConfig.current.environment != AppEnvironment.prod)
          _DevApiLogBarButton(),
        if (paywallCrown)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Center(child: paywallCrownHeaderButton(context, ref)),
          ),
        if (showProfile)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: AppBarProfileButton(
                soft: !night && wordmark,
                onPressed: onProfile,
              ),
            ),
          ),
      ],
      bottom: bottom,
      backgroundColor: const Color(0x00000000),
      surfaceTintColor: const Color(0x00000000),
      shadowColor: const Color(0x00000000),
      elevation: 0,
      scrolledUnderElevation: 0,
      forceMaterialTransparency: true,
      flexibleSpace: const GlassBackdrop(
        edge: GlassEdge.bottom,
        child: SizedBox.expand(),
      ),
        );
      },
    );
  }
}

/// Wordmark accent from Stitch training dashboard (`primary` token).
Color _wordmarkAccent(AppPalette palette) {
  return palette.brightness == Brightness.dark
      ? palette.gold
      : const Color(0xFF8D4B00);
}

class _Wordmark extends StatelessWidget {
  const _Wordmark({
    required this.subtitle,
    required this.accentColor,
    required this.subtitleColor,
  });

  final String subtitle;
  final Color accentColor;
  final Color subtitleColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(Icons.fitness_center, size: 22, color: accentColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'PETRIK FITNESS',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _headline(accentColor),
              ),
              Text(
                subtitle.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _sectionLabel(subtitleColor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PageTitle extends StatelessWidget {
  const _PageTitle({
    required this.label,
    required this.showCrest,
    this.subtitle,
    this.titleColor,
  });

  final String label;
  final String? subtitle;
  final bool showCrest;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final String? line = subtitle;
    return Row(
      children: <Widget>[
        if (showCrest) ...<Widget>[const _Crest(), const SizedBox(width: 8)],
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _headline(titleColor ?? palette.onSurface),
              ),
              if (line != null)
                Text(
                  line,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppFonts.body,
                    fontSize: 12,
                    height: 16 / 12,
                    color: palette.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Crest extends StatelessWidget {
  const _Crest();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'brand/logo-v1.png',
      height: 32,
      width: 32,
      fit: BoxFit.contain,
      semanticLabel: 'Petrik Fitness',
    );
  }
}

/// Dev-only shortcut to the in-memory REST call log.
class _DevApiLogBarButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.debugApiLogTooltip,
      icon: const Icon(Icons.http_outlined),
      onPressed: () => context.push('/debug/api-log'),
    );
  }
}

/// Person mark at the end of every design header. Opens settings.
class AppBarProfileButton extends StatelessWidget {
  const AppBarProfileButton({this.soft = false, this.onPressed, super.key});

  /// Daylight dashboard uses a pale amber disc instead of a solid one.
  final bool soft;

  /// When set, the caller decides where the mark goes.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final router = GoRouter.maybeOf(context);
    var onSettings = false;
    if (router != null) {
      try {
        onSettings = GoRouterState.of(context).uri.path == '/settings';
      } on GoError {
        // The header can rebuild while a redirect removes its route.
        onSettings = false;
      }
    }
    final Color fill = soft ? const Color(0xFFFEF3C7) : palette.gold;
    final Color icon = soft ? palette.gold : palette.onAmber;
    return Material(
      color: fill,
      shape: CircleBorder(
        side: soft
            ? const BorderSide(color: Color(0xFFFCD34D))
            : BorderSide.none,
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap:
            onPressed ??
            (router == null || onSettings
                ? null
                : () => context.go('/settings')),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(Icons.person, size: 18, color: icon),
        ),
      ),
    );
  }
}

TextStyle _headline(Color color) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.9,
    fontVariations: const <FontVariation>[FontVariation('wght', 600)],
    color: color,
  );
}

TextStyle _sectionLabel(Color color) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 10,
    height: 14 / 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 1,
    fontVariations: const <FontVariation>[FontVariation('wght', 700)],
    color: color,
  );
}

/// Space above scrolling content so it starts below the glass bar.
///
/// A [Scaffold] reports the full bar height only to its body. Callers that
/// build the scaffold still see just the status bar, so the toolbar is added
/// in that case. Content can still scroll up underneath the glass.
double glassTopInset(BuildContext context) {
  final top = MediaQuery.paddingOf(context).top;
  if (top >= GlassAppBar.barHeight) {
    return top;
  }
  return top + GlassAppBar.barHeight;
}

/// Keeps the first and last items clear of glass bars while the list can
/// still scroll underneath them.
EdgeInsets glassContentPadding(BuildContext context, EdgeInsets padding) {
  final inset = MediaQuery.paddingOf(context);
  return padding.copyWith(
    top: padding.top + glassTopInset(context),
    bottom: padding.bottom + inset.bottom,
  );
}
