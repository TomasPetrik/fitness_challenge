import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/widgets/primary_cta_button.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Which price is highlighted. Selection stays on this screen.
enum PaywallPlan { monthly, yearly, lifetime }

/// Premium offer. It does not buy anything and it does not lock features.
class PaywallPage extends StatefulWidget {
  const PaywallPage({super.key, this.delayClose = false});

  /// Locks close and skip for five seconds. Only the offer at app start sets this.
  final bool delayClose;

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage>
    with SingleTickerProviderStateMixin {
  static const Duration _closeDelay = Duration(seconds: 5);

  PaywallPlan _plan = PaywallPlan.yearly;
  late final AnimationController _closeGate;
  Timer? _closeTimer;
  var _canClose = false;

  @override
  void initState() {
    super.initState();
    _closeGate = AnimationController(vsync: this, duration: _closeDelay);
    if (!widget.delayClose) {
      _closeGate.value = 1;
      _canClose = true;
      return;
    }
    unawaited(_closeGate.forward());
    _closeTimer = Timer(_closeDelay, () {
      if (mounted) {
        setState(() => _canClose = true);
      }
    });
  }

  @override
  void dispose() {
    _closeTimer?.cancel();
    _closeGate.dispose();
    super.dispose();
  }

  void _close() {
    unawaited(Navigator.of(context).maybePop());
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final bool short = MediaQuery.sizeOf(context).height <= 700;
    final double benefitGap = short ? 6 : 10;
    final double cardPad = short ? 10 : 14;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 16),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.paywallTitle.toUpperCase(),
                      style: TextStyle(
                        fontFamily: AppFonts.display,
                        fontSize: 32,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: palette.onSurface,
                      ),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _closeGate,
                    builder: (BuildContext context, Widget? child) {
                      return _CloseGate(
                        progress: _closeGate.value,
                        onPressed: _canClose ? _close : null,
                      );
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, short ? 4 : 12, 16, 8),
                children: <Widget>[
                  _Benefit(l10n.paywallBenefitAds, gap: benefitGap),
                  _Benefit(l10n.paywallBenefitHistory, gap: benefitGap),
                  _Benefit(l10n.paywallBenefitStats, gap: benefitGap),
                  _Benefit(l10n.paywallBenefitTypes, gap: benefitGap),
                  SizedBox(height: short ? 8 : 12),
                  _PlanCard(
                    title: l10n.paywallMonthly,
                    price: l10n.paywallPriceMonthly,
                    period: l10n.paywallPerMonth,
                    vertical: cardPad,
                    selected: _plan == PaywallPlan.monthly,
                    onTap: () => setState(() => _plan = PaywallPlan.monthly),
                  ),
                  const SizedBox(height: 8),
                  _PlanCard(
                    title: l10n.paywallYearly,
                    price: l10n.paywallPriceYearly,
                    period: l10n.paywallPerYear,
                    vertical: cardPad,
                    selected: _plan == PaywallPlan.yearly,
                    onTap: () => setState(() => _plan = PaywallPlan.yearly),
                  ),
                  const SizedBox(height: 8),
                  _PlanCard(
                    title: l10n.paywallLifetime,
                    price: l10n.paywallPriceLifetime,
                    period: l10n.paywallOnce,
                    vertical: cardPad,
                    selected: _plan == PaywallPlan.lifetime,
                    onTap: () => setState(() => _plan = PaywallPlan.lifetime),
                  ),
                ],
              ),
            ),
            AnimatedBuilder(
              animation: _closeGate,
              builder: (BuildContext context, Widget? child) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      child!,
                      const SizedBox(height: 16),
                      TextButton(
                        style: TextButton.styleFrom(
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                        ),
                        onPressed: () => context.push('/settings/unlock'),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(l10n.unlockPurchase.toUpperCase()),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SkipLabel(enabled: _canClose, onPressed: _close),
                    ],
                  ),
                );
              },
              child: PrimaryCtaButton(
                label: l10n.paywallContinue,
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkipLabel extends StatelessWidget {
  const _SkipLabel({required this.enabled, required this.onPressed});

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Color ink = AppPalette.of(context).onSurface;
    return Center(
      child: GestureDetector(
        onTap: enabled ? onPressed : null,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            context.l10n.paywallSkip,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 13,
              height: 1.2,
              color: ink.withValues(alpha: enabled ? 0.72 : 0.32),
            ),
          ),
        ),
      ),
    );
  }
}

class _CloseGate extends StatelessWidget {
  const _CloseGate({required this.progress, required this.onPressed});

  final double progress;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return IconButton(
      tooltip: context.l10n.paywallClose,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        foregroundColor: palette.onSurface,
        disabledForegroundColor: palette.onSurface,
      ),
      icon: SizedBox(
        width: 32,
        height: 32,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            CircularProgressIndicator(
              value: progress,
              strokeWidth: 2,
              color: palette.onSurface,
              backgroundColor: palette.outlineVariant,
            ),
            const Icon(Icons.close, size: 16),
          ],
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit(this.label, {required this.gap});

  final String label;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: gap),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.check, color: palette.amber, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: palette.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    required this.period,
    required this.vertical,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String price;
  final String period;
  final double vertical;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return Material(
      color: palette.surfaceLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? palette.amber : palette.outlineVariant,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (selected)
                ColoredBox(
                  color: palette.amber,
                  child: const SizedBox(width: 6),
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: vertical,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              title.toUpperCase(),
                              style: TextStyle(
                                fontFamily: AppFonts.display,
                                fontSize: 18,
                                height: 1.15,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.4,
                                color: palette.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              period,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: palette.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        price,
                        style: TextStyle(
                          fontFamily: AppFonts.display,
                          fontSize: 22,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                          color: palette.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
