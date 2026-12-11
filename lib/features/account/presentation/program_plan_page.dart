import 'dart:async';

import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/account/presentation/training_plan_reader.dart';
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
  TrainingPlanDocument? _document;
  String? _error;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_open());
    });
  }

  Future<void> _open() async {
    try {
      final TrainingPlanDocument document = await ref
          .read(accountControllerProvider.notifier)
          .programPlan(widget.productId);
      if (!mounted) {
        return;
      }
      setState(() {
        _document = document;
        _loading = false;
        _error = null;
      });
    } on AuthFailure {
      _showFailure();
    }
  }

  void _showFailure() {
    if (!mounted) {
      return;
    }
    setState(() {
      _error = context.l10n.downloadFailed;
      _loading = false;
    });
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
    final String title = program?.name ?? l10n.myPrograms;
    final TrainingPlanDocument? document = _document;
    return Scaffold(
      appBar: GlassAppBar.page(
        darkTitle: title,
        accentTitle: true,
        showCrest: false,
        showProfile: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : document == null
          ? Center(child: Text(l10n.downloadFailed))
          : TrainingPlanReader(document: document),
    );
  }
}