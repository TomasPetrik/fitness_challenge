import 'dart:async';

import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/widgets/open_web_page.dart';
import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/account/presentation/training_plan_reader.dart';
import 'package:fitness_challenge/features/account/training_plan_providers.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_paywall_copy.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProgramPlanPage extends ConsumerStatefulWidget {
  const ProgramPlanPage({required this.productId, super.key});

  final String productId;

  @override
  ConsumerState<ProgramPlanPage> createState() => _ProgramPlanPageState();
}

class _ProgramPlanPageState extends ConsumerState<ProgramPlanPage> {
  String? _error;
  var _awaitingFirstFetch = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_ensureLoaded());
    });
  }

  Future<void> _ensureLoaded() async {
    final String productId = widget.productId;
    await ref.read(trainingPlanCacheProvider.notifier).warmFromDisk(productId);
    if (!mounted) {
      return;
    }
    if (ref.read(trainingPlanCacheProvider).containsKey(productId)) {
      setState(() {
        _awaitingFirstFetch = false;
      });
    }
    try {
      await ref.read(accountControllerProvider.notifier).programPlan(productId);
      if (!mounted) {
        return;
      }
      setState(() {
        _error = null;
        _awaitingFirstFetch = false;
      });
    } on AuthFailure {
      if (!mounted) {
        return;
      }
      final bool hasLocal = ref
          .read(trainingPlanCacheProvider)
          .containsKey(productId);
      setState(() {
        _awaitingFirstFetch = false;
        if (!hasLocal) {
          _error = context.l10n.downloadFailed;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AccountSession? session = ref
        .watch(accountControllerProvider)
        .asData
        ?.value;
    PurchasedProgram? program;
    if (session != null) {
      for (final PurchasedProgram item in session.programs) {
        if (item.id == widget.productId) {
          program = item;
        }
      }
    }
    final String title = program == null
        ? l10n.myPrograms
        : localizedOwnedProgramTitle(l10n, program);
    final TrainingPlanDocument? document = ref.watch(
      trainingPlanCacheProvider.select(
        (Map<String, TrainingPlanDocument> plans) => plans[widget.productId],
      ),
    );
    final bool showLoader =
        document == null && _awaitingFirstFetch && _error == null;
    return Scaffold(
      appBar: GlassAppBar.page(
        darkTitle: title,
        accentTitle: true,
        showCrest: false,
        showProfile: false,
      ),
      body: showLoader
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : document == null
          ? Center(child: Text(l10n.downloadFailed))
          : TrainingPlanReader(
              document: document,
              onOpenLink: (Uri uri) => unawaited(openWebPage(context, uri)),
            ),
    );
  }
}
