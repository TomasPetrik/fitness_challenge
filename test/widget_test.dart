import 'package:fitness_challenge/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the app shell', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: FitnessChallengeApp()));
    await tester.pumpAndSettle();

    expect(find.text('Fitness Challenge'), findsOneWidget);
  });
}
