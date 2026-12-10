import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/app_update/presentation/update_prompt.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final standards = switch (ref.watch(athleteProfileProvider)) {
      AthleteProfileReady(:final profile) => profile.standards,
      _ => const <TrainingStandard>[],
    };
    final l10n = context.l10n;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.tabs(
        darkSubtitle: l10n.appBarTraining,
        lightTitle: l10n.appBarTraining,
      ),
      body: ListView(
        padding: glassContentPadding(
          context,
          const EdgeInsets.fromLTRB(16, 16, 16, 96),
        ),
        children: <Widget>[
          const _PaywallOffer(),
          const UpdateAvailableBanner(),
          _ProtocolSection(
            heading: l10n.categoryStrength,
            child: _ProtocolCard(
              accent: protocolMarkColor(TrainingKind.strength, palette),
              badge: l10n.strengthBadge,
              badgeColor: protocolMarkColor(TrainingKind.strength, palette),
              mode: l10n.strengthMode,
              title: l10n.strengthTitle.toUpperCase(),
              detail: l10n.strengthDetail,
              spec: l10n.strengthSpec,
              specIcon: Icons.fitness_center,
              duration: l10n.durationStrength,
              icon: Icons.fitness_center,
              onOpen: () => _open(context, TrainingKind.strength),
            ),
          ),
          _ProtocolSection(
            heading: l10n.categoryEndurance,
            child: _ProtocolCard(
              accent: protocolMarkColor(TrainingKind.emom, palette),
              badge: l10n.emomBadge,
              badgeColor: protocolMarkColor(TrainingKind.emom, palette),
              mode: l10n.emomVolume,
              title: 'EMOM',
              detail: l10n.emomDetail,
              spec: l10n.emomSpec,
              specIcon: Icons.timer,
              duration: l10n.durationEmom,
              icon: Icons.bolt,
              iconFilled: true,
              onOpen: () => _open(context, TrainingKind.emom),
            ),
          ),
          if (standards.isNotEmpty)
            _ProtocolSection(
              heading: l10n.categoryCompetition,
              children: <Widget>[
                for (final TrainingStandard standard in TrainingStandard.values)
                  if (standards.contains(standard))
                    _ProtocolCard(
                      accent: protocolMarkColor(standard.kind, palette),
                      badge: l10n.tournamentMode,
                      badgeColor: protocolMarkColor(standard.kind, palette),
                      mode: l10n.intervals,
                      title: standard.label.toUpperCase(),
                      detail: l10n.standardDetail,
                      spec: l10n.standardSpec,
                      specIcon: Icons.donut_large,
                      duration: l10n.durationStandard,
                      icon: Icons.emoji_events,
                      onOpen: () => _open(context, standard.kind),
                    ),
              ],
            ),
          _ProtocolSection(
            heading: l10n.categoryConditioning,
            child: _ProtocolCard(
              accent: protocolMarkColor(TrainingKind.cardio, palette),
              badge: l10n.conditioning,
              badgeColor: protocolMarkColor(TrainingKind.cardio, palette),
              mode: l10n.cardioModes,
              title: 'CARDIO',
              detail: l10n.cardioDetail,
              spec: l10n.cardioSpec,
              specIcon: Icons.monitor_heart_outlined,
              duration: l10n.durationCardio,
              icon: Icons.monitor_heart_outlined,
              onOpen: () => _open(context, TrainingKind.cardio),
            ),
          ),
          _ProtocolSection(
            heading: l10n.categorySprint,
            child: _ProtocolCard(
              accent: protocolMarkColor(TrainingKind.speedFit, palette),
              badge: l10n.sprintProtocol,
              badgeColor: protocolMarkColor(TrainingKind.speedFit, palette),
              mode: l10n.explosiveness,
              title: 'SPEED FIT',
              detail: l10n.speedFitDetail,
              spec: l10n.speedFitSpec,
              specIcon: Icons.speed,
              duration: l10n.durationSpeedFit,
              icon: Icons.timer,
              onOpen: () => _open(context, TrainingKind.speedFit),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProtocolSection extends StatelessWidget {
  const _ProtocolSection({
    required this.heading,
    this.child,
    this.children,
  }) : assert(child != null || children != null);

  final String heading;
  final Widget? child;
  final List<Widget>? children;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final cards = children ?? <Widget>[child!];
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            heading.toUpperCase(),
            style: TextStyle(
              fontFamily: AppFonts.body,
              fontSize: 10,
              height: 14 / 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: palette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < cards.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 12),
            cards[i],
          ],
        ],
      ),
    );
  }
}

