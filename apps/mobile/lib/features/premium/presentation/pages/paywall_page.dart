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
import 'package:fitness_challenge/features/backend/backend_providers.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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

/// Premium / paywall. Purchases are wired in a later phase; catalog comes from the API.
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          ref.read(catalogProductsProvider.notifier).refreshForStorefront(),
        );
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

  void _select(String id) {
    setState(() => _selectedProductId = id);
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
    final bool catalogUnavailable = catalog.hasError ||
        (products != null && !catalogHasPaywallOffers(products));
    final bool catalogLoading = catalog.isLoading && products == null;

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
                            onPickDefault: _pickDefault,
                          )
                        : catalogUnavailable
                        ? Center(
                            child: TextButton(
                              onPressed: () =>
                                  ref
                                      .read(catalogProductsProvider.notifier)
                                      .refreshForStorefront(),
                              child: Text(l10n.paywallCatalogRetry),
                            ),
                          )
                        : catalogLoading
                        ? const Center(child: CircularProgressIndicator())
                        : const SizedBox.shrink(),
                  ),
                  if (products != null && _hasSubscriptions(catalog)) ...<Widget>[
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
                      busy: _purchasing || _activating || catalogLoading,
                      onPressed: catalogReady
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

class _PaywallOfferColumn extends StatelessWidget {
  const _PaywallOfferColumn({
    required this.products,
    required this.short,
    required this.selectedProductId,
    required this.onSelect,
    required this.onPickDefault,
  });

  final List<CatalogProduct> products;
  final bool short;
  final String? selectedProductId;
  final void Function(String id) onSelect;
  final void Function(List<CatalogProduct> products) onPickDefault;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    onPickDefault(products);
    final List<CatalogProduct> plans = catalogTrainingPlans(products);
    final List<CatalogProduct> subscriptions = catalogSubscriptions(products);
    final bool showPlans = plans.isNotEmpty;
    final bool showSubs = subscriptions.isNotEmpty;
    return Column(
      children: <Widget>[
        const Spacer(),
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
        ],
      ],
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
        elevated: true,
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
              Text(
                product.priceLabel,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _oswald(
                  narrow ? 22 : 26,
                  FontWeight.w700,
                  0,
                  palette.onSurface,
                  height: 1,
                  tabular: true,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                detail,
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
    final List<String> titleLines = _subscriptionTitleLines(l10n, product);
    final bool narrow = MediaQuery.sizeOf(context).width < 380;
    return _SelectableSurface(
      selected: selected,
      elevated: true,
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
                Text(
                  product.priceLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _oswald(
                    narrow ? 18 : 22,
                    FontWeight.w700,
                    0,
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

class _SelectableSurface extends StatelessWidget {
  const _SelectableSurface({
    required this.selected,
    required this.fill,
    required this.onTap,
    required this.child,
    this.idleBorder,
    this.elevated = false,
  });

  final bool selected;
  final bool elevated;
  final Color fill;
  final Color? idleBorder;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _paywallCardShape,
        boxShadow: elevated
            ? <BoxShadow>[
                BoxShadow(
                  color: palette.canvas.withValues(alpha: 0.55),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
                if (selected)
                  BoxShadow(
                    color: palette.amber.withValues(alpha: 0.22),
                    blurRadius: 16,
                  ),
              ]
            : (selected
                  ? <BoxShadow>[
                      BoxShadow(
                        color: palette.amber.withValues(alpha: 0.28),
                        blurRadius: 16,
                      ),
                    ]
                  : null),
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
