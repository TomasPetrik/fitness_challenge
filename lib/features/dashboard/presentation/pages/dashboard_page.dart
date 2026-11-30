import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/features/app_update/presentation/update_prompt.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/training/progression_goal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

const Color _silver = Color(0xFF8E99A8);
const Color _bronze = Color(0xFFB87333);

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final goal = ref.watch(progressionGoalProvider);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const GlassAppBar.tabs(
        darkSubtitle: 'Tréning',
        lightTitle: 'Tréning',
        lightWordmark: true,
      ),
      body: ListView(
        padding: glassContentPadding(
          context,
          const EdgeInsets.fromLTRB(16, 8, 16, 24),
        ),
        children: <Widget>[
          const UpdateAvailableBanner(),
          Text(
            'CHOOSE A TRAINING PROTOCOL',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: palette.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          for (final standard in TrainingStandard.values) ...<Widget>[
            _ProtocolCard(
              accent: _strap(standard, palette),
              badge: 'Tournament mode',
              badgeColor: _strap(standard, palette),
              mode: 'Intervals',
              title: standard.label.toUpperCase(),
              detail:
                  'Work and rest in exact rounds. Six exercises at this standard.',
              spec: '6 exercises · 6 rounds · 2:00 / 2:00',
              specIcon: Icons.timelapse,
              icon: Icons.fitness_center,
              onOpen: () => _open(context, standard.kind),
            ),
            const SizedBox(height: 16),
          ],
          _ProtocolCard(
            accent: _strap(goal, palette),
            badge: 'EMOM',
            badgeColor: _strap(goal, palette),
            mode: goal.shortLabel,
            title: 'EMOM',
            detail:
                'One exercise every minute, using the six ${goal.label} exercises.',
            spec: '6 exercises · 1:00 each',
            specIcon: Icons.timer,
            icon: Icons.timer,
            onOpen: () => _open(context, TrainingKind.emom),
          ),
          const SizedBox(height: 16),
          _ProtocolCard(
            accent: palette.zone2,
            badge: 'Sprint protocol',
            badgeColor: palette.zone2,
            mode: 'For time',
            title: 'SPEED FIT',
            detail: 'Angličáky, zhyby, and výpady. Ten repetitions each.',
            spec: '3 exercises · 10 reps',
            specIcon: Icons.speed,
            icon: Icons.bolt,
            onOpen: () => _open(context, TrainingKind.speedFit),
          ),
          const SizedBox(height: 28),
          Text(
            'INTERVAL TRAINING',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: palette.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          _ProtocolCard(
            accent: palette.rest,
            badge: 'Conditioning',
            badgeColor: palette.rest,
            mode: 'VO2Max',
            title: 'CARDIO INTERVALS',
            detail:
                'Short hard efforts and brief recoveries to raise conditioning and VO2Max.',
            spec: '8 rounds · 0:45 / 0:15',
            specIcon: Icons.monitor_heart_outlined,
            icon: Icons.monitor_heart_outlined,
            onOpen: () => _open(context, TrainingKind.cardio),
          ),
        ],
      ),
    );
  }
}

Color _strap(TrainingStandard standard, AppPalette palette) {
  return switch (standard) {
    TrainingStandard.gold => palette.amber,
    TrainingStandard.silver => _silver,
    TrainingStandard.bronze => _bronze,
  };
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
