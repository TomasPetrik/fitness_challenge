import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/features/premium/presentation/pages/program_tab_page.dart';
import 'package:fitness_challenge/features/standards/presentation/pages/standards_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Standards reference, or the owned training plan when the account has one.
class ExercisesTabPage extends ConsumerWidget {
  const ExercisesTabPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? productId = ref.watch(ownedProgramTabIdProvider);
    if (productId != null) {
      return ProgramTabPage(
        key: ValueKey<String>(productId),
        productId: productId,
      );
    }
    return const StandardsPage();
  }
}
