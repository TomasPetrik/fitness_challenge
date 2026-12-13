import 'dart:io';

import 'package:fitness_challenge/features/history/data/training_export.dart';
import 'package:fitness_challenge/features/history/domain/saved_training.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

Future<void> shareTrainingExport(
  SavedTraining training,
  TrainingExportFormat format,
) async {
  final bytes = encodeTrainingExport(training, format);
  final name = exportFileName(training, format);
  final directory = await getTemporaryDirectory();
  final file = File('${directory.path}/$name');
  await file.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(
    ShareParams(
      files: <XFile>[
        XFile(file.path, mimeType: exportMimeType(format), name: name),
      ],
      subject: name,
    ),
  );
}
