import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// Rows with small lines, or two small charts side by side.
enum ProgressLayout { list, grid }

final progressLayoutStoreProvider = Provider<ProgressLayoutStore>((Ref ref) {
  return ProgressLayoutStore(getApplicationDocumentsDirectory);
});

final progressLayoutProvider =
    NotifierProvider<ProgressLayoutController, ProgressLayout>(
      ProgressLayoutController.new,
    );

/// The look of the Progress tab. The choice stays on this phone.
class ProgressLayoutController extends Notifier<ProgressLayout> {
  var _isChosen = false;

  @override
  ProgressLayout build() {
    unawaited(_restore());
    return ProgressLayout.list;
  }

  Future<void> _restore() async {
    final ProgressLayout? saved = await ref
        .read(progressLayoutStoreProvider)
        .load();
    if (saved != null && !_isChosen && ref.mounted) {
      state = saved;
    }
  }

  void toggle() {
    _isChosen = true;
    state = state == ProgressLayout.list
        ? ProgressLayout.grid
        : ProgressLayout.list;
    unawaited(ref.read(progressLayoutStoreProvider).save(state));
  }
}

final class ProgressLayoutStore {
  ProgressLayoutStore(Future<Directory> Function() directory)
    : _directory = directory;

  /// Keeps nothing on the disk, for tests.
  ProgressLayoutStore.memory([this._layout]) : _directory = null;

  final Future<Directory> Function()? _directory;
  ProgressLayout? _layout;

  static const _fileName = 'progress_layout.txt';

  Future<ProgressLayout?> load() async {
    final Future<Directory> Function()? directory = _directory;
    if (directory == null) {
      return _layout;
    }
    try {
      final String name = await _file(await directory()).readAsString();
      return ProgressLayout.values.asNameMap()[name.trim()];
    } on Exception {
      // Nothing was chosen yet.
      return null;
    }
  }

  Future<void> save(ProgressLayout layout) async {
    final Future<Directory> Function()? directory = _directory;
    if (directory == null) {
      _layout = layout;
      return;
    }
    try {
      await _file(
        await directory(),
      ).writeAsString(layout.name, flush: true);
    } on Exception {
      // The list opens again after the next start.
    }
  }

  static File _file(Directory directory) =>
      File('${directory.path}/$_fileName');
}
