import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_paywall_copy.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const CatalogProduct beginner = CatalogProduct(
    id: 'b',
    name: 'ZAČIATOČNÍK',
    productKind: CatalogProduct.kindPlan,
    priceLabel: '€29.00',
    includesPremium: true,
  );
  const CatalogProduct subMonth = CatalogProduct(
    id: 'm',
    name: 'PREMIUM MESAČNE',
    productKind: CatalogProduct.kindSubscription,
    priceLabel: '€7.99',
    includesPremium: true,
    subscriptionPeriod: 'month',
    priceSuffix: '/ mesiac',
  );

  testWidgets('english paywall copy ignores slovak catalog fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (BuildContext context) {
            final AppLocalizations l10n = context.l10n;
            expect(catalogPaywallProductTitle(l10n, beginner), 'Beginner');
            expect(
              localizedOwnedProgramTitle(
                l10n,
                const PurchasedProgram(
                  id: kBeginnerProgramId,
                  name: 'ZAČIATOČNÍK',
                ),
              ),
              'Beginner',
            );
            expect(
              localizedOwnedProgramTitle(
                l10n,
                const PurchasedProgram(
                  id: kAdvancedProgramId,
                  name: 'POKROČILÝ',
                ),
              ),
              'Advanced',
            );
            expect(
              localizedOwnedProgramTitle(
                l10n,
                const PurchasedProgram(
                  id: kProfessionalProgramId,
                  name: 'PROFESSIONAL',
                ),
              ),
              'Pro',
            );
            expect(
              catalogPaywallProductTitle(l10n, subMonth),
              'Premium monthly',
            );
            expect(catalogPaywallPeriodSuffix(l10n, beginner), '/ one-time');
            expect(catalogPaywallPeriodSuffix(l10n, subMonth), '/ month');
            expect(catalogPaywallPlanDescription(l10n, beginner), isNotEmpty);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });

  testWidgets('slovak paywall copy', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('sk'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (BuildContext context) {
            final AppLocalizations l10n = context.l10n;
            expect(catalogPaywallProductTitle(l10n, beginner), 'Začiatočník');
            expect(
              catalogPaywallProductTitle(l10n, subMonth),
              'Premium mesačne',
            );
            expect(catalogPaywallPeriodSuffix(l10n, beginner), '/ jednorazovo');
            expect(catalogPaywallPeriodSuffix(l10n, subMonth), '/ mesiac');
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });
}
