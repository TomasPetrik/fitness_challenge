import 'dart:convert';
import 'dart:io';

import 'package:fitness_challenge/features/training_program/domain/program_calendar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final programCalendarStoreProvider = Provider<ProgramCalendarStore>((Ref ref) {
  return ProgramCalendarStore(getApplicationDocumentsDirectory);
});

/// The plan being followed, or null when none was set or it was ended.
final programCalendarProvider = FutureProvider<ProgramCalendar?>((
  Ref ref,
) async {
  final ProgramCalendar? calendar = await ref
      .watch(programCalendarStoreProvider)
      .load();
  return calendar == null || calendar.isEnded ? null : calendar;
});

/// Remembers the calendar of the training plan on this phone.
final class ProgramCalendarStore {
  ProgramCalendarStore(Future<Directory> Function() directory)
    : _directory = directory;

  /// Keeps the calendar in memory so a widget test runs without the disk.
  ProgramCalendarStore.memory([this._held]) : _directory = null;

  final Future<Directory> Function()? _directory;
  ProgramCalendar? _held;

  static const _fileName = 'training_program_calendar.json';

  Future<ProgramCalendar?> load() async {
    if (_directory == null) {
      return _held;
    }
    try {
      final File file = await _file();
      if (!file.existsSync()) {
        return null;
      }
      return ProgramCalendar.tryParse(jsonDecode(await file.readAsString()));
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  Future<void> save(ProgramCalendar calendar) async {
    if (_directory == null) {
      _held = calendar;
      return;
    }
    try {
      final File file = await _file();
      final File temporary = File('${file.path}.tmp');
      await temporary.writeAsString(jsonEncode(calendar.toJson()), flush: true);
      await temporary.rename(file.path);
    } on FileSystemException {
      // A failed write leaves the previous calendar.
    }
  }

  Future<void> delete() async {
    _held = null;
    if (_directory == null) {
      return;
    }
    try {
      final File file = await _file();
      if (file.existsSync()) {
        await file.delete();
      }
    } on FileSystemException {
      // The next account replaces it.
    }
  }

  Future<File> _file() async {
    final Directory directory = await _directory!();
    return File('${directory.path}/$_fileName');
  }
}
