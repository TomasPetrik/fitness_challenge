import 'dart:math' as math;

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:intl/intl.dart';

/// How much more [plan] costs than [subscription], written the way the store
/// writes its prices. Null when there is nothing to offer: a price is missing,
/// the currencies differ, or the plan is not more expensive.
String? storePriceDifference({
  required ProductDetails? plan,
  required ProductDetails? subscription,
}) {
  if (plan == null ||
      subscription == null ||
      plan.currencyCode != subscription.currencyCode) {
    return null;
  }
  // Prices are doubles: 44.00 - 39.99 is 4.0099999…
  final double difference =
      ((plan.rawPrice - subscription.rawPrice) * 1000).round() / 1000;
  if (difference <= 0) {
    return null;
  }
  for (final ProductDetails sample in <ProductDetails>[plan, subscription]) {
    final String? label = _formatLike(sample, difference);
    if (label != null) {
      return label;
    }
  }
  return NumberFormat.currency(
    name: plan.currencyCode,
    symbol: plan.currencySymbol.isEmpty
        ? plan.currencyCode
        : plan.currencySymbol,
  ).format(difference);
}

final RegExp _number = RegExp(
  "[0-9٠-٩۰-۹](?:[0-9٠-٩۰-۹.,٫٬'’\\s]*[0-9٠-٩۰-۹])?",
);
final RegExp _separator = RegExp('[^0-9٠-٩۰-۹]');

/// Puts [amount] in place of the number in the price of [sample], so symbol,
/// spacing, separators and digits stay as the store has them. Null when the
/// store text cannot be matched to its raw price or cannot hold the amount.
String? _formatLike(ProductDetails sample, double amount) {
  final RegExpMatch? match = _number.firstMatch(sample.price);
  if (match == null) {
    return null;
  }
  final String number = match.group(0)!;
  final int zero = _zeroOf(number.codeUnitAt(0));
  final String digits = String.fromCharCodes(
    number
        .replaceAll(_separator, '')
        .codeUnits
        .map((int unit) => unit - zero + 0x30),
  );
  final int? units = int.tryParse(digits);
  if (units == null) {
    return null;
  }

  // The last separator is a decimal point only if the raw price agrees.
  final int last = number.lastIndexOf(_separator);
  int? decimals;
  for (final int candidate in <int>[
    if (last >= 0) number.length - last - 1,
    0,
  ]) {
    final double value = units / math.pow(10, candidate);
    if ((value - sample.rawPrice).abs() < 0.0005) {
      decimals = candidate;
      break;
    }
  }
  if (decimals == null) {
    return null;
  }
  final String fixed = amount.toStringAsFixed(decimals);
  if ((double.parse(fixed) - amount).abs() >= 0.0005) {
    return null;
  }

  final List<String> parts = fixed.split('.');
  final String whole = decimals > 0 ? number.substring(0, last) : number;
  final String group = _separator.firstMatch(whole)?.group(0) ?? '';
  final StringBuffer out = StringBuffer();
  for (var i = 0; i < parts.first.length; i++) {
    if (i > 0 && (parts.first.length - i) % 3 == 0) {
      out.write(group);
    }
    out.writeCharCode(parts.first.codeUnitAt(i) - 0x30 + zero);
  }
  if (decimals > 0) {
    out.write(number[last]);
    for (final int unit in parts.last.codeUnits) {
      out.writeCharCode(unit - 0x30 + zero);
    }
  }
  return sample.price.replaceRange(match.start, match.end, out.toString());
}

int _zeroOf(int digit) {
  if (digit >= 0x06F0) {
    return 0x06F0;
  }
  return digit >= 0x0660 ? 0x0660 : 0x30;
}
