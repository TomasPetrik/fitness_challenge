import 'package:fitness_challenge/features/premium/presentation/widgets/premium_strap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('premium strap reads PREMIUM', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: PremiumStrap())),
    );

    expect(find.text('PREMIUM'), findsOneWidget);
  });
}
