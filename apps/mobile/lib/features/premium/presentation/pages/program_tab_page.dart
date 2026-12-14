import 'dart:async';

import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/account/presentation/training_plan_reader.dart';
import 'package:fitness_challenge/features/account/training_plan_providers.dart';
import 'package:fitness_challenge/features/premium/presentation/program_screen_capture_scope.dart';
import 'package:fitness_challenge/features/premium/presentation/program_tab_reader_chrome.dart';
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
  String? _error;
  var _awaitingFirstFetch = true;
  final ProgramTabReaderScrollChrome _scrollChrome =
      ProgramTabReaderScrollChrome();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_ensureLoaded());
    });
  }

  void _onReaderScroll(ScrollNotification notification) {
    _scrollChrome.handle(
      notification,
      ref.read(programTabBottomBarVisibleProvider.notifier),
    );
  }

  void _showTabBar() {
    ref.read(programTabBottomBarVisibleProvider.notifier).show();
  }

  @override
  void didUpdateWidget(covariant ProgramTabPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productId != widget.productId) {
      setState(() {
        _awaitingFirstFetch = true;
        _error = null;
      });
      unawaited(_ensureLoaded());
    }
  }

  Future<void> _ensureLoaded() async {
    final String productId = widget.productId;
    await ref.read(trainingPlanCacheProvider.notifier).warmFromDisk(productId);
    if (!mounted || productId != widget.productId) {
      return;
    }
    final bool hasCached = ref.read(trainingPlanCacheProvider).containsKey(
      productId,
    );
    if (hasCached && mounted) {
      setState(() {
        _awaitingFirstFetch = false;
      });
    }
    try {
      await ref
          .read(accountControllerProvider.notifier)
          .programPlan(productId);
      if (!mounted || productId != widget.productId) {
        return;
      }
      setState(() {
        _error = null;
        _awaitingFirstFetch = false;
      });
    } on AuthFailure {
      if (!mounted || productId != widget.productId) {
        return;
      }
      final bool hasLocal = ref.read(trainingPlanCacheProvider).containsKey(
        productId,
      );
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
    final TrainingPlanDocument? document = ref.watch(
      trainingPlanCacheProvider.select(
        (Map<String, TrainingPlanDocument> plans) => plans[widget.productId],
      ),
    );
    final bool showLoader =
        document == null && _awaitingFirstFetch && _error == null;

    return ProgramScreenCaptureScope(
      child: Scaffold(
      body: showLoader
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : document == null
          ? Center(child: Text(l10n.downloadFailed))
          : TrainingPlanReader(
              document: document,
              titleBarLeading: IconButton(
                tooltip: l10n.tabStandards,
                visualDensity: VisualDensity.compact,
                onPressed: () =>
                    unawaited(context.push('/standards/reference')),
                icon: const Icon(Icons.accessibility_new_outlined, size: 22),
              ),
              onScrollNotification: _onReaderScroll,
              onContentTap: _showTabBar,
              onPageIndexChanged: (int previous, int next) {
                if (next > previous) {
                  ref
                      .read(programTabBottomBarVisibleProvider.notifier)
                      .hide();
                } else if (next < previous) {
                  ref
                      .read(programTabBottomBarVisibleProvider.notifier)
                      .show();
                }
              },
            ),
      ),
    );
  }
}