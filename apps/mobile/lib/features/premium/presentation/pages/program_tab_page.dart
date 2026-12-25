import 'dart:async';

import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/app/widgets/open_web_page.dart';
import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/account/presentation/training_plan_reader.dart';
import 'package:fitness_challenge/features/account/training_plan_providers.dart';
import 'package:fitness_challenge/features/premium/active_program_provider.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_paywall_copy.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/features/premium/presentation/program_screen_capture_scope.dart';
import 'package:fitness_challenge/features/premium/presentation/program_tab_reader_chrome.dart';
import 'package:fitness_challenge/features/training_program/presentation/calculator_chapter.dart';
import 'package:fitness_challenge/features/training_program/presentation/program_calculator.dart';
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
    final bool hasCached = ref
        .read(trainingPlanCacheProvider)
        .containsKey(productId);
    if (hasCached && mounted) {
      setState(() {
        _awaitingFirstFetch = false;
      });
    }
    try {
      await ref.read(accountControllerProvider.notifier).programPlan(productId);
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

  Future<void> _selectProgram(String productId) async {
    if (productId == widget.productId) {
      return;
    }
    await ref.read(activeProgramIdProvider.notifier).setActive(productId);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final List<PurchasedProgram> programs = ref.watch(
      ownedProgramsForTabProvider,
    );
    final TrainingPlanDocument? document = ref.watch(
      trainingPlanCacheProvider.select(
        (Map<String, TrainingPlanDocument> plans) => plans[widget.productId],
      ),
    );
    final bool hasCalculator = widget.productId == kProfessionalProgramId;
    final bool showLoader =
        document == null && _awaitingFirstFetch && _error == null;
    final Widget? planMenu = showOwnedProgramMenu(programs)
        ? _OwnedProgramMenu(
            programs: programs,
            selectedId: widget.productId,
            onSelected: (String id) => unawaited(_selectProgram(id)),
          )
        : null;

    return ProgramScreenCaptureScope(
      child: Scaffold(
        body: document == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (planMenu != null)
                    _OwnedProgramFallbackBar(menu: planMenu),
                  Expanded(
                    child: showLoader
                        ? const Center(child: CircularProgressIndicator())
                        : Center(child: Text(_error ?? l10n.downloadFailed)),
                  ),
                ],
              )
            : TrainingPlanReader(
                key: ValueKey<int>(ref.watch(programCalculatorRequestProvider)),
                document: hasCalculator
                    ? linkCalculatorChapter(
                        document,
                        linkText: l10n.programCalculatorLink,
                      )
                    : document,
                leadingPage: hasCalculator ? const ProgramCalculator() : null,
                leadingPageTitle: l10n.programCalculatorTitle,
                titleBarLeading: IconButton(
                  tooltip: l10n.tabStandards,
                  visualDensity: VisualDensity.compact,
                  onPressed: () =>
                      unawaited(context.push('/standards/reference')),
                  icon: const Icon(Icons.accessibility_new_outlined, size: 22),
                ),
                titleBarTrailing: planMenu,
                onScrollNotification: _onReaderScroll,
                onContentTap: _showTabBar,
                onOpenLink: (Uri uri) => unawaited(openWebPage(context, uri)),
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

class _OwnedProgramFallbackBar extends StatelessWidget {
  const _OwnedProgramFallbackBar({required this.menu});

  final Widget menu;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = AppPalette.of(context);
    return Material(
      color: palette.shell,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: menu,
            ),
          ),
        ),
      ),
    );
  }
}

class _OwnedProgramMenu extends StatelessWidget {
  const _OwnedProgramMenu({
    required this.programs,
    required this.selectedId,
    required this.onSelected,
  });

  final List<PurchasedProgram> programs;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppPalette palette = AppPalette.of(context);
    return MenuAnchor(
      alignmentOffset: const Offset(0, 6),
      style: MenuStyle(
        alignment: AlignmentDirectional.bottomEnd,
        backgroundColor: WidgetStatePropertyAll<Color>(palette.surfaceLow),
        shape: WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: palette.outlineVariant),
          ),
        ),
      ),
      builder:
          (BuildContext context, MenuController controller, Widget? child) {
            return IconButton(
              tooltip: l10n.choosePlan,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 32, height: 32),
              color: palette.amber,
              onPressed: () {
                if (controller.isOpen) {
                  controller.close();
                } else {
                  controller.open();
                }
              },
              icon: const Icon(Icons.layers_outlined, size: 22),
            );
          },
      menuChildren: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            l10n.purchasedPlans.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: palette.onSurfaceVariant,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        for (final PurchasedProgram program in programs)
          MenuItemButton(
            onPressed: () => onSelected(program.id),
            trailingIcon: program.id == selectedId
                ? Icon(Icons.check, color: palette.amber)
                : const SizedBox(width: 24),
            child: Text(
              localizedOwnedProgramTitle(l10n, program),
              style: TextStyle(
                color: program.id == selectedId
                    ? palette.amber
                    : palette.onSurface,
                fontWeight: program.id == selectedId
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ),
      ],
    );
  }
}
