import 'dart:async';

import 'package:fitness_challenge/app/router/app_router.dart';
import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/widgets/info_bottom_sheet.dart';
import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/activate_purchased_access.dart';
import 'package:fitness_challenge/features/premium/data/store_purchase_service.dart';
import 'package:fitness_challenge/features/premium/pending_store_purchase.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_filters.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_paywall_copy.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/domain/store_price.dart';
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:fitness_challenge/features/premium/store_prices_provider.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:url_launcher/url_launcher.dart';

const _privacyPolicyUrl = 'https://fitness.petrixon.com/privacy.html';
const _termsOfUseUrl = 'https://fitness.petrixon.com/terms.html';
const _athleteAsset = 'assets/paywall/athlete.jpg';
const Radius _paywallCardRadius = Radius.circular(12);
const BorderRadius _paywallCardShape = BorderRadius.all(_paywallCardRadius);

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

/// Premium / paywall. Offers come from the API, prices only from the store.
///
/// Fixed layout: a faded athlete photograph, three training plans, two
/// subscriptions, then the purchase and legal actions. It does not scroll.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({
    super.key,
    this.delayClose = false,
    this.resumePurchaseProductId,
  });

  final bool delayClose;
  final String? resumePurchaseProductId;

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
  var _purchasing = false;
  var _autoPurchaseAttempted = false;
  var _autoActivateAttempted = false;
  var _activating = false;
  var _leavingAfterPurchase = false;
  var _refreshingCatalog = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_refreshCatalog());
        _reloadMissingPrices();
        ref.read(storePurchaseServiceProvider);
        unawaited(_maybeResumePurchaseAfterSignIn());
        unawaited(_maybeResumeActivateAfterSignIn());
      }
    });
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

  void _leavePaywall() {
    ref.read(paywallCheckoutActiveProvider.notifier).deactivate();
    ref.read(pendingStorePurchaseProvider.notifier).clear();
    ref.read(pendingActivateAccessProvider.notifier).clear();
    ref.read(paywallAutoResumeGateProvider.notifier).reset();
    final GoRouter? router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
        return;
      }
      router.go('/');
      return;
    }
    unawaited(Navigator.of(context).maybePop());
  }

  Future<void> _refreshCatalog() async {
    if (!_refreshingCatalog) {
      setState(() => _refreshingCatalog = true);
    }
    try {
      await ref.read(catalogProductsProvider.notifier).refreshForStorefront();
    } on Object {
      // The catalog state carries the error and the page offers a retry.
    }
    if (mounted) {
      setState(() => _refreshingCatalog = false);
    }
  }

  /// Preloading may have failed, for example when the app started offline.
  void _reloadMissingPrices() {
    final List<CatalogProduct> products =
        ref.read(catalogProductsProvider).value ?? const <CatalogProduct>[];
    if (!ref.read(storePricesProvider).isLoading &&
        products.any((CatalogProduct p) => !_hasStorePrice(p.id))) {
      ref.invalidate(storePricesProvider);
    }
  }

  void _pickDefault(List<CatalogProduct> products) {
    if (_selectedProductId != null) {
      return;
    }
    final CatalogProduct? plan = _defaultPlan(
      products,
      ownedProgramIds(ref.read(accountControllerProvider).value),
    );
    if (plan != null) {
      _selectedProductId = plan.id;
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

  String _paywallReturnPath() {
    final Uri uri = GoRouterState.of(context).uri;
    final Map<String, String> params = Map<String, String>.from(
      uri.queryParameters,
    )
      ..remove('resumePurchase')
      ..remove('delay');
    return Uri(
      path: uri.path,
      queryParameters: params.isEmpty ? null : params,
    ).toString();
  }

  void _stashPendingPurchase(String catalogProductId) {
    ref.read(pendingStorePurchaseProvider.notifier).stash(
      catalogProductId: catalogProductId,
      returnPath: _paywallReturnPath(),
    );
  }

  void _stashPurchaseIntent(String catalogProductId) {
    ref.read(paywallCheckoutActiveProvider.notifier).activate();
    _stashPendingPurchase(catalogProductId);
  }

  void _retainCheckoutAfterFailure(String catalogProductId) {
    ref.read(paywallCheckoutActiveProvider.notifier).activate();
    ref.read(pendingStorePurchaseProvider.notifier).stash(
      catalogProductId: catalogProductId,
      returnPath: _paywallReturnPath(),
    );
  }

  Future<void> _maybeResumePurchaseAfterSignIn() async {
    if (_autoPurchaseAttempted || _purchasing) {
      return;
    }
    final AccountSession? session = ref
        .read(accountControllerProvider)
        .asData
        ?.value;
    if (session == null) {
      return;
    }
    final PendingStorePurchase? pending = ref.read(pendingStorePurchaseProvider);
    final String? resumeId =
        widget.resumePurchaseProductId ??
        pending?.catalogProductId;
    if (resumeId == null || resumeId.isEmpty) {
      return;
    }
    if (!ref.read(paywallAutoResumeGateProvider.notifier).claim(resumeId)) {
      _autoPurchaseAttempted = true;
      setState(() => _selectedProductId = resumeId);
      return;
    }
    _autoPurchaseAttempted = true;
    setState(() => _selectedProductId = resumeId);
    try {
      await ref.read(catalogProductsProvider.notifier).waitForCatalog();
    } on Object {
      return;
    }
    if (!mounted) {
      return;
    }
    try {
      await ref.read(storePricesProvider.future);
    } on Object {
      // Without a price, _onContinue refuses the purchase.
    }
    if (!mounted) {
      return;
    }
    await _onContinue();
  }

  Future<void> _maybeResumeActivateAfterSignIn() async {
    if (_autoActivateAttempted || _activating || _purchasing) {
      return;
    }
    if (ref.read(pendingActivateAccessProvider) == null) {
      return;
    }
    final AccountSession? session = ref
        .read(accountControllerProvider)
        .asData
        ?.value;
    if (session == null) {
      return;
    }
    _autoActivateAttempted = true;
    await _runActivateAccess(clearPending: true);
  }

  Future<void> _onActivateAccess() async {
    if (_purchasing || _activating) {
      return;
    }
    final AccountSession? session = ref
        .read(accountControllerProvider)
        .asData
        ?.value;
    if (session == null) {
      ref.read(pendingActivateAccessProvider.notifier).stash(
        returnPath: _paywallReturnPath(),
      );
      unawaited(context.push('/welcome/email'));
      return;
    }
    await _runActivateAccess(clearPending: true);
  }

  Future<void> _runActivateAccess({required bool clearPending}) async {
    final AppLocalizations l10n = context.l10n;
    setState(() => _activating = true);
    try {
      final ActivateAccessResult result = await activatePurchasedAccess(ref);
      if (!mounted) {
        return;
      }
      if (clearPending) {
        ref.read(pendingActivateAccessProvider.notifier).clear();
      }
      switch (result.outcome) {
        case ActivateAccessOutcome.unlocked:
          _finishPurchaseAndGoHome(l10n.paywallActivateSuccess);
        case ActivateAccessOutcome.purchaseLinkedElsewhere:
          _showPurchaseMessage(l10n.paywallPurchaseLinkedElsewhere);
        case ActivateAccessOutcome.storeUnavailable:
          _showPurchaseMessage(l10n.paywallActivateWebOnlyHint);
        case ActivateAccessOutcome.storeError:
          _showPurchaseMessage(l10n.paywallActivateStoreError);
        case ActivateAccessOutcome.nothingFound:
          _showPurchaseMessage(l10n.paywallActivateNothingFound);
      }
    } on AuthFailure catch (error) {
      if (!mounted) {
        return;
      }
      _showPurchaseMessage(_authPurchaseError(l10n, error));
    } on Object {
      if (!mounted) {
        return;
      }
      _showPurchaseMessage(l10n.paywallPurchaseFailed);
    } finally {
      if (mounted) {
        setState(() => _activating = false);
      }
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

  Future<void> _onContinue() async {
    if (_purchasing) {
      return;
    }
    final AppLocalizations l10n = context.l10n;
    final String? selectedId = _selectedProductId;
    if (selectedId == null || selectedId.isEmpty) {
      _showPurchaseMessage(l10n.paywallSelectProduct);
      return;
    }
    final List<CatalogProduct>? products = ref
        .read(catalogProductsProvider)
        .asData
        ?.value;
    if (products == null) {
      return;
    }
    CatalogProduct? product;
    for (final CatalogProduct item in products) {
      if (item.id == selectedId) {
        product = item;
        break;
      }
    }
    if (product == null) {
      return;
    }
    final StorePurchaseService billing = ref.read(storePurchaseServiceProvider);
    if (!billing.supportsStorePurchase) {
      _showPurchaseMessage(l10n.paywallStoreUnavailable);
      return;
    }
    if (!_hasStorePrice(selectedId)) {
      _showPurchaseMessage(l10n.paywallStoreUnavailable);
      return;
    }
    final AccountSession? session = ref
        .read(accountControllerProvider)
        .asData
        ?.value;
    if (session == null) {
      _stashPendingPurchase(selectedId);
      unawaited(context.push('/welcome/email'));
      return;
    }
    ref.read(paywallAutoResumeGateProvider.notifier).reset();
    ref.read(paywallCheckoutActiveProvider.notifier).activate();
    _stashPurchaseIntent(selectedId);
    setState(() => _purchasing = true);
    try {
      await billing.buy(product);
      if (!mounted) {
        return;
      }
      _finishPurchaseAndGoHome(l10n.paywallPurchaseSuccess);
    } on StorePurchaseException catch (error) {
      if (!mounted) {
        return;
      }
      if (error.code == 'canceled') {
        ref.read(paywallCheckoutActiveProvider.notifier).deactivate();
        ref.read(pendingStorePurchaseProvider.notifier).clear();
        return;
      }
      if (isAlreadyOwnedStoreError(error)) {
        try {
          await billing.recoverOwned(product);
          if (!mounted) {
            return;
          }
          _finishPurchaseAndGoHome(l10n.paywallPurchaseSuccess);
          return;
        } on StorePurchaseException catch (recoverError) {
          if (!mounted) {
            return;
          }
          _retainCheckoutAfterFailure(selectedId);
          _showPurchaseMessage(_billingError(l10n, recoverError));
          return;
        } on AuthFailure catch (recoverAuth) {
          if (!mounted) {
            return;
          }
          _retainCheckoutAfterFailure(selectedId);
          _showPurchaseMessage(_authPurchaseError(l10n, recoverAuth));
          return;
        } on Object {
          if (!mounted) {
            return;
          }
          _retainCheckoutAfterFailure(selectedId);
          _showPurchaseMessage(l10n.paywallPurchaseFailed);
          return;
        }
      }
      _retainCheckoutAfterFailure(selectedId);
      _showPurchaseMessage(_billingError(l10n, error));
    } on AuthFailure catch (error) {
      if (!mounted) {
        return;
      }
      _retainCheckoutAfterFailure(selectedId);
      _showPurchaseMessage(_authPurchaseError(l10n, error));
    } on Object {
      if (!mounted) {
        return;
      }
      _retainCheckoutAfterFailure(selectedId);
      _showPurchaseMessage(l10n.paywallPurchaseFailed);
    } finally {
      if (mounted) {
        setState(() => _purchasing = false);
      }
    }
  }

  void _showPurchaseMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  bool _purchaseUnlocked(AccountSession session) {
    return session.premium || session.programs.isNotEmpty;
  }

  void _finishPurchaseAndGoHome(String message) {
    if (!mounted || _leavingAfterPurchase) {
      return;
    }
    _leavingAfterPurchase = true;
    ref.read(pendingStorePurchaseProvider.notifier).clear();
    ref.read(pendingActivateAccessProvider.notifier).clear();
    ref.read(paywallCheckoutActiveProvider.notifier).deactivate();
    ref.read(paywallAutoResumeGateProvider.notifier).reset();
    ref.read(routerRefreshProvider).ping();
    context.go('/');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? root = rootNavigatorKey.currentContext;
      if (root == null) {
        return;
      }
      final AppLocalizations rootL10n = root.l10n;
      unawaited(
        showInfoBottomSheet(
          root,
          title: rootL10n.premiumUnlockedTitle,
          message: message,
          actionLabel: rootL10n.paywallContinue,
        ),
      );
    });
  }

  String _billingError(AppLocalizations l10n, StorePurchaseException error) {
    if (isAlreadyOwnedStoreError(error)) {
      return l10n.paywallRestorePurchasesHint;
    }
    return switch (error.code) {
      'unavailable' || 'no_sku' || 'unknown_product' => l10n.paywallStoreUnavailable,
      'timeout' || 'already_owned_sync' || 'verify_failed' =>
        l10n.paywallPurchaseTimeout,
      _ => l10n.paywallPurchaseFailed,
    };
  }

  String _authPurchaseError(AppLocalizations l10n, AuthFailure error) {
    if (error.code == 'unavailable') {
      return l10n.paywallStoreUnavailable;
    }
    if (error.code == 'purchase_invalid') {
      return l10n.paywallRestorePurchasesHint;
    }
    if (error.code == 'purchase_linked_elsewhere') {
      return l10n.paywallPurchaseLinkedElsewhere;
    }
    return l10n.paywallPurchaseFailed;
  }

  bool _hasStorePrice(String? id) {
    return ref.read(storePricesProvider).value?[id] != null;
  }

  void _select(String id) {
    setState(() => _selectedProductId = id);
    if (!_hasStorePrice(id) && !ref.read(storePricesProvider).isLoading) {
      ref.invalidate(storePricesProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<AccountSession?>>(accountControllerProvider, (
      AsyncValue<AccountSession?>? previous,
      AsyncValue<AccountSession?> next,
    ) {
      final AccountSession? session = next.asData?.value;
      if (session != null) {
        unawaited(_maybeResumePurchaseAfterSignIn());
        unawaited(_maybeResumeActivateAfterSignIn());
        if (ref.read(paywallCheckoutActiveProvider) &&
            _purchasing &&
            _purchaseUnlocked(session)) {
          _finishPurchaseAndGoHome(context.l10n.paywallPurchaseSuccess);
        }
      }
    });
    return PopScope(
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          return;
        }
        ref.read(paywallCheckoutActiveProvider.notifier).deactivate();
        ref.read(pendingStorePurchaseProvider.notifier).clear();
        ref.read(pendingActivateAccessProvider.notifier).clear();
        ref.read(paywallAutoResumeGateProvider.notifier).reset();
      },
      child: _buildScaffold(context),
    );
  }

  bool _hasSubscriptions(AsyncValue<List<CatalogProduct>> catalog) {
    return catalog.maybeWhen(
      data: (List<CatalogProduct> products) =>
          catalogSubscriptions(products).isNotEmpty,
      orElse: () => false,
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final bool short = MediaQuery.sizeOf(context).height <= 700;
    final AsyncValue<List<CatalogProduct>> catalog = ref.watch(
      catalogProductsProvider,
    );
    final List<CatalogProduct>? products = catalog.asData?.value;
    final bool catalogReady =
        products != null && catalogHasPaywallOffers(products);
    final bool catalogLoading =
        !catalogReady && (_refreshingCatalog || catalog.isLoading);
    if (catalogReady) {
      _pickDefault(products);
    }
    final Map<String, ProductDetails>? prices = ref
        .watch(storePricesProvider)
        .value;
    final bool canBuy = catalogReady && prices?[_selectedProductId] != null;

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
                            onPressed: _canClose ? _leavePaywall : null,
                          );
                        },
                      ),
                    ],
                  ),
                  Expanded(
                    child: catalogReady
                        ? _PaywallOfferColumn(
                            products: products,
                            short: short,
                            selectedProductId: _selectedProductId,
                            onSelect: _select,
                          )
                        : catalogLoading
                        ? _PaywallOfferSkeleton(short: short)
                        : Center(
                            child: TextButton(
                              onPressed: () => unawaited(_refreshCatalog()),
                              child: Text(l10n.paywallCatalogRetry),
                            ),
                          ),
                  ),
                  if (catalogLoading || _hasSubscriptions(catalog)) ...<Widget>[
                    SizedBox(height: short ? 8 : 12),
                    Text(
                      l10n.paywallSubscriptionLegal,
                      maxLines: short ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: _jakarta(
                        12,
                        FontWeight.w400,
                        0,
                        palette.onSurfaceVariant.withValues(alpha: 0.85),
                        height: 1.35,
                      ),
                    ),
                    SizedBox(height: short ? 10 : 12),
                  ],
                  AnimatedBuilder(
                    animation: _closeGate,
                    builder: (BuildContext context, Widget? child) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          child!,
                          SizedBox(height: short ? 6 : 8),
                          _ActivateAccessFooter(
                            busy: _activating,
                            onActivate: () => unawaited(_onActivateAccess()),
                            onTerms: () =>
                                unawaited(_openLegal(_termsOfUseUrl)),
                            onPrivacy: () =>
                                unawaited(_openLegal(_privacyPolicyUrl)),
                          ),
                        ],
                      );
                    },
                    child: _PaywallContinueButton(
                      label: l10n.paywallContinue,
                      busy: _purchasing || _activating,
                      onPressed: canBuy
                          ? () => unawaited(_onContinue())
                          : null,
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

class _PaywallOfferColumn extends ConsumerWidget {
  const _PaywallOfferColumn({
    required this.products,
    required this.short,
    required this.selectedProductId,
    required this.onSelect,
  });

  final List<CatalogProduct> products;
  final bool short;
  final String? selectedProductId;
  final void Function(String id) onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final List<CatalogProduct> plans = catalogTrainingPlans(products);
    final List<CatalogProduct> subscriptions = catalogSubscriptions(products);
    final bool showPlans = plans.isNotEmpty;
    final bool showSubs = subscriptions.isNotEmpty;
    final CatalogProduct? beginner = catalogBeginnerPlan(products);
    final CatalogProduct? yearly = subscriptions
        .where((CatalogProduct p) => p.subscriptionPeriod == 'year')
        .firstOrNull;
    final Set<String> owned = ownedProgramIds(
      ref.watch(accountControllerProvider).value,
    );
    final Map<String, ProductDetails>? prices = ref
        .watch(storePricesProvider)
        .value;
    final String? upsell = storePriceDifference(
      plan: prices?[beginner?.id],
      subscription: prices?[yearly?.id],
    );
    return _FitOffers(
      children: <Widget>[
        if (showPlans) ...<Widget>[
          _PlansHeader(onceLabel: l10n.paywallOnce),
          const SizedBox(height: 10),
          _PlanRow(
            plans: plans,
            selectedId: selectedProductId,
            onSelect: onSelect,
          ),
        ],
        if (showPlans && showSubs) ...<Widget>[
          SizedBox(height: short ? 10 : 14),
          _PaywallOrDivider(label: l10n.paywallOrDivider),
        ],
        if (showSubs) ...<Widget>[
          SizedBox(height: short ? 10 : 14),
          _SubscriptionHeader(label: l10n.paywallSectionSubscription),
          const SizedBox(height: 8),
          _SubscriptionRow(
            subscriptions: subscriptions,
            selectedId: selectedProductId,
            onSelect: onSelect,
          ),
          if (beginner != null &&
              yearly != null &&
              !owned.contains(beginner.id))
            _YearlyUpsell(
              difference: upsell,
              visible: upsell != null && selectedProductId == yearly.id,
              onTap: () => onSelect(beginner.id),
            ),
        ],
      ],
    );
  }
}

