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
import 'package:go_router/go_router.dart';

/// Training-plan reader for the bottom shell tab (owned plan).
class ProgramTabPage extends ConsumerStatefulWidget {
  const ProgramTabPage({required this.productId, super.key});

  final String productId;

  @override
  ConsumerState<ProgramTabPage> createState() => _ProgramTabPageState();
}

class _ProgramTabPageState extends ConsumerState<ProgramTabPage> {
  TrainingPlanDocument? _document;
  String? _error;
  var _loading = true;
  String? _loadedForProductId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_load());
    });
  }

  @override
  void didUpdateWidget(covariant ProgramTabPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productId != widget.productId) {
      setState(() {
        _loading = true;
        _error = null;
        _document = null;
        _loadedForProductId = null;
      });
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    final String productId = widget.productId;
    try {
      final TrainingPlanDocument document = await ref
          .read(accountControllerProvider.notifier)
          .programPlan(productId);
      if (!mounted || productId != widget.productId) {
        return;
      }
      setState(() {
        _document = document;
        _loading = false;
        _error = null;
        _loadedForProductId = productId;
      });
    } on AuthFailure {
      if (!mounted || productId != widget.productId) {
        return;
      }
      setState(() {
        _error = context.l10n.downloadFailed;
        _loading = false;
      });
    }
  }

  PurchasedProgram? _program(AccountSession? session) {
    if (session == null) {
      return null;
    }
    for (final PurchasedProgram item in session.programs) {
      if (item.id == widget.productId) {
        return item;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AccountSession? session = ref
        .watch(accountControllerProvider)
        .asData
        ?.value;
    final PurchasedProgram? program = _program(session);
    final String title = program?.name ?? l10n.appBarProgram;
    final TrainingPlanDocument? document =
        _loadedForProductId == widget.productId ? _document : null;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.tabs(
        darkSubtitle: title,
        lightTitle: title,
        actions: <Widget>[
          IconButton(
            tooltip: l10n.tabStandards,
            onPressed: () => unawaited(context.push('/standards/reference')),
            icon: const Icon(Icons.accessibility_new_outlined),
          ),
          const SizedBox(width: 8),
        ],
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