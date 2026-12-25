import 'package:fitness_challenge/features/premium/domain/store_price.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

ProductDetails _price(
  String price,
  double rawPrice, {
  String code = 'EUR',
  String symbol = '€',
}) {
  return ProductDetails(
    id: price,
    title: '',
    description: '',
    price: price,
    rawPrice: rawPrice,
    currencyCode: code,
    currencySymbol: symbol,
  );
}

void main() {
  test('difference is written like the store writes its prices', () {
    String? diff(ProductDetails plan, ProductDetails year) {
      return storePriceDifference(plan: plan, subscription: year);
    }

    expect(diff(_price('44,00 €', 44), _price('39,99 €', 39.99)), '4,01 €');
    expect(diff(_price('€44.00', 44), _price('€39.99', 39.99)), '€4.01');
    expect(
      diff(
        _price('1 299,00 Kč', 1299, code: 'CZK', symbol: 'Kč'),
        _price('999,00 Kč', 999, code: 'CZK', symbol: 'Kč'),
      ),
      '300,00 Kč',
    );
    expect(
      diff(
        _price('Rp 1.299.000', 1299000, code: 'IDR', symbol: 'Rp'),
        _price('Rp 99.000', 99000, code: 'IDR', symbol: 'Rp'),
      ),
      'Rp 1.200.000',
    );
    expect(
      diff(
        _price('¥6,000', 6000, code: 'JPY', symbol: '¥'),
        _price('¥5,400', 5400, code: 'JPY', symbol: '¥'),
      ),
      '¥600',
    );
    expect(
      diff(
        _price('٤٤٫٠٠ ر.س', 44, code: 'SAR', symbol: 'ر.س'),
        _price('٣٩٫٩٩ ر.س', 39.99, code: 'SAR', symbol: 'ر.س'),
      ),
      '٤٫٠١ ر.س',
    );
  });

  test('a whole plan price does not round the difference', () {
    expect(
      storePriceDifference(
        plan: _price(r'$49', 49, code: 'USD', symbol: r'$'),
        subscription: _price(r'$39.99', 39.99, code: 'USD', symbol: r'$'),
      ),
      r'$9.01',
    );
  });

  test('an unreadable store text still shows the right amount', () {
    expect(
      storePriceDifference(
        plan: _price('?', 44),
        subscription: _price('?', 39.99),
      ),
      '€4.01',
    );
  });

  test('zero or negative difference is hidden', () {
    final ProductDetails year = _price('39,99 €', 39.99);
    expect(
      storePriceDifference(plan: _price('39,99 €', 39.99), subscription: year),
      isNull,
    );
    expect(
      storePriceDifference(plan: _price('29,00 €', 29), subscription: year),
      isNull,
    );
  });

  test('different currencies are not subtracted', () {
    expect(
      storePriceDifference(
        plan: _price(r'$44.00', 44, code: 'USD', symbol: r'$'),
        subscription: _price('39,99 €', 39.99),
      ),
      isNull,
    );
  });

  test('a missing price hides the difference', () {
    final ProductDetails price = _price('44,00 €', 44);
    expect(storePriceDifference(plan: null, subscription: price), isNull);
    expect(storePriceDifference(plan: price, subscription: null), isNull);
  });
}
