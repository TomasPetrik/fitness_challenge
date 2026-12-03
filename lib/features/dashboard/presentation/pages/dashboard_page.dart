import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/app_update/presentation/update_prompt.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/profile/presentation/standard_name.dart';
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
    final emomStandards = standards.isEmpty
        ? const <TrainingStandard>[TrainingStandard.gold]
        : standards;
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
          const EdgeInsets.fromLTRB(16, 8, 16, 24),
        ),
        children: <Widget>[
          const _PaywallOffer(),
          const UpdateAvailableBanner(),
          _CategoryHeading(l10n.categoryStrength),
          _ProtocolCard(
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
          const SizedBox(height: 16),
          _CategoryHeading(l10n.categoryEndurance),
          _ProtocolCard(
            accent: protocolMarkColor(TrainingKind.emom, palette),
            badge: l10n.emomBadge,
            badgeColor: protocolMarkColor(TrainingKind.emom, palette),
            mode: emomStandards
                .map((TrainingStandard standard) => standard.shortLabel)
                .join(' · '),
            title: 'EMOM',
            detail: l10n.emomDetail(
              emomStandards
                  .map(
                    (TrainingStandard standard) => standardName(l10n, standard),
                  )
                  .join(' · '),
            ),
            spec: l10n.emomSpec,
            specIcon: Icons.timer,
            duration: l10n.durationEmom,
            icon: Icons.bolt,
            onOpen: () => _open(context, TrainingKind.emom),
          ),
          const SizedBox(height: 16),
          if (standards.isNotEmpty) ...<Widget>[
            _CategoryHeading(l10n.categoryCompetition),
            for (final TrainingStandard standard in TrainingStandard.values)
              if (standards.contains(standard)) ...<Widget>[
                _ProtocolCard(
                  accent: protocolMarkColor(standard.kind, palette),
                  badge: l10n.tournamentMode,
                  badgeColor: protocolMarkColor(standard.kind, palette),
                  mode: l10n.intervals,
                  title: standard.label.toUpperCase(),
                  detail: l10n.standardDetail,
                  spec: l10n.standardSpec,
                  specIcon: Icons.timelapse,
                  duration: l10n.durationStandard,
                  icon: Icons.fitness_center,
                  onOpen: () => _open(context, standard.kind),
                ),
                const SizedBox(height: 16),
              ],
          ],
          _CategoryHeading(l10n.categoryConditioning),
          _ProtocolCard(
            accent: protocolMarkColor(TrainingKind.cardio, palette),
            badge: l10n.conditioning,
            badgeColor: protocolMarkColor(TrainingKind.cardio, palette),
            mode: 'VO2Max',
            title: 'CARDIO INTERVALS',
            detail: l10n.cardioDetail,
            spec: l10n.cardioSpec,
            specIcon: Icons.monitor_heart_outlined,
            duration: l10n.durationCardio,
            icon: Icons.monitor_heart_outlined,
            onOpen: () => _open(context, TrainingKind.cardio),
          ),
          const SizedBox(height: 16),
          _ProtocolCard(
            accent: protocolMarkColor(TrainingKind.lightCardio, palette),
            badge: l10n.conditioning,
            badgeColor: protocolMarkColor(TrainingKind.lightCardio, palette),
            mode: l10n.lightCardioMode,
            title: 'LIGHT CARDIO',
            detail: l10n.lightCardioDetail,
            spec: l10n.lightCardioSpec,
            specIcon: Icons.favorite_outline,
            duration: l10n.durationLightCardio,
            icon: Icons.favorite_outline,
            onOpen: () => _open(context, TrainingKind.lightCardio),
          ),
          const SizedBox(height: 16),
          _CategoryHeading(l10n.categorySprint),
          _ProtocolCard(
            accent: protocolMarkColor(TrainingKind.speedFit, palette),
            badge: l10n.sprintProtocol,
            badgeColor: protocolMarkColor(TrainingKind.speedFit, palette),
            mode: l10n.forTime,
            title: 'SPEED FIT',
            detail: l10n.speedFitDetail,
            spec: l10n.speedFitSpec,
            specIcon: Icons.speed,
            duration: l10n.durationSpeedFit,
            icon: Icons.timer,
            onOpen: () => _open(context, TrainingKind.speedFit),
          ),
        ],
      ),
    );
  }
}

class _CategoryHeading extends StatelessWidget {
  const _CategoryHeading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppPalette.of(context).onSurfaceVariant,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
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

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Material(
      color: palette.surfaceLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: palette.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ColoredBox(color: accent, child: const SizedBox(width: 6)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
                      child: Row(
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
                                        alpha: 0.14,
                                      ),
                                      foreground: badgeColor,
                                      border: badgeColor.withValues(alpha: 0.4),
                                    ),
                                    Text(
                                      mode.toUpperCase(),
                                      style: _label(palette.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(title, style: _title(context, 22)),
                                const SizedBox(height: 4),
                                Text(
                                  detail,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: palette.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.4),
                              ),
                            ),
                            child: SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(icon, color: accent, size: 22),
                            ),
                          ),
                        ],
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: palette.surface,
                        border: Border(
                          top: BorderSide(color: palette.outlineVariant),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              specIcon,
                              size: 18,
                              color: palette.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                spec.toUpperCase(),
                                style: _label(palette.onSurface),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(
                              Icons.schedule,
                              size: 16,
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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
