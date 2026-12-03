import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Which price is highlighted. Selection stays on this screen.
enum PaywallPlan { monthly, yearly, lifetime }

/// Premium offer. It does not buy anything and it does not lock features.
class PaywallPage extends StatefulWidget {
  const PaywallPage({super.key});

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage>
    with SingleTickerProviderStateMixin {
  static const Duration _closeDelay = Duration(seconds: 5);

  PaywallPlan _plan = PaywallPlan.yearly;
  late final AnimationController _closeGate;
  late final Timer _closeTimer;
  var _canClose = false;

  @override
  void initState() {
    super.initState();
    _closeGate = AnimationController(vsync: this, duration: _closeDelay);
    unawaited(_closeGate.forward());
    _closeTimer = Timer(_closeDelay, () {
      if (mounted) {
        setState(() => _canClose = true);
      }
    });
  }

  @override
  void dispose() {
    _closeTimer.cancel();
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
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Align(
              alignment: Alignment.centerRight,
              child: AnimatedBuilder(
                animation: _closeGate,
                builder: (BuildContext context, Widget? child) {
                  return _CloseGate(
                    progress: _closeGate.value,
                    onPressed: _canClose ? _close : null,
                  );
                },
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: <Widget>[
                  Text(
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
                  const SizedBox(height: 16),
                  _Benefit(l10n.paywallBenefitAds),
                  _Benefit(l10n.paywallBenefitHistory),
                  _Benefit(l10n.paywallBenefitStats),
                  _Benefit(l10n.paywallBenefitTypes),
                  const SizedBox(height: 20),
                  _PlanCard(
                    title: l10n.paywallMonthly,
                    price: l10n.paywallPriceMonthly,
                    period: l10n.paywallPerMonth,
                    selected: _plan == PaywallPlan.monthly,
                    onTap: () => setState(() => _plan = PaywallPlan.monthly),
                  ),
                  const SizedBox(height: 8),
                  _PlanCard(
                    title: l10n.paywallYearly,
                    price: l10n.paywallPriceYearly,
                    period: l10n.paywallPerYear,
                    selected: _plan == PaywallPlan.yearly,
                    onTap: () => setState(() => _plan = PaywallPlan.yearly),
                  ),
                  const SizedBox(height: 8),
                  _PlanCard(
                    title: l10n.paywallLifetime,
                    price: l10n.paywallPriceLifetime,
                    period: l10n.paywallOnce,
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
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      child!,
                      const SizedBox(height: 4),
                      TextButton(
                        onPressed: () => context.push('/settings/unlock'),
                        child: Text(l10n.unlockPurchase.toUpperCase()),
                      ),
                      _SkipLabel(enabled: _canClose, onPressed: _close),
                    ],
                  ),
                );
              },
              child: FilledButton(
                onPressed: () {},
                child: Text(l10n.paywallContinue.toUpperCase()),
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text(
            context.l10n.paywallSkip,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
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
  const _Benefit(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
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
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String price;
  final String period;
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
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
