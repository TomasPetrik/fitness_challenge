/// How far one training program was read on this phone.
class ProgramReading {
  const ProgramReading({
    this.read = const <String>{},
    this.partId,
    this.partPage = 0,
  });

  /// Ids of the parts read to their end.
  final Set<String> read;

  /// Part opened last, and the page inside it.
  final String? partId;
  final int partPage;

  ProgramReading withRead(Iterable<String> ids) {
    return ProgramReading(
      read: <String>{...read, ...ids},
      partId: partId,
      partPage: partPage,
    );
  }

  ProgramReading at(String partId, int partPage) {
    return ProgramReading(read: read, partId: partId, partPage: partPage);
  }

  /// Part to go on with among [ids] in reading order: the one opened last while
  /// it is unread, or the next unread one. Null when everything is read.
  String? nextUnread(List<String> ids) {
    final String? last = partId;
    final int from = last == null ? 0 : ids.indexOf(last).clamp(0, ids.length);
    for (final String id in <String>[...ids.skip(from), ...ids.take(from)]) {
      if (!read.contains(id)) {
        return id;
      }
    }
    return null;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'read': read.toList(),
    'part': partId,
    'page': partPage,
  };

  static ProgramReading? tryParse(Object? body) {
    if (body is! Map) {
      return null;
    }
    final Object? read = body['read'];
    final Object? part = body['part'];
    final Object? page = body['page'];
    return ProgramReading(
      read: read is List ? read.whereType<String>().toSet() : const <String>{},
      partId: part is String ? part : null,
      partPage: page is int && page > 0 ? page : 0,
    );
  }
}
