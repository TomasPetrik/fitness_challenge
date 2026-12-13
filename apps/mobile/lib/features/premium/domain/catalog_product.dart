class CatalogProduct {
  const CatalogProduct({
    required this.id,
    required this.name,
    required this.productKind,
    required this.priceLabel,
    required this.includesPremium,
    this.description,
    this.subtitle,
    this.points = const <String>[],
    this.priceSuffix,
    this.subscriptionPeriod,
    this.upgradeRequiresProductId,
    this.googleProductId,
    this.appleProductId,
    this.featured = false,
  });

  final String id;
  final String name;
  final String productKind;
  final String priceLabel;
  final bool includesPremium;
  final String? description;
  final String? subtitle;
  final List<String> points;
  final String? priceSuffix;
  final String? subscriptionPeriod;
  final String? upgradeRequiresProductId;
  final String? googleProductId;
  final String? appleProductId;
  final bool featured;

  String? storeProductId({required bool android}) {
    final String? id = android ? googleProductId : appleProductId;
    if (id == null || id.isEmpty) {
      return null;
    }
    return id;
  }

  static const String kindPlan = 'plan';
  static const String kindUpgrade = 'upgrade';
  static const String kindSubscription = 'subscription';

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'product_kind': productKind,
      'price': priceLabel.replaceFirst(RegExp(r'^€'), ''),
      'includes_premium': includesPremium,
      if (description != null) 'description': description,
      if (subtitle != null) 'subtitle': subtitle,
      if (points.isNotEmpty) 'points': points,
      if (priceSuffix != null) 'price_suffix': priceSuffix,
      if (subscriptionPeriod != null) 'subscription_period': subscriptionPeriod,
      if (upgradeRequiresProductId != null)
        'upgrade_requires_product_id': upgradeRequiresProductId,
      if (googleProductId != null) 'google_product_id': googleProductId,
      if (appleProductId != null) 'apple_product_id': appleProductId,
      'featured': featured,
    };
  }

  factory CatalogProduct.fromJson(Map<String, Object?> json) {
    final Object? pointsRaw = json['points'];
    final List<String> points = <String>[];
    if (pointsRaw is List) {
      for (final Object? item in pointsRaw) {
        if (item is String && item.isNotEmpty) {
          points.add(item);
        }
      }
    }
    final String price = json['price'] is String ? json['price']! as String : '';
    final int? minor = json['price_minor'] is int ? json['price_minor'] as int : null;
    final String priceLabel = price.isNotEmpty
        ? (price.startsWith('€') ? price : '€$price')
        : (minor != null ? _formatMinor(minor) : '');
    return CatalogProduct(
      id: json['id'] is String ? json['id']! as String : '',
      name: json['name'] is String ? json['name']! as String : '',
      productKind: json['product_kind'] is String
          ? json['product_kind']! as String
          : kindPlan,
      priceLabel: priceLabel,
      includesPremium: json['includes_premium'] == true,
      description: json['description'] is String
          ? json['description']! as String
          : null,
      subtitle: json['subtitle'] is String ? json['subtitle']! as String : null,
      points: points,
      priceSuffix: json['price_suffix'] is String
          ? json['price_suffix']! as String
          : null,
      subscriptionPeriod: json['subscription_period'] is String
          ? json['subscription_period']! as String
          : null,
      upgradeRequiresProductId:
          json['upgrade_requires_product_id'] is String
          ? json['upgrade_requires_product_id']! as String
          : null,
      googleProductId: json['google_product_id'] is String
          ? json['google_product_id']! as String
          : null,
      appleProductId: json['apple_product_id'] is String
          ? json['apple_product_id']! as String
          : null,
      featured: json['featured'] == true,
    );
  }

  static String _formatMinor(int minor) {
    final String whole = (minor ~/ 100).toString();
    final String frac = (minor % 100).toString().padLeft(2, '0');
    return '€$whole.$frac';
  }

  String get periodLabel {
    if (priceSuffix != null && priceSuffix!.isNotEmpty) {
      return priceSuffix!;
    }
    return switch (subscriptionPeriod) {
      'month' => '/ month',
      'year' => '/ year',
      _ => '',
    };
  }
}