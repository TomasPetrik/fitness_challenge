import 'dart:async';
import 'dart:math' as math;

import 'package:fitness_challenge/app/router/screen_visibility.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/theme/hud_card.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:fitness_challenge/features/app_update/presentation/update_prompt.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/training_program/data/program_tutorial_store.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/home_program_section.dart';
import 'package:fitness_challenge/features/training_program/presentation/widgets/home_program_tutorial.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> with RouteAware {
  /// The card offering to create a plan, which the tutorial draws its own over.
  final LayerLink _createPlanLink = LayerLink();
  final GlobalKey _programKey = GlobalKey();
  var _isTeaching = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (enclosingRoutes(context).lastOrNull case final ModalRoute<Object?> r) {
      rootRouteObserver.subscribe(this, r);
    }
    // Also when Home becomes the open tab.
    if (TickerMode.valuesOf(context).enabled) {
      unawaited(_teachFirstTime());
    }
  }

  @override
  void dispose() {
    rootRouteObserver.unsubscribe(this);
    super.dispose();
  }

  /// The paywall or the message about the purchase was closed.
  @override
  void didPopNext() => unawaited(_teachFirstTime());

  /// Nothing is over Home and its tab is the open one.
  bool get _isOnTop =>
      TickerMode.valuesOf(context).enabled &&
      enclosingRoutes(context).every((ModalRoute<Object?> r) => r.isCurrent);

  Future<void> _teachFirstTime() async {
    if (_isTeaching || !ref.read(offersPlanCreationProvider)) {
      return;
    }
    _isTeaching = true;
    try {
      if (!await ref.read(homeTutorialStoreProvider).wasSeen()) {
        await _teach();
      }
    } finally {
      _isTeaching = false;
    }
  }

  Future<void> _replayTutorial() async {
    if (_isTeaching) {
      return;
    }
    _isTeaching = true;
    try {
      await _teach();
    } finally {
      _isTeaching = false;
    }
  }

  Future<void> _teach() async {
    // What comes with Home, such as the message about a purchase, opens first.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_isOnTop) {
      return;
    }
    // The page slides in first.
    final Animation<double>? opening = enclosingRoutes(
      context,
    ).lastOrNull?.animation;
    while (mounted && opening != null && opening.isForwardOrCompleted) {
      if (opening.isCompleted) {
        break;
      }
      await WidgetsBinding.instance.endOfFrame;
    }
    await _scrollToProgram();
    if (!mounted ||
        !_isOnTop ||
        !ref.read(offersPlanCreationProvider)) {
      return;
    }
    final ProgramTutorialStore store = ref.read(homeTutorialStoreProvider);
    await showHomeProgramTutorial(context, link: _createPlanLink);
    await store.markSeen();
  }

  /// Moves the card above the step card at the bottom of the screen.
  Future<void> _scrollToProgram() async {
    if (!mounted) {
      return;
    }
    final ScrollController? scroll = PrimaryScrollController.maybeOf(context);
    if (scroll == null || !scroll.hasClients) {
      return;
    }
    scroll.jumpTo(0);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !scroll.hasClients) {
      return;
    }
    if (_programKey.currentContext?.findRenderObject() case final RenderBox box
        when box.hasSize) {
      const stepCard = 180.0;
      final double hidden =
          box.localToGlobal(Offset(0, box.size.height)).dy -
          (MediaQuery.sizeOf(context).height - stepCard);
      if (hidden > 0) {
        scroll.jumpTo(math.min(hidden, scroll.position.maxScrollExtent));
        await WidgetsBinding.instance.endOfFrame;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(offersPlanCreationProvider, (_, bool offers) {
      if (offers) {
        unawaited(_teachFirstTime());
      }
    });
    final palette = AppPalette.of(context);
    final standards = switch (ref.watch(athleteProfileProvider)) {
      AthleteProfileReady(:final profile) => profile.standards,
      _ => const <TrainingStandard>[],
    };
    final l10n = context.l10n;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.tabs(
        darkSubtitle: l10n.appBarHome,
        lightTitle: l10n.appBarHome,
        actions: <Widget>[
          if (ref.watch(offersPlanCreationProvider))
            IconButton(
              tooltip: l10n.homeTutorialReplay,
              onPressed: () => unawaited(_replayTutorial()),
              icon: const Icon(Icons.info_outline),
            ),
          const HomeProgramCalendarButton(),
        ],
      ),
      body: ListView(
        padding: glassContentPadding(
          context,
          const EdgeInsets.fromLTRB(16, 16, 16, 96),
        ),
        children: <Widget>[
          const _PaywallOffer(),
          const UpdateAvailableBanner(),
          HomeProgramSection(key: _programKey, createPlanLink: _createPlanLink),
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
              title: 'SPEEDFIT',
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
  unawaited(context.push(kind.sessionPath));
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
          decoration: hudCardDecoration(accent: accent, night: night),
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _open();
    });
  }

  void _open() {
    if (!mounted || !ref.read(offerPaywallProvider)) {
      return;
    }
    ref.read(offerPaywallProvider.notifier).clear();
    final AsyncValue<List<CatalogProduct>> catalog = ref.read(
      catalogProductsProvider,
    );
    if (!shouldOpenPostOnboardingPaywall(catalog)) {
      return;
    }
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
