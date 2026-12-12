import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/widgets/primary_cta_button.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

const _privacyPolicyUrl = 'https://fitness.petrixon.com/privacy.html';
const _termsOfUseUrl = 'https://fitness.petrixon.com/terms.html';

/// Premium / paywall. Purchases are wired in a later phase; catalog comes from the API.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, this.delayClose = false});

  final bool delayClose;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage>
    with SingleTickerProviderStateMixin {
  static const Duration _closeDelay = Duration(seconds: 5);

  String? _selectedProductId;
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

  void _pickDefault(List<CatalogProduct> products) {
    if (_selectedProductId != null) {
      return;
    }
    final Iterable<CatalogProduct> subs = products.where(
      (CatalogProduct p) =>
          p.productKind == CatalogProduct.kindSubscription &&
          p.subscriptionPeriod == 'year',
    );
    final CatalogProduct? year = subs.isEmpty ? null : subs.first;
    if (year != null) {
      _selectedProductId = year.id;
      return;
    }
    final Iterable<CatalogProduct> anySub = products.where(
      (CatalogProduct p) => p.productKind == CatalogProduct.kindSubscription,
    );
    if (anySub.isNotEmpty) {
      _selectedProductId = anySub.first.id;
    }
  }

  Future<void> _openLegal(String url) async {
    final Uri? uri = Uri.tryParse(url);
    final bool opened =
        uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.couldNotOpen(url))),
      );
    }
  }

  void _onContinue() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.paywallPurchaseSoon)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final bool short = MediaQuery.sizeOf(context).height <= 700;
    final double benefitGap = short ? 6 : 10;
    final double cardPad = short ? 10 : 14;
    final AsyncValue<List<CatalogProduct>> catalog = ref.watch(
      catalogProductsProvider,
    );
    final Set<String> owned = _ownedProgramIds(ref);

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
              child: catalog.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Center(
                  child: TextButton(
                    onPressed: () => ref.invalidate(catalogProductsProvider),
                    child: Text(l10n.paywallCatalogRetry),
                  ),
                ),
                data: (List<CatalogProduct> products) {
                  _pickDefault(products);
                  final List<CatalogProduct> plans = _plans(products, owned);
                  final List<CatalogProduct> upgrades = _upgrades(products, owned);
                  final List<CatalogProduct> subs = _subscriptions(products);
                  return ListView(
                    padding: EdgeInsets.fromLTRB(16, short ? 4 : 12, 16, 8),
                    children: <Widget>[
                      _Benefit(l10n.paywallBenefitHistory, gap: benefitGap),
                      _Benefit(l10n.paywallBenefitStats, gap: benefitGap),
                      _Benefit(l10n.paywallBenefitTypes, gap: benefitGap),
                      _Benefit(l10n.paywallBenefitLibrary, gap: benefitGap),
                      if (plans.isNotEmpty) ...<Widget>[
                        SizedBox(height: short ? 10 : 14),
                        _SectionTitle(l10n.paywallSectionPlans),
                        const SizedBox(height: 8),
                        for (final CatalogProduct item in plans)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _ProductCard(
                              product: item,
                              vertical: cardPad,
                              selected: _selectedProductId == item.id,
                              onTap: () =>
                                  setState(() => _selectedProductId = item.id),
                            ),
                          ),
                      ],
                      if (upgrades.isNotEmpty) ...<Widget>[
                        SizedBox(height: short ? 6 : 10),
                        _SectionTitle(l10n.paywallSectionUpgrades),
                        const SizedBox(height: 8),
                        for (final CatalogProduct item in upgrades)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _ProductCard(
                              product: item,
                              vertical: cardPad,
                              selected: _selectedProductId == item.id,
                              onTap: () =>
                                  setState(() => _selectedProductId = item.id),
                            ),
                          ),
                      ],
                      if (subs.isNotEmpty) ...<Widget>[
                        SizedBox(height: short ? 6 : 10),
                        _SectionTitle(l10n.paywallSectionSubscription),
                        const SizedBox(height: 4),
                        Text(
                          l10n.paywallSubscriptionLegal,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: palette.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final CatalogProduct item in subs)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _ProductCard(
                              product: item,
                              vertical: cardPad,
                              selected: _selectedProductId == item.id,
                              onTap: () =>
                                  setState(() => _selectedProductId = item.id),
                            ),
                          ),
                      ],
                      const SizedBox(height: 12),
                      _WebUnlockCard(
                        onUnlock: () => context.push('/settings/unlock'),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.paywallRestorePurchasesHint,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: palette.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _onContinue,
                        child: Text(l10n.paywallRestorePurchases.toUpperCase()),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          TextButton(
                            onPressed: () => unawaited(_openLegal(_termsOfUseUrl)),
                            child: Text(l10n.termsOfUse),
                          ),
                          Text(
                            '·',
                            style: TextStyle(color: palette.onSurfaceVariant),
                          ),
                          TextButton(
                            onPressed: () =>
                                unawaited(_openLegal(_privacyPolicyUrl)),
                            child: Text(l10n.privacyPolicy),
                          ),
                        ],
                      ),
                    ],
                  );
                },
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
                      const SizedBox(height: 12),
                      _SkipLabel(enabled: _canClose, onPressed: _close),
                    ],
                  ),
                );
              },
              child: PrimaryCtaButton(
                label: l10n.paywallContinue,
                onPressed: _onContinue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Set<String> _ownedProgramIds(WidgetRef ref) {
  final AccountSession? session = ref
      .watch(accountControllerProvider)
      .asData
      ?.value;
  if (session == null) {
    return <String>{};
  }
  return session.programs.map((PurchasedProgram p) => p.id).toSet();
}

List<CatalogProduct> _plans(List<CatalogProduct> all, Set<String> owned) {
  return all
      .where(
        (CatalogProduct p) =>
            p.productKind == CatalogProduct.kindPlan && !owned.contains(p.id),
      )
      .toList();
}

List<CatalogProduct> _upgrades(List<CatalogProduct> all, Set<String> owned) {
  return all
      .where(
        (CatalogProduct p) =>
            p.productKind == CatalogProduct.kindUpgrade &&
            p.upgradeRequiresProductId != null &&
            owned.contains(p.upgradeRequiresProductId),
      )
      .toList();
}

List<CatalogProduct> _subscriptions(List<CatalogProduct> all) {
  return all
      .where((CatalogProduct p) => p.productKind == CatalogProduct.kindSubscription)
      .toList();
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        fontFamily: AppFonts.display,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: palette.onSurfaceVariant,
      ),
    );
  }
}

class _WebUnlockCard extends StatelessWidget {
  const _WebUnlockCard({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    return Material(
      color: palette.surfaceLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: palette.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.paywallWebPurchaseTitle,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: palette.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.unlockPurchaseBody,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: palette.onSurfaceVariant,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: onUnlock,
              child: Text(l10n.unlockPurchase.toUpperCase()),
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

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.vertical,
    required this.selected,
    required this.onTap,
  });

  final CatalogProduct product;
  final double vertical;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final String subtitle = product.subtitle ?? '';
    final String period = product.priceSuffix ?? product.periodLabel;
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
                              product.name.toUpperCase(),
                              style: TextStyle(
                                fontFamily: AppFonts.display,
                                fontSize: 18,
                                height: 1.15,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.4,
                                color: palette.onSurface,
                              ),
                            ),
                            if (subtitle.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: palette.onSurfaceVariant),
                              ),
                            ],
                            if (period.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                period,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: palette.onSurfaceVariant),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Text(
                        product.priceLabel,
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