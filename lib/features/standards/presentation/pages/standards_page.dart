import 'dart:async';

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/theme/glass_bar.dart';
import 'package:fitness_challenge/app/theme/protocol_mark.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/standards/domain/standard_exercise.dart';
import 'package:fitness_challenge/features/standards/presentation/exercise_figure.dart';
import 'package:fitness_challenge/features/standards/presentation/standards_text.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

class StandardsPage extends StatelessWidget {
  const StandardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar.tabs(
        darkSubtitle: l10n.appBarStandards,
        lightTitle: l10n.appBarStandards,
      ),
      body: const StandardsExerciseList(),
    );
  }
}

/// Gold, silver, bronze, Speed Fit and strength move reference (former Exercises tab).
class StandardsExerciseList extends StatelessWidget {
  const StandardsExerciseList({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return ListView(
      padding: glassContentPadding(
        context,
        const EdgeInsets.fromLTRB(16, 8, 0, 96),
      ),
      children: <Widget>[
        for (final StandardLevel level in StandardLevel.values) ...<Widget>[
          _StandardRow(level: level),
          const SizedBox(height: 20),
        ],
        _MoveRow(
          name: 'Speed Fit',
          color: protocolMarkColor(
            TrainingKind.speedFit,
            AppPalette.of(context),
          ),
          moves: speedFitMoves,
        ),
        const SizedBox(height: 20),
        _MoveRow(
          name: l10n.strengthTitle,
          color: protocolMarkColor(
            TrainingKind.strength,
            AppPalette.of(context),
          ),
          moves: strengthMoves,
        ),
      ],
    );
  }
}

class _StandardRow extends StatelessWidget {
  const _StandardRow({required this.level});

  final StandardLevel level;

  @override
  Widget build(BuildContext context) {
    final name = switch (level) {
      StandardLevel.gold => context.l10n.standardGold,
      StandardLevel.silver => context.l10n.standardSilver,
      StandardLevel.bronze => context.l10n.standardBronze,
    };
    return _MoveRow(
      name: name,
      color: protocolMarkColor(level.kind, AppPalette.of(context)),
      moves: level.moves,
    );
  }
}

class _MoveRow extends StatelessWidget {
  const _MoveRow({
    required this.name,
    required this.color,
    required this.moves,
  });

  final String name;
  final Color color;
  final List<StandardMove> moves;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Row(
            children: <Widget>[
              ColoredBox(
                color: color,
                child: const SizedBox(width: 4, height: 18),
              ),
              const SizedBox(width: 8),
              Text(
                name.toUpperCase(),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 196,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(right: 16),
            itemCount: moves.length,
            separatorBuilder: (BuildContext context, int index) {
              return const SizedBox(width: 10);
            },
            itemBuilder: (BuildContext context, int index) {
              return _ExerciseCard(
                move: moves[index],
                color: color,
                index: index + 1,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.move,
    required this.color,
    required this.index,
  });

  final StandardMove move;
  final Color color;
  final int index;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final title = standardMoveTitle(context.l10n, move);
    return SizedBox(
      width: 148,
      child: Material(
        color: palette.surfaceLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: palette.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ColoredBox(color: color, child: const SizedBox(height: 4)),
              Expanded(
                child: ColoredBox(
                  color: palette.canvas,
                  child: Center(
                    child: _MoveArt(move: move, color: color, size: 112),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
                child: Text(
                  '$index  $title',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    final l10n = context.l10n;
    final palette = AppPalette.of(context);
    final title = standardMoveTitle(l10n, move);
    final body = standardMoveBody(l10n, move);
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        backgroundColor: palette.surfaceLow,
        builder: (BuildContext sheetContext) {
          return ListView(
            shrinkWrap: true,
            padding: EdgeInsets.fromLTRB(
              20,
              0,
              20,
              24 + MediaQuery.paddingOf(sheetContext).bottom,
            ),
            children: <Widget>[
              Text(title, style: Theme.of(sheetContext).textTheme.titleLarge),
              const SizedBox(height: 12),
              Center(
                child: _MoveArt(move: move, color: color, size: 180),
              ),
              const SizedBox(height: 12),
              Text(body),
            ],
          );
        },
      ),
    );
  }
}

class _MoveArt extends StatelessWidget {
  const _MoveArt({required this.move, required this.color, required this.size});

  final StandardMove move;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExerciseFigure(
      color: color,
      moves: <StandardMove>[move],
      width: size,
      height: size,
    );
  }
}
