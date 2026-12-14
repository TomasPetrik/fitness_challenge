import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/premium/active_program_provider.dart';
import 'package:fitness_challenge/features/premium/data/active_program_store.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_product.dart';
import 'package:fitness_challenge/features/premium/presentation/pages/my_plans_page.dart';
import 'package:fitness_challenge/features/premium/premium_providers.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

final List<CatalogProduct> _catalogPlans = <CatalogProduct>[
  const CatalogProduct(
    id: 'gold',
    name: 'Fitness Challenge Gold',
    productKind: CatalogProduct.kindPlan,
    priceLabel: '€49.00',
    includesPremium: true,
    subtitle: '12 weeks',
  ),
  const CatalogProduct(
    id: 'silver',
    name: 'Silver',
    productKind: CatalogProduct.kindPlan,
    priceLabel: '€29.00',
    includesPremium: false,
  ),
];

class _FakeCatalog extends CatalogProductsController {
  @override
  Future<List<CatalogProduct>> build() async => _catalogPlans;
}

class _FakeAccount extends AccountController {
  _FakeAccount(this._session);

  final AccountSession? _session;

  @override
  Future<AccountSession?> build() async => _session;

  @override
  Future<void> refresh({bool force = false}) async {
    state = AsyncData<AccountSession?>(_session);
  }
}

class _MemoryActiveStore extends ActiveProgramStore {
  _MemoryActiveStore() : super(() async => throw UnimplementedError());

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String? productId) async {
    value = productId;
  }
}

Widget _host({
  required Widget child,
  AccountSession? session,
  _MemoryActiveStore? store,
}) {
  final _MemoryActiveStore memoryStore = store ?? _MemoryActiveStore();
  return ProviderScope(
    overrides: [
      catalogProductsProvider.overrideWith(_FakeCatalog.new),
      accountControllerProvider.overrideWith(
        () => _FakeAccount(session),
      ),
      activeProgramStoreProvider.overrideWithValue(memoryStore),
    ],
    child: MaterialApp.router(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.dark,
      routerConfig: GoRouter(
        routes: <RouteBase>[
          GoRoute(path: '/', builder: (_, __) => child),
          GoRoute(
            path: '/settings/programs/:id',
            builder: (_, GoRouterState state) => Scaffold(
              body: Text('plan ${state.pathParameters['id']}'),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets('lists plan products from catalog', (WidgetTester tester) async {
    await tester.pumpWidget(_host(child: const MyPlansPage()));
    await tester.pumpAndSettle();

    expect(find.text('FITNESS CHALLENGE GOLD'), findsOneWidget);
    expect(find.text('SILVER'), findsOneWidget);
    expect(find.text('Get plan'), findsNWidgets(2));
  });

  testWidgets('owned plan shows open plan only', (WidgetTester tester) async {
    const AccountSession session = AccountSession(
      email: 'a@b.c',
      premium: true,
      programs: <PurchasedProgram>[
        PurchasedProgram(id: 'gold', name: 'Fitness Challenge Gold'),
      ],
    );
    await tester.pumpWidget(
      _host(session: session, child: const MyPlansPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Get plan'), findsOneWidget);
    expect(find.text('Open plan'), findsOneWidget);
    expect(find.text('Activate'), findsNothing);
  });

  testWidgets('open plan saves active program id', (WidgetTester tester) async {
    final _MemoryActiveStore store = _MemoryActiveStore();
    const AccountSession session = AccountSession(
      email: 'a@b.c',
      premium: true,
      programs: <PurchasedProgram>[
        PurchasedProgram(id: 'gold', name: 'Fitness Challenge Gold'),
      ],
    );
    await tester.pumpWidget(
      _host(session: session, store: store, child: const MyPlansPage()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open plan'));
    await tester.pump();

    expect(store.value, 'gold');
    expect(find.text('Active'), findsOneWidget);
  });
}