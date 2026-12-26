import 'dart:async';

import 'package:fitness_challenge/app/theme/app_palette.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/widgets/open_web_page.dart';
import 'package:fitness_challenge/core/network/auth_failure.dart';
import 'package:fitness_challenge/features/account/account_providers.dart';
import 'package:fitness_challenge/features/account/domain/account_state.dart';
import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:fitness_challenge/features/account/presentation/training_plan_reader.dart';
import 'package:fitness_challenge/features/account/training_plan_providers.dart';
import 'package:fitness_challenge/features/premium/active_program_provider.dart';
import 'package:fitness_challenge/features/premium/domain/catalog_paywall_copy.dart';
import 'package:fitness_challenge/features/premium/domain/program_reading.dart';
import 'package:fitness_challenge/features/premium/owned_program_tab.dart';
import 'package:fitness_challenge/features/premium/presentation/program_screen_capture_scope.dart';
import 'package:fitness_challenge/features/premium/presentation/program_tab_reader_chrome.dart';
import 'package:fitness_challenge/features/premium/presentation/widgets/program_contents.dart';
import 'package:fitness_challenge/features/premium/program_reading_providers.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Chapters of the professional program in its quick start. The rest of the
/// numbered chapters is the methodology.
const int _professionalQuickStart = 3;

/// Owned training plan in the bottom shell tab: its contents, and the reader
/// opened from them.
class ProgramTabPage extends ConsumerStatefulWidget {
  const ProgramTabPage({required this.productId, super.key});

  final String productId;

  @override
  ConsumerState<ProgramTabPage> createState() => _ProgramTabPageState();
}

class _ProgramTabPageState extends ConsumerState<ProgramTabPage> {
  String? _error;
  var _awaitingFirstFetch = true;
  TrainingPlanDocument? _outlineSource;
  PlanOutline? _outline;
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
    ref.read(programReaderProvider.notifier).close();
    await ref.read(activeProgramIdProvider.notifier).setActive(productId);
  }

  void _openPart(PlanOutlinePart part, int partPage) {
    ref
        .read(programReadingProvider.notifier)
        .openAt(widget.productId, part.id, partPage);
    ref
        .read(programReaderProvider.notifier)
        .open(
          ProgramReaderPlace(
            productId: widget.productId,
            partId: part.id,
            partPage: partPage,
          ),
        );
  }

  void _closeReader() {
    _showTabBar();
    ref.read(programReaderProvider.notifier).close();
  }

  Widget _exercisesButton(AppLocalizations l10n) {
    return IconButton(
      tooltip: l10n.tabStandards,
      visualDensity: VisualDensity.compact,
      onPressed: () => unawaited(context.push('/standards/reference')),
      icon: const Icon(Icons.accessibility_new_outlined, size: 22),
    );
  }

  Widget _reader(
    TrainingPlanDocument document,
    PlanOutlinePart part,
    int partPage,
  ) {
    final AppLocalizations l10n = context.l10n;
    final String productId = widget.productId;
    return Scaffold(
      body: TrainingPlanReader(
        document: document,
        initialPart: part,
        initialPartPage: partPage,
        onPartsRead: (List<PlanOutlinePart> parts) {
          if (mounted) {
            ref
                .read(programReadingProvider.notifier)
                .markRead(
                  productId,
                  parts.map((PlanOutlinePart part) => part.id),
                );
          }
        },
        onPlaceChanged: (PlanOutlinePart part, int partPage) {
          ref
              .read(programReadingProvider.notifier)
              .openAt(productId, part.id, partPage);
        },
        titleBarStart: IconButton(
          tooltip: l10n.programBackToContents,
          onPressed: _closeReader,
          icon: const Icon(Icons.arrow_back),
        ),
        titleBarLeading: _exercisesButton(l10n),
        onScrollNotification: _onReaderScroll,
        onContentTap: _showTabBar,
        onOpenLink: (Uri uri) => unawaited(openWebPage(context, uri)),
        onPageIndexChanged: (int previous, int next) {
          final ProgramTabBottomBarVisible bar = ref.read(
            programTabBottomBarVisibleProvider.notifier,
          );
          if (next > previous) {
            bar.hide();
          } else if (next < previous) {
            bar.show();
          }
        },
      ),
    );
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
    final Map<String, ProgramReading>? readings = ref
        .watch(programReadingProvider)
        .value;
    if (document != null && !identical(document, _outlineSource)) {
      _outlineSource = document;
      _outline = PlanOutline.of(document);
    }
    final PlanOutline? outline = document == null ? null : _outline;

    // The program can lose the opened part when a new version arrives.
    final ProgramReaderPlace? place = ref.watch(programReaderProvider);
    final PlanOutlinePart? opened = place?.productId == widget.productId
        ? outline?.partById(place?.partId)
        : null;

    final PurchasedProgram? program = programs
        .where((PurchasedProgram item) => item.id == widget.productId)
        .firstOrNull;
    final String title = program == null
        ? l10n.tabProgram
        : '${l10n.tabProgram} ${localizedOwnedProgramTitle(l10n, program)}';

    return PopScope<Object?>(
      canPop: opened == null,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          _closeReader();
        }
      },
      child: ProgramScreenCaptureScope(
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // Stays built so the contents keep their place while reading.
            Offstage(
              offstage: opened != null,
              child: TickerMode(
                enabled: opened == null,
                child: Scaffold(
                  extendBodyBehindAppBar: true,
                  appBar: GlassAppBar.tabs(
                    darkSubtitle: title,
                    lightTitle: title,
                    actions: <Widget>[
                      _exercisesButton(l10n),
                      if (showOwnedProgramMenu(programs))
                        _OwnedProgramMenu(
                          programs: programs,
                          selectedId: widget.productId,
                          onSelected: (String id) =>
                              unawaited(_selectProgram(id)),
                        ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  body: outline != null && readings != null
                      ? ProgramContents(
                          outline: outline,
                          reading:
                              readings[widget.productId] ??
                              const ProgramReading(),
                          quickStartChapters:
                              widget.productId == kProfessionalProgramId
                              ? _professionalQuickStart
                              : 0,
                          readerOpen: opened != null,
                          onOpenPart: _openPart,
                        )
                      : document != null ||
                            (_awaitingFirstFetch && _error == null)
                      ? const Center(child: CircularProgressIndicator())
                      : Center(child: Text(_error ?? l10n.downloadFailed)),
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: opened == null
                  ? const SizedBox.shrink()
                  : KeyedSubtree(
                      key: ObjectKey(place),
                      child: _reader(document!, opened, place!.partPage),
                    ),
            ),
          ],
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
