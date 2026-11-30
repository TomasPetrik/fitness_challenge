import 'dart:ui';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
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
/// Dark and light copy follow the Stitch headers.
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassAppBar.tabs({
    required this.darkSubtitle,
    required this.lightTitle,
    this.lightWordmark = false,
    this.implyLeading = false,
    this.onProfile,
    this.bottom,
    super.key,
  }) : darkTitle = null,
       lightPageTitle = null,
       actions = null,
       showCrest = false;

  const GlassAppBar.page({
    required this.darkTitle,
    String? lightTitle,
    this.actions,
    this.onProfile,
    this.bottom,
    this.showCrest = true,
    super.key,
  }) : darkSubtitle = null,
       lightTitle = null,
       lightWordmark = false,
       implyLeading = true,
       lightPageTitle = lightTitle;

  /// Line under FITNESS CHALLENGE on a dark tab. Settings uses this too.
  final String? darkSubtitle;

  /// Light tab label. Under the wordmark when [lightWordmark] is set.
  final String? lightTitle;

  /// Dashboard keeps the crest and wordmark in daylight. Other light tabs
  /// use a status dot and [lightTitle] alone.
  final bool lightWordmark;

  final bool implyLeading;

  /// Pushed-screen title at night.
  final String? darkTitle;

  /// Crest beside a pushed title. Training screens leave this off.
  final bool showCrest;

  /// Pushed-screen title in daylight. Falls back to [darkTitle].
  final String? lightPageTitle;

  final List<Widget>? actions;

  /// Replaces the default jump to Settings. Session screens confirm first.
  final VoidCallback? onProfile;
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
    final wordmark = darkSubtitle != null && (night || lightWordmark);
    final Widget title;
    if (wordmark) {
      title = _Wordmark(
        subtitle: (night ? darkSubtitle : lightTitle)!,
        subtitleColor: night ? palette.outline : palette.gold,
      );
    } else if (darkSubtitle != null) {
      title = _SectionTitle(label: lightTitle!);
    } else {
      title = _PageTitle(
        label: night ? darkTitle! : (lightPageTitle ?? darkTitle!),
        showCrest: showCrest && night,
      );
    }
    return AppBar(
      toolbarHeight: barHeight,
      automaticallyImplyLeading: implyLeading,
      titleSpacing: 12,
      title: title,
      actions: <Widget>[
        ...?actions,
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
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.subtitle, required this.subtitleColor});

  final String subtitle;
  final Color subtitleColor;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Row(
      children: <Widget>[
        const _Crest(),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'FITNESS CHALLENGE',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _headline(palette.onSurface),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const _SignalDot(),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _headline(AppPalette.of(context).onSurface),
          ),
        ),
      ],
    );
  }
}

class _PageTitle extends StatelessWidget {
  const _PageTitle({required this.label, required this.showCrest});

  final String label;
  final bool showCrest;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        if (showCrest) ...<Widget>[const _Crest(), const SizedBox(width: 8)],
        Expanded(
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _headline(AppPalette.of(context).onSurface),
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
      semanticLabel: 'Fitness Challenge crest',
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
    final onSettings =
        router != null && GoRouterState.of(context).uri.path == '/settings';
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

class _SignalDot extends StatelessWidget {
  const _SignalDot();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: Color(0xFFF59E0B),
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(dimension: 10),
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
