import 'dart:async';

import 'package:fitness_challenge/features/history/data/training_export.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:fitness_challenge/features/history/presentation/share_training_export.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';

class TrainingExportMenu extends StatelessWidget {
  const TrainingExportMenu({required this.training, super.key});

  final SavedTraining training;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      builder:
          (BuildContext context, MenuController controller, Widget? child) {
            return IconButton(
              tooltip: context.l10n.export,
              onPressed: () {
                if (controller.isOpen) {
                  controller.close();
                } else {
                  controller.open();
                }
              },
              icon: const Icon(Icons.ios_share),
            );
          },
      menuChildren: <Widget>[
        MenuItemButton(
          leadingIcon: const Icon(Icons.fitness_center),
          onPressed: () {
            unawaited(_share(context, TrainingExportFormat.fit));
          },
          child: const Text('FIT'),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.monitor_heart_outlined),
          onPressed: () {
            unawaited(_share(context, TrainingExportFormat.tcx));
          },
          child: const Text('TCX'),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.table_chart_outlined),
          onPressed: () {
            unawaited(_share(context, TrainingExportFormat.csv));
          },
          child: const Text('CSV'),
        ),
      ],
    );
  }

  Future<void> _share(BuildContext context, TrainingExportFormat format) async {
    try {
      await shareTrainingExport(training, format);
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.exportFailed)));
      }
    }
  }
}
