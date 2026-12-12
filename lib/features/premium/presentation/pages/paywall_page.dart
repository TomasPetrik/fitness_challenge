import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/widgets/primary_cta_button.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_filters.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_paywall_copy.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

const _privacyPolicyUrl = 'https://fitness.petrixon.com/privacy.html';
const _termsOfUseUrl = 'https://fitness.petrixon.com/terms.html';
const _athleteAsset = 'assets/paywall/athlete.jpg';

const List<double> _grayscale = <double>[
  0.2126,
  0.7152,
  0.0722,
  0,
  0,
  0.2126,
  0.7152,
  0.0722,
  0,
  0,
  0.2126,
  0.7152,
  0.0722,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
];

/// Premium / paywall. Purchases are wired in a later phase; catalog comes from the API.
///
/// Fixed layout: a faded athlete photograph, three training plans, two
/// subscriptions, then the purchase and legal actions. It does not scroll.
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
    final CatalogProduct? recommended = _recommendedPlan(
      catalogTrainingPlans(products),
    );
    if (recommended != null) {
      _selectedProductId = recommended.id;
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
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.couldNotOpen(url))));
    }
  }

  void _onContinue() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.paywallPurchaseSoon)));
  }

  void _select(String id) {
    setState(() => _selectedProductId = id);
  }

  bool _hasSubscriptions(AsyncValue<List<CatalogProduct>> catalog) {
    return catalog.maybeWhen(
      data: (List<CatalogProduct> products) =>
          catalogSubscriptions(products).isNotEmpty,
      orElse: () => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final bool short = MediaQuery.sizeOf(context).height <= 700;
    final AsyncValue<List<CatalogProduct>> catalog = ref.watch(
      catalogProductsProvider,
    );

    return Scaffold(
      backgroundColor: palette.shell,
      body: Stack(
        children: <Widget>[
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _AthleteBackdrop(),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                short ? 4 : 12,
                16,
                short ? 6 : 12,
              ),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          l10n.paywallTitle.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _oswald(
                            short ? 28 : 32,
                            FontWeight.w700,
                            0.04,
                            palette.onSurface,
                            height: 1.1,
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
                  Expanded(
                    child: catalog.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _) => Center(
                        child: TextButton(
                          onPressed: () =>
                              ref.invalidate(catalogProductsProvider),
                          child: Text(
                            l10n.paywallCatalogRetry,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      data: (List<CatalogProduct> products) {
                        _pickDefault(products);
                        final List<CatalogProduct> plans = catalogTrainingPlans(
                          products,
                        );
                        final List<CatalogProduct> subscriptions =
                            catalogSubscriptions(products);
                        return Column(
                          children: <Widget>[
                            const Spacer(),
                            if (plans.isNotEmpty) ...<Widget>[
                              _PlansHeader(onceLabel: l10n.paywallOnce),
                              const SizedBox(height: 10),
                              _PlanRow(
                                plans: plans,
                                selectedId: _selectedProductId,
                                onSelect: _select,
                              ),
                            ],
                            if (subscriptions.isNotEmpty) ...<Widget>[
                              SizedBox(height: short ? 12 : 16),
                              _SubscriptionHeader(
                                label: l10n.paywallSectionSubscription,
                              ),
                              const SizedBox(height: 6),
                              _SubscriptionRow(
                                subscriptions: subscriptions,
                                selectedId: _selectedProductId,
                                onSelect: _select,
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                  if (_hasSubscriptions(catalog)) ...<Widget>[
                    SizedBox(height: short ? 8 : 12),
                    Text(
                      l10n.paywallSubscriptionLegal,
                      maxLines: short ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: _jakarta(
                        13,
                        FontWeight.w400,
                        0,
                        palette.onSurfaceVariant.withValues(alpha: 0.8),
                        height: 1.35,
                      ),
                    ),
                    SizedBox(height: short ? 8 : 12),
                  ],
                  AnimatedBuilder(
                    animation: _closeGate,
                    builder: (BuildContext context, Widget? child) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          child!,
                          const SizedBox(height: 8),
                          _FooterLinks(
                            onRestore: _onContinue,
                            onUnlock: () => context.push('/settings/unlock'),
                            onTerms: () =>
                                unawaited(_openLegal(_termsOfUseUrl)),
                            onPrivacy: () =>
                                unawaited(_openLegal(_privacyPolicyUrl)),
                          ),
                        ],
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
          ),
        ],
      ),
    );
  }
}

CatalogProduct? _recommendedPlan(List<CatalogProduct> plans) {
  if (plans.isEmpty) {
    return null;
  }
  for (final CatalogProduct plan in plans) {
    if (plan.featured) {
      return plan;
    }
  }
  return plans[plans.length ~/ 2];
}

class _AthleteBackdrop extends StatelessWidget {
  const _AthleteBackdrop();

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return IgnorePointer(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.62,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            ColorFiltered(
              colorFilter: const ColorFilter.matrix(_grayscale),
              child: Image.asset(
                _athleteAsset,
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.15),
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    palette.shell.withValues(alpha: 0.72),
                    palette.shell.withValues(alpha: 0.28),
                    palette.shell.withValues(alpha: 0.45),
                    palette.shell,
                  ],
                  stops: const <double>[0, 0.28, 0.62, 1],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlansHeader extends StatelessWidget {
  const _PlansHeader({required this.onceLabel});

  final String onceLabel;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final AppLocalizations l10n = context.l10n;
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            l10n.paywallSectionPlans.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _jakarta(12, FontWeight.w600, 0.06, palette.gold),
          ),
        ),
        const SizedBox(width: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: palette.surfaceHigh,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: palette.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            child: Text(
              onceLabel.toUpperCase(),
              style: _jakarta(
                10,
                FontWeight.w700,
                0.08,
                palette.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SubscriptionHeader extends StatelessWidget {
  const _SubscriptionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        label.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _jakarta(
          10,
          FontWeight.w700,
          0.08,
          AppPalette.of(context).onSurfaceVariant,
        ),
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({
    required this.plans,
    required this.selectedId,
    required this.onSelect,
  });

  final List<CatalogProduct> plans;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (var i = 0; i < plans.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _PlanCard(
              product: plans[i],
              selected: selectedId == plans[i].id,
              onTap: () => onSelect(plans[i].id),
            ),
          ),
        ],
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.product,
    required this.selected,
    required this.onTap,
  });

  final CatalogProduct product;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final bool short = MediaQuery.sizeOf(context).height <= 700;
    final bool narrow = MediaQuery.sizeOf(context).width < 380;
    final AppLocalizations l10n = context.l10n;
    final String detail = catalogPaywallPeriodSuffix(l10n, product);
    final String description = catalogPaywallPlanDescription(l10n, product);
    final double aspectRatio = short ? 0.72 : 0.62;
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: _SelectableSurface(
        selected: selected,
        fill: selected ? palette.surface : palette.surfaceLow,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: narrow ? 4 : 8,
            vertical: short ? 8 : 10,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                catalogPaywallProductTitle(l10n, product).toUpperCase(),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _oswald(
                  narrow ? 14 : 16,
                  FontWeight.w600,
                  0.02,
                  selected ? palette.gold : palette.onSurface,
                ),
              ),
              SizedBox(height: short ? 4 : 6),
              Expanded(
                child: Text(
                  description,
                  textAlign: TextAlign.center,
                  maxLines: short ? 4 : 5,
                  overflow: TextOverflow.ellipsis,
                  style: _jakarta(
                    narrow ? 10 : 11,
                    FontWeight.w400,
                    0,
                    palette.onSurfaceVariant,
                    height: 1.3,
                  ),
                ),
              ),
              SizedBox(height: short ? 4 : 6),
              Text(
                product.priceLabel,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _oswald(
                  narrow ? 20 : 24,
                  FontWeight.w700,
                  0,
                  palette.onSurface,
                  height: 1,
                  tabular: true,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _jakarta(
                  narrow ? 10 : 11,
                  FontWeight.w400,
                  0,
                  palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubscriptionRow extends StatelessWidget {
  const _SubscriptionRow({
    required this.subscriptions,
    required this.selectedId,
    required this.onSelect,
  });

  final List<CatalogProduct> subscriptions;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var i = 0; i < subscriptions.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: _SubscriptionCard(
                product: subscriptions[i],
                selected: selectedId == subscriptions[i].id,
                onTap: () => onSelect(subscriptions[i].id),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({
    required this.product,
    required this.selected,
    required this.onTap,
  });

  final CatalogProduct product;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final AppLocalizations l10n = context.l10n;
    final String detail = catalogPaywallPeriodSuffix(l10n, product);
    return _SelectableSurface(
      selected: selected,
      fill: selected ? palette.surface : palette.canvas,
      idleBorder: palette.outlineVariant.withValues(alpha: 0.6),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                catalogPaywallProductTitle(l10n, product).toUpperCase(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _jakarta(
                  12,
                  FontWeight.w600,
                  0.04,
                  palette.onSurfaceVariant,
                  height: 1.15,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  product.priceLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _oswald(
                    18,
                    FontWeight.w600,
                    0.02,
                    palette.onSurface,
                    height: 1,
                    tabular: true,
                  ),
                ),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _jakarta(
                      10,
                      FontWeight.w700,
                      0.04,
                      palette.onSurfaceVariant.withValues(alpha: 0.8),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectableSurface extends StatelessWidget {
  const _SelectableSurface({
    required this.selected,
    required this.fill,
    required this.onTap,
    required this.child,
    this.idleBorder,
  });

  final bool selected;
  final Color fill;
  final Color? idleBorder;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final BorderRadius radius = BorderRadius.circular(8);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: selected
            ? <BoxShadow>[
                BoxShadow(
                  color: palette.amber.withValues(alpha: 0.28),
                  blurRadius: 16,
                ),
              ]
            : null,
      ),
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected
                ? palette.amber
                : (idleBorder ?? palette.outlineVariant),
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: child),
      ),
    );
  }
}

class _FooterLinks extends StatelessWidget {
  const _FooterLinks({
    required this.onRestore,
    required this.onUnlock,
    required this.onTerms,
    required this.onPrivacy,
  });

  final VoidCallback onRestore;
  final VoidCallback onUnlock;
  final VoidCallback onTerms;
  final VoidCallback onPrivacy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final ButtonStyle action = TextButton.styleFrom(
      foregroundColor: palette.onSurface,
      minimumSize: const Size(0, 32),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      visualDensity: VisualDensity.compact,
      textStyle: _jakarta(12, FontWeight.w700, 0.06, palette.onSurface),
    );
    final ButtonStyle legal = TextButton.styleFrom(
      foregroundColor: palette.onSurfaceVariant,
      minimumSize: const Size(0, 28),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      visualDensity: VisualDensity.compact,
      textStyle: _jakarta(13, FontWeight.w400, 0, palette.onSurfaceVariant),
    );
    return Column(
      children: <Widget>[
        TextButton(
          style: action,
          onPressed: onRestore,
          child: Text(
            l10n.paywallRestorePurchases.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
        TextButton(
          style: action,
          onPressed: onUnlock,
          child: Text(
            l10n.unlockPurchase.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Flexible(
              child: TextButton(
                style: legal,
                onPressed: onTerms,
                child: Text(
                  l10n.termsOfUse,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            Text('•', style: TextStyle(color: palette.onSurfaceVariant)),
            Flexible(
              child: TextButton(
                style: legal,
                onPressed: onPrivacy,
                child: Text(
                  l10n.privacyPolicy,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ],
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

TextStyle _oswald(
  double size,
  FontWeight weight,
  double em,
  Color color, {
  double height = 1.15,
  bool tabular = false,
}) {
  return TextStyle(
    fontFamily: AppFonts.display,
    fontSize: size,
    height: height,
    fontWeight: weight,
    fontVariations: <FontVariation>[
      FontVariation('wght', weight.value.toDouble()),
    ],
    letterSpacing: size * em,
    color: color,
    fontFeatures: tabular
        ? const <FontFeature>[FontFeature.tabularFigures()]
        : null,
  );
}

TextStyle _jakarta(
  double size,
  FontWeight weight,
  double em,
  Color color, {
  double height = 1.25,
}) {
  return TextStyle(
    fontFamily: AppFonts.body,
    fontSize: size,
    height: height,
    fontWeight: weight,
    fontVariations: <FontVariation>[
      FontVariation('wght', weight.value.toDouble()),
    ],
    letterSpacing: em == 0 ? 0 : size * em,
    color: color,
  );
}