/// The page does not scroll. On a short phone the offers shrink to fit.
class _FitOffers extends StatelessWidget {
  const _FitOffers({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: constraints.maxWidth,
              child: Column(mainAxisSize: MainAxisSize.min, children: children),
            ),
          ),
        );
      },
    );
  }
}

/// Keeps its space while hidden, so the offers do not move when it appears.
class _YearlyUpsell extends StatelessWidget {
  const _YearlyUpsell({
    required this.difference,
    required this.visible,
    this.onTap,
  });

  final String? difference;
  final bool visible;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: visible,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: _paywallCardShape,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
          child: SizedBox(
            width: double.infinity,
            child: Text(
              // Without a difference the text is hidden and only holds space.
              context.l10n.paywallYearlyUpsell(difference ?? '00,00'),
              textAlign: TextAlign.center,
              style: _jakarta(
                12.5,
                FontWeight.w600,
                0,
                AppPalette.of(context).onSurface,
                height: 1.35,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stands in for the offers while the catalog loads, in the same layout.
class _PaywallOfferSkeleton extends StatelessWidget {
  const _PaywallOfferSkeleton({required this.short});

  final bool short;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final bool narrow = MediaQuery.sizeOf(context).width < 380;
    return _FitOffers(
      children: <Widget>[
        _PlansHeader(onceLabel: l10n.paywallOnce),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            for (var i = 0; i < 3; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: AspectRatio(
                  aspectRatio: _planAspectRatio(short),
                  child: _SelectableSurface(
                    selected: false,
                    fill: palette.surfaceLow,
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: _SkeletonPulse(
                        child: Column(
                          children: <Widget>[
                            _SkeletonBar(height: 18),
                            SizedBox(height: 14),
                            _SkeletonBar(height: 8),
                            SizedBox(height: 8),
                            _SkeletonBar(height: 8),
                            Spacer(),
                            _SkeletonBar(height: 22),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: short ? 10 : 14),
        _PaywallOrDivider(label: l10n.paywallOrDivider),
        SizedBox(height: short ? 10 : 14),
        _SubscriptionHeader(label: l10n.paywallSectionSubscription),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            for (var i = 0; i < 2; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: narrow ? 52 : 60,
                  child: _SelectableSurface(
                    selected: false,
                    fill: palette.surfaceLow,
                    child: const Padding(
                      padding: EdgeInsets.all(14),
                      child: _SkeletonPulse(
                        child: Row(
                          children: <Widget>[
                            Expanded(child: _SkeletonBar(height: 16)),
                            SizedBox(width: 16),
                            Expanded(child: _SkeletonBar(height: 20)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const _YearlyUpsell(difference: null, visible: false),
      ],
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({required this.height, this.width = double.infinity});

  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).surfaceBright,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}

class _SkeletonPulse extends StatefulWidget {
  const _SkeletonPulse({required this.child});

  final Widget child;

  @override
  State<_SkeletonPulse> createState() => _SkeletonPulseState();
}

class _SkeletonPulseState extends State<_SkeletonPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
    value: 1,
    lowerBound: 0.35,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating) {
      unawaited(_controller.repeat(reverse: true));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _controller, child: widget.child);
  }
}

double _planAspectRatio(bool short) => short ? 0.72 : 0.62;

/// Preselected plan: Začiatočník, or the first plan the user does not own.
CatalogProduct? _defaultPlan(List<CatalogProduct> products, Set<String> owned) {
  final List<CatalogProduct> available = catalogPaywallPlans(products, owned);
  return catalogBeginnerPlan(available) ??
      available.firstOrNull ??
      catalogTrainingPlans(products).firstOrNull;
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
            style: _oswald(16, FontWeight.w700, 0.06, palette.gold, height: 1.2),
          ),
        ),
        const SizedBox(width: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: palette.surfaceLow,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: palette.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            child: Text(
              onceLabel.toUpperCase(),
              style: _jakarta(11, FontWeight.w700, 0.06, palette.onSurface),
            ),
          ),
        ),
      ],
    );
  }
}

class _PaywallOrDivider extends StatelessWidget {
  const _PaywallOrDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final Color line = palette.outlineVariant.withValues(alpha: 0.85);
    return Row(
      children: <Widget>[
        Expanded(child: Container(height: 2, color: line)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.surfaceLow,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: palette.outlineVariant, width: 2),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: Text(
                label.toUpperCase(),
                style: _oswald(12, FontWeight.w700, 0.12, palette.gold),
              ),
            ),
          ),
        ),
        Expanded(child: Container(height: 2, color: line)),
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
        style: _oswald(
          16,
          FontWeight.w700,
          0.06,
          AppPalette.of(context).onSurface,
          height: 1.2,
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
          if (i > 0) const SizedBox(width: 10),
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

class _PlanCard extends ConsumerWidget {
  const _PlanCard({
    required this.product,
    required this.selected,
    required this.onTap,
  });

  final CatalogProduct product;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = AppPalette.of(context);
    final _OfferPrice price = _OfferPrice.watch(ref, product);
    final bool short = MediaQuery.sizeOf(context).height <= 700;
    final bool narrow = MediaQuery.sizeOf(context).width < 380;
    final AppLocalizations l10n = context.l10n;
    final String detail = catalogPaywallPeriodSuffix(l10n, product);
    final String description = catalogPaywallPlanDescription(l10n, product);
    return AspectRatio(
      aspectRatio: _planAspectRatio(short),
      child: _SelectableSurface(
        selected: selected,
        glow: selected,
        fill: palette.surfaceLow,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: narrow ? 6 : 12,
            vertical: short ? 10 : 12,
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
                  narrow ? 15 : 18,
                  FontWeight.w700,
                  0.04,
                  selected ? palette.gold : palette.onSurface,
                ),
              ),
              SizedBox(height: short ? 6 : 8),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Text(
                    description,
                    textAlign: TextAlign.center,
                    maxLines: short ? 4 : 5,
                    overflow: TextOverflow.ellipsis,
                    style: _jakarta(
                      narrow ? 11 : 12.5,
                      FontWeight.w500,
                      0,
                      palette.onSurface.withValues(alpha: 0.88),
                      height: 1.35,
                    ),
                  ),
                ),
              ),
              SizedBox(height: short ? 8 : 12),
              _PriceText(price: price, size: narrow ? 22 : 26),
              const SizedBox(height: 4),
              Text(
                price.unavailable ? '' : detail,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _jakarta(
                  narrow ? 10 : 11,
                  FontWeight.w600,
                  0,
                  palette.onSurfaceVariant.withValues(alpha: 0.9),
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
            if (i > 0) const SizedBox(width: 10),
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

class _SubscriptionCard extends ConsumerWidget {
  const _SubscriptionCard({
    required this.product,
    required this.selected,
    required this.onTap,
  });

  final CatalogProduct product;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette palette = AppPalette.of(context);
    final _OfferPrice price = _OfferPrice.watch(ref, product);
    final AppLocalizations l10n = context.l10n;
    final String detail = catalogPaywallPeriodSuffix(l10n, product);
    final List<String> titleLines = _subscriptionTitleLines(l10n, product);
    final bool narrow = MediaQuery.sizeOf(context).width < 380;
    return _SelectableSurface(
      selected: selected,
      fill: palette.surfaceLow,
      idleBorder: palette.outlineVariant.withValues(alpha: 0.75),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: narrow ? 10 : 14,
          vertical: narrow ? 10 : 12,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (final String line in titleLines)
                    Text(
                      line,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _oswald(
                        narrow ? 13 : 15,
                        FontWeight.w700,
                        0.02,
                        palette.onSurface,
                        height: 1.1,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                _PriceText(price: price, size: narrow ? 18 : 22),
                if (detail.isNotEmpty)
                  Text(
                    price.unavailable ? '' : detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _jakarta(
                      11,
                      FontWeight.w600,
                      0,
                      palette.onSurfaceVariant.withValues(alpha: 0.9),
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

/// Store price of one offer. The catalog price is never a substitute.
class _OfferPrice {
  const _OfferPrice({required this.label, required this.unavailable});

  factory _OfferPrice.watch(WidgetRef ref, CatalogProduct product) {
    final AsyncValue<Map<String, ProductDetails>> prices = ref.watch(
      storePricesProvider,
    );
    final String? label = prices.value?[product.id]?.price;
    return _OfferPrice(
      label: label,
      unavailable: label == null && !prices.isLoading,
    );
  }

  final String? label;
  final bool unavailable;
}

class _PriceText extends StatelessWidget {
  const _PriceText({required this.price, required this.size});

  final _OfferPrice price;
  final double size;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    // The height is fixed so the card keeps its layout without a price.
    // A long store price shrinks; it must never lose digits.
    if (price.label == null && !price.unavailable) {
      return SizedBox(
        height: size,
        child: Center(
          widthFactor: 1,
          child: _SkeletonPulse(
            child: _SkeletonBar(width: size * 2.4, height: size * 0.8),
          ),
        ),
      );
    }
    return SizedBox(
      height: size,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: price.unavailable
            ? Text(
                context.l10n.paywallPriceUnavailable,
                maxLines: 1,
                style: _jakarta(
                  12,
                  FontWeight.w600,
                  0,
                  palette.onSurfaceVariant,
                ),
              )
            : Text(
                price.label ?? '',
                maxLines: 1,
                style: _oswald(
                  size,
                  FontWeight.w700,
                  0,
                  palette.onSurface,
                  height: 1,
                  tabular: true,
                ),
              ),
      ),
    );
  }
}

/// [selected] draws the amber border, [glow] the light behind the card.
/// Only a selected plan glows, a subscription never does.
class _SelectableSurface extends StatelessWidget {
  const _SelectableSurface({
    required this.selected,
    required this.fill,
    required this.child,
    this.onTap,
    this.idleBorder,
    this.glow = false,
  });

  final bool selected;
  final bool glow;
  final Color fill;
  final Color? idleBorder;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _paywallCardShape,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.canvas.withValues(alpha: 0.55),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          if (glow)
            BoxShadow(
              color: palette.amber.withValues(alpha: 0.22),
              blurRadius: 16,
            ),
        ],
      ),
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: _paywallCardShape,
          side: BorderSide(
            color: selected
                ? palette.amber
                : (idleBorder ?? palette.outlineVariant.withValues(alpha: 0.75)),
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: child),
      ),
    );
  }
}

class _PaywallContinueButton extends StatelessWidget {
  const _PaywallContinueButton({
    required this.label,
    required this.onPressed,
    required this.busy,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    final Color foreground = palette.brightness == Brightness.dark
        ? palette.canvas
        : palette.onAmber;
    final bool enabled = !busy && onPressed != null;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _paywallCardShape,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: palette.amber.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: palette.amber,
          foregroundColor: foreground,
          disabledBackgroundColor: palette.surfaceBright,
          disabledForegroundColor: palette.onSurfaceVariant,
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          elevation: 0,
          shape: const RoundedRectangleBorder(borderRadius: _paywallCardShape),
          textStyle: _oswald(20, FontWeight.w700, 0.06, foreground),
        ),
        child: busy
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foreground,
                ),
              )
            : Text(label.toUpperCase()),
      ),
    );
  }
}

List<String> _subscriptionTitleLines(
  AppLocalizations l10n,
  CatalogProduct product,
) {
  final String title = catalogPaywallProductTitle(l10n, product);
  final List<String> parts = title.split(RegExp(r'\s+'));
  if (parts.length < 2) {
    return <String>[title.toUpperCase()];
  }
  return <String>[
    parts.first.toUpperCase(),
    parts.sublist(1).join(' ').toUpperCase(),
  ];
}

class _ActivateAccessFooter extends StatelessWidget {
  const _ActivateAccessFooter({
    required this.busy,
    required this.onActivate,
    required this.onTerms,
    required this.onPrivacy,
  });

  final bool busy;
  final VoidCallback onActivate;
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
        Text(
          l10n.paywallActivateAccessSubtitle,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: _jakarta(
            11,
            FontWeight.w400,
            0,
            palette.onSurfaceVariant.withValues(alpha: 0.9),
            height: 1.35,
          ),
        ),
        const SizedBox(height: 4),
        TextButton(
          style: action,
          onPressed: busy ? null : onActivate,
          child: Text(
            l10n.paywallActivateAccess.toUpperCase(),
            maxLines: 2,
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
