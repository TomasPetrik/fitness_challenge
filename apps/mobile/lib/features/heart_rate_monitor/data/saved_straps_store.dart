import 'dart:convert';
import 'dart:io';

/// A chest strap the app has connected before.
final class SavedStrap {
  const SavedStrap({required this.id, required this.name});

  final String id;
  final String name;

  Map<String, String> toJson() {
    return <String, String>{'id': id, 'name': name};
  }
}

/// Remembers every strap the athlete has connected, newest first.
abstract interface class SavedStrapsStore {
  Future<List<SavedStrap>> read();

  Future<void> write(List<SavedStrap> straps);
}

final class FileSavedStrapsStore implements SavedStrapsStore {
  FileSavedStrapsStore(this._directory);

  final Future<Directory> Function() _directory;

  static const _fileName = 'saved_straps.json';

  @override
  Future<List<SavedStrap>> read() async {
    final file = await _file();
    if (!file.existsSync()) {
      return const <SavedStrap>[];
    }
    try {
      return decodeSavedStraps(jsonDecode(await file.readAsString()));
    } on FormatException {
      return const <SavedStrap>[];
    }
  }

  @override
  Future<void> write(List<SavedStrap> straps) async {
    final file = await _file();
    final temporary = File('${file.path}.tmp');
    final payload = jsonEncode(<Object?>[
      for (final SavedStrap strap in straps) strap.toJson(),
    ]);
    await temporary.writeAsString(payload, flush: true);
    await temporary.rename(file.path);
  }

  Future<File> _file() async {
    final directory = await _directory();
    return File('${directory.path}/$_fileName');
  }
}

final class MemorySavedStrapsStore implements SavedStrapsStore {
  MemorySavedStrapsStore([List<SavedStrap> straps = const <SavedStrap>[]])
    : straps = <SavedStrap>[...straps];

  List<SavedStrap> straps;

  @override
  Future<List<SavedStrap>> read() async {
    return List<SavedStrap>.unmodifiable(straps);
  }

  @override
  Future<void> write(List<SavedStrap> straps) async {
    this.straps = <SavedStrap>[...straps];
  }
}

/// Names of saved straps, for a one-way note. An empty list is an empty note.
String strapListText(List<SavedStrap> straps) {
  final List<String> names = <String>[
    for (final SavedStrap strap in straps)
      if (strap.name.trim().isNotEmpty) strap.name.trim() else strap.id,
  ];
  return names.join(', ');
}

List<SavedStrap> decodeSavedStraps(Object? raw) {
  if (raw is! List) {
    return const <SavedStrap>[];
  }
  final seen = <String>{};
  final straps = <SavedStrap>[];
  for (final Object? item in raw) {
    if (item is! Map) {
      continue;
    }
    final Object? id = item['id'];
    if (id is! String || id.isEmpty || !seen.add(id)) {
      continue;
    }
    final Object? name = item['name'];
    straps.add(SavedStrap(id: id, name: name is String ? name : ''));
  }
  return straps;
}