void _open(BuildContext context, TrainingKind kind) {
  unawaited(context.push('/training', extra: kind));
}

class _ProtocolCard extends StatelessWidget {
  const _ProtocolCard({
    required this.accent,
    required this.badge,
    required this.badgeColor,
    required this.mode,
    required this.title,
    required this.detail,
    required this.spec,
    required this.specIcon,
    required this.duration,
    required this.icon,
    required this.onOpen,
    this.iconFilled = false,
  });

  final Color accent;
  final String badge;
  final Color badgeColor;
  final String mode;
  final String title;
  final String detail;
  final String spec;
  final IconData specIcon;
  final String duration;
  final IconData icon;
  final VoidCallback onOpen;
  final bool iconFilled;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final night = palette.brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Ink(
          decoration: _hudCardDecoration(accent: accent, night: night),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: <Widget>[
                              _Chip(
                                label: badge,
                                background: badgeColor.withValues(
                                  alpha: night ? 0.14 : 0.08,
                                ),
                                foreground: badgeColor,
                                border: badgeColor.withValues(
                                  alpha: night ? 0.45 : 0.3,
                                ),
                              ),
                              Text(
                                mode.toUpperCase(),
                                style: _label(palette.onSurfaceVariant),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(title, style: _title(context, 28)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: night ? 0.16 : 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: accent.withValues(alpha: night ? 0.45 : 0.28),
                        ),
                      ),
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          icon,
                          color: accent,
                          size: 22,
                          fill: iconFilled ? 1.0 : 0.0,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  detail,
                  style: TextStyle(
                    fontFamily: AppFonts.body,
                    fontSize: 13,
                    height: 18 / 13,
                    color: palette.onSurfaceVariant,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: palette.outlineVariant.withValues(
                            alpha: night ? 0.4 : 1,
                          ),
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            specIcon,
                            size: 15,
                            color: palette.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              spec.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _label(palette.onSurface),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.schedule,
                            size: 15,
                            color: palette.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            duration.toUpperCase(),
                            style: _label(palette.onSurface),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

BoxDecoration _hudCardDecoration({
  required Color accent,
  required bool night,
}) {
  final base = night ? const Color(0xFF141923) : Colors.white;
  final List<BoxShadow> shadows;
  if (night) {
    shadows = <BoxShadow>[
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.65),
        blurRadius: 24,
        offset: const Offset(0, 8),
        spreadRadius: -8,
      ),
    ];
  } else {
    shadows = <BoxShadow>[
      BoxShadow(
        color: const Color(0xFF0F172A).withValues(alpha: 0.06),
        blurRadius: 16,
        offset: const Offset(0, 4),
        spreadRadius: -4,
      ),
      BoxShadow(
        color: const Color(0xFF0F172A).withValues(alpha: 0.04),
        blurRadius: 3,
        offset: const Offset(0, 1),
      ),
    ];
  }
  final glow = Color.alphaBlend(
    accent.withValues(alpha: night ? 0.16 : 0.08),
    base,
  );
  return BoxDecoration(
    borderRadius: BorderRadius.circular(12),
    color: base,
    border: Border.all(
      color: accent.withValues(alpha: night ? 0.34 : 0.28),
    ),
    boxShadow: shadows,
    gradient: RadialGradient(
      center: const Alignment(0.82, -0.72),
      radius: 1.05,
      colors: <Color>[glow, base],
      stops: const <double>[0, 0.6],
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.background,
    required this.foreground,
    this.border,
  });

  final String label;
  final Color background;
  final Color foreground;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: border ?? background),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(label.toUpperCase(), style: _label(foreground)),
      ),
    );
  }
}

class _PaywallOffer extends ConsumerStatefulWidget {
  const _PaywallOffer();

  @override
  ConsumerState<_PaywallOffer> createState() => _PaywallOfferState();
}

class _PaywallOfferState extends ConsumerState<_PaywallOffer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  void _open() {
    if (!mounted || !ref.read(offerPaywallProvider)) {
      return;
    }
    ref.read(offerPaywallProvider.notifier).clear();
    unawaited(context.push('/paywall?delay=1'));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(offerPaywallProvider, (bool? previous, bool next) {
      if (next) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _open());
      }
    });
    return const SizedBox.shrink();
  }
}

TextStyle _title(BuildContext context, double size) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: size,
    height: 1.15,
    fontWeight: FontWeight.w700,
    letterSpacing: size * 0.02,
    color: AppPalette.of(context).onSurface,
  );
}

TextStyle _label(Color color) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: color,
  );
}
