import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/active_program_provider.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_filters.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Full training-plan catalog with activate (owned) or paywall CTA (postup §4.7).
class MyPlansPage extends ConsumerStatefulWidget {
  const MyPlansPage({super.key});

  @override
  ConsumerState<MyPlansPage> createState() => _MyPlansPageState();
}

class _MyPlansPageState extends ConsumerState<MyPlansPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(accountControllerProvider.notifier).refresh());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    final AsyncValue<List<CatalogProduct>> catalog = ref.watch(
      catalogProductsProvider,
    );
    final AccountSession? session = ref
        .watch(accountControllerProvider)
        .asData
        ?.value;
    final Set<String> owned = ownedProgramIds(session);
    final String? activeId = ref.watch(activeProgramIdProvider).asData?.value;

    ref.listen<AsyncValue<AccountSession?>>(accountControllerProvider, (
      _,
      AsyncValue<AccountSession?> next,
    ) {
      final Set<String> ids = ownedProgramIds(next.asData?.value);
      final String? active = ref.read(activeProgramIdProvider).asData?.value;
      if (active != null && !ids.contains(active)) {
        unawaited(
          ref.read(activeProgramIdProvider.notifier).clearActive(),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myPrograms)),
      body: catalog.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(catalogProductsProvider),
            child: Text(l10n.paywallCatalogRetry),
          ),
        ),
        data: (List<CatalogProduct> products) {
          final List<CatalogProduct> plans = catalogTrainingPlans(products);
          if (plans.isEmpty) {
            return Center(child: Text(l10n.noPrograms));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: plans.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (BuildContext context, int index) {
              final CatalogProduct plan = plans[index];
              final bool isOwned = owned.contains(plan.id);
              final bool isActive = isOwned && activeId == plan.id;
              return _PlanRow(
                plan: plan,
                palette: palette,
                isOwned: isOwned,
                isActive: isActive,
                onActivate: () => _activate(plan.id, session),
                onOpen: () => _openPlan(plan.id),
                onGet: _openPaywall,
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _activate(String productId, AccountSession? session) async {
    final AppLocalizations l10n = context.l10n;
    if (session == null) {
      unawaited(context.push('/welcome/email'));
      return;
    }
    await ref.read(activeProgramIdProvider.notifier).setActive(productId);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.myPlansActivated)),
    );
  }

  void _openPlan(String productId) {
    unawaited(
      context.push('/settings/programs/${Uri.encodeComponent(productId)}'),
    );
  }

  void _openPaywall() {
    prefetchCatalogProducts(ref.read(catalogProductsProvider.future));
    unawaited(context.push('/paywall'));
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({
    required this.plan,
    required this.palette,
    required this.isOwned,
    required this.isActive,
    required this.onActivate,
    required this.onOpen,
    required this.onGet,
  });

  final CatalogProduct plan;
  final AppPalette palette;
  final bool isOwned;
  final bool isActive;
  final VoidCallback onActivate;
  final VoidCallback onOpen;
  final VoidCallback onGet;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String subtitle = plan.subtitle ?? '';
    final String period = plan.priceSuffix ?? plan.periodLabel;
    return Material(
      color: palette.surfaceLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isActive ? palette.amber : palette.outlineVariant,
          width: isActive ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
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
                      Text(
                        plan.name.toUpperCase(),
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
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (period.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          period,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!isOwned)
                  Text(
                    plan.priceLabel,
                    style: TextStyle(
                      fontFamily: AppFonts.display,
                      fontSize: 22,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      color: palette.onSurface,
                    ),
                  ),
                if (isActive)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Chip(
                      label: Text(l10n.myPlansActive),
                      backgroundColor: palette.amber.withValues(alpha: 0.2),
                      side: BorderSide(color: palette.amber),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: <Widget>[
                if (isOwned) ...<Widget>[
                  if (!isActive)
                    FilledButton(
                      onPressed: onActivate,
                      child: Text(l10n.myPlansActivate),
                    ),
                  TextButton(onPressed: onOpen, child: Text(l10n.myPlansOpenPlan)),
                ] else
                  FilledButton(
                    onPressed: onGet,
                    child: Text(l10n.myPlansGetPlan),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}