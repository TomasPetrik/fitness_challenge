import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/history_providers.dart';
import 'package:fitness_challenge/features/history/presentation/pages/training_history_page.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../golden/golden_test_data.dart';

void main() {
  testWidgets('an empty history has its text in the middle of the screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 59, bottom: 34);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          trainingHistoryRepositoryProvider.overrideWithValue(
            MemoryTrainingHistoryRepository(const <SavedTraining>[]),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const TrainingHistoryPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final AppLocalizations l10n = tester
        .element(find.byType(TrainingHistoryPage))
        .l10n;
    expect(
      tester.getCenter(find.text(l10n.historyEmpty)),
      const Offset(393 / 2, 852 / 2),
    );
  });
}
