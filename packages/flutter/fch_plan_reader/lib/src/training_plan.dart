/// Parsed training plan JSON (see packages/contracts/training-plan-view.schema.json).
class TrainingPlanDocument {
  const TrainingPlanDocument({
    required this.title,
    required this.license,
    required this.chapters,
    required this.pages,
  });

  final String title;
  final String license;
  final List<TrainingPlanChapter> chapters;
  final List<TrainingPlanPage> pages;

  TrainingPlanChapter? chapterForPage(int pageIndex) {
    for (final TrainingPlanChapter ch in chapters) {
      if (pageIndex >= ch.startPage &&
          pageIndex < ch.startPage + ch.pageCount) {
        return ch;
      }
    }
    return chapters.isEmpty ? null : chapters.last;
  }

  /// The same plan one page later, with an empty page and its own chapter in
  /// front.
  TrainingPlanDocument withLeadingPage({required String title}) {
    return TrainingPlanDocument(
      title: this.title,
      license: license,
      chapters: <TrainingPlanChapter>[
        TrainingPlanChapter(
          id: 'leading-page',
          title: title,
          group: 0,
          startPage: 0,
          pageCount: 1,
        ),
        if (chapters.isEmpty)
          TrainingPlanChapter(
            id: 'all',
            title: this.title,
            group: 0,
            startPage: 1,
            pageCount: pages.length,
          ),
        for (final TrainingPlanChapter chapter in chapters)
          TrainingPlanChapter(
            id: chapter.id,
            title: chapter.title,
            group: chapter.group,
            startPage: chapter.startPage + 1,
            pageCount: chapter.pageCount,
          ),
      ],
      pages: <TrainingPlanPage>[
        const TrainingPlanPage(blocks: <TrainingPlanBlock>[]),
        ...pages,
      ],
    );
  }

  static TrainingPlanDocument? fromJson(Object? body) {
    if (body is! Map) {
      return null;
    }
    final Map<String, Object?> map = Map<String, Object?>.from(body);
    final Object? title = map['title'];
    final Object? license = map['license'];
    final Object? pages = map['pages'];
    final Object? chapters = map['chapters'];
    if (license is! String || pages is! List) {
      return null;
    }
    final List<TrainingPlanChapter> parsedChapters = <TrainingPlanChapter>[];
    if (chapters is List) {
      for (final Object? item in chapters) {
        final TrainingPlanChapter? ch = TrainingPlanChapter.fromJson(item);
        if (ch != null) {
          parsedChapters.add(ch);
        }
      }
    }
    final List<TrainingPlanPage> parsedPages = <TrainingPlanPage>[];
    for (final Object? page in pages) {
      final TrainingPlanPage? p = TrainingPlanPage.fromJson(page);
      if (p != null) {
        parsedPages.add(p);
      }
    }
    if (parsedPages.isEmpty) {
      return null;
    }
    return TrainingPlanDocument(
      title: title is String ? title : '',
      license: license,
      chapters: parsedChapters,
      pages: parsedPages,
    );
  }
}

class TrainingPlanChapter {
  const TrainingPlanChapter({
    required this.id,
    required this.title,
    required this.group,
    required this.startPage,
    required this.pageCount,
  });

  final String id;
  final String title;
  final int group;
  final int startPage;
  final int pageCount;

  static TrainingPlanChapter? fromJson(Object? body) {
    if (body is! Map) {
      return null;
    }
    final Map<String, Object?> map = Map<String, Object?>.from(body);
    final Object? id = map['id'];
    final Object? title = map['title'];
    final Object? group = map['group'];
    final Object? start = map['start_page'];
    final Object? count = map['page_count'];
    if (id is! String ||
        title is! String ||
        group is! int ||
        start is! int ||
        count is! int) {
      return null;
    }
    return TrainingPlanChapter(
      id: id,
      title: title,
      group: group,
      startPage: start,
      pageCount: count,
    );
  }
}

class TrainingPlanPage {
  const TrainingPlanPage({required this.blocks});

  final List<TrainingPlanBlock> blocks;

  static TrainingPlanPage? fromJson(Object? body) {
    if (body is! Map) {
      return null;
    }
    final Object? raw = body['blocks'];
    if (raw is! List) {
      return null;
    }
    final blocks = <TrainingPlanBlock>[];
    for (final Object? item in raw) {
      final TrainingPlanBlock? b = TrainingPlanBlock.fromJson(item);
      if (b != null) {
        blocks.add(b);
      }
    }
    return TrainingPlanPage(blocks: blocks);
  }
}

class TrainingPlanBlock {
  const TrainingPlanBlock({
    required this.type,
    this.level = 0,
    this.text = '',
    this.title = '',
    this.items = const <String>[],
    this.columns = const <String>[],
    this.rows = const <List<String>>[],
    this.parts = const <TrainingPlanInlinePart>[],
    this.entries = const <TrainingPlanListEntry>[],
    this.images = const <TrainingPlanImage>[],
    this.highlight = false,
  });

  /// Button that opens the reader's leading page. The app adds it, the server
  /// does not send it.
  static const String leadingPageLinkType = 'leading_page_link';

  final String type;
  final int level;
  final String text;
  final bool highlight;
  final String title;
  final List<String> items;
  final List<String> columns;
  final List<List<String>> rows;
  final List<TrainingPlanInlinePart> parts;

  /// Lines of a list.
  final List<TrainingPlanListEntry> entries;

  /// Pictures of a figure, shown in one row.
  final List<TrainingPlanImage> images;

  static TrainingPlanBlock? fromJson(Object? body) {
    if (body is! Map) {
      return null;
    }
    final Map<String, Object?> map = Map<String, Object?>.from(body);
    final Object? type = map['type'];
    if (type is! String || type.isEmpty) {
      return null;
    }
    return TrainingPlanBlock(
      type: type,
      level: map['level'] is int ? map['level']! as int : 0,
      text: map['text'] is String ? map['text']! as String : '',
      title: map['title'] is String ? map['title']! as String : '',
      items: _stringList(map['items']),
      columns: _stringList(map['columns']),
      rows: _rowList(map['rows']),
      parts: _parsedList(map['parts'], TrainingPlanInlinePart.fromJson),
      entries: _parsedList(map['entries'], TrainingPlanListEntry.fromJson),
      images: _parsedList(map['images'], TrainingPlanImage.fromJson),
      highlight: map['highlight'] == true,
    );
  }

  static List<String> _stringList(Object? raw) {
    if (raw is! List) {
      return const <String>[];
    }
    return raw
        .whereType<String>()
        .where((String s) => s.isNotEmpty)
        .toList(growable: false);
  }

  static List<List<String>> _rowList(Object? raw) {
    if (raw is! List) {
      return const <List<String>>[];
    }
    final rows = <List<String>>[];
    for (final Object? item in raw) {
      if (item is List) {
        rows.add(item.whereType<String>().toList(growable: false));
      }
    }
    return rows;
  }
}

/// Items of a JSON list that [parse] understands.
List<T> _parsedList<T extends Object>(
  Object? raw,
  T? Function(Object? body) parse,
) {
  return raw is List
      ? raw.map(parse).whereType<T>().toList(growable: false)
      : <T>[];
}

/// Run of text with one style. The text keeps its outer spaces.
class TrainingPlanInlinePart {
  const TrainingPlanInlinePart({
    required this.type,
    required this.text,
    this.links = const <TrainingPlanLink>[],
  });

  /// `text`, `strong`, `change`, `chip`, `link`, or `source`.
  final String type;
  final String text;

  /// Web pages behind a `link` or a `source`.
  final List<TrainingPlanLink> links;

  static TrainingPlanInlinePart? fromJson(Object? body) {
    if (body is! Map) {
      return null;
    }
    final Object? type = body['type'];
    final Object? text = body['text'];
    if (type is! String || text is! String) {
      return null;
    }
    return TrainingPlanInlinePart(
      type: type,
      text: text,
      links: _parsedList(body['links'], TrainingPlanLink.fromJson),
    );
  }
}

class TrainingPlanLink {
  const TrainingPlanLink({required this.text, required this.url});

  final String text;
  final Uri url;

  static TrainingPlanLink? fromJson(Object? body) {
    if (body is! Map) {
      return null;
    }
    final Object? text = body['text'];
    final Object? url = body['url'];
    final Uri? uri = url is String ? Uri.tryParse(url) : null;
    if (text is! String || uri == null || !uri.isScheme('https')) {
      return null;
    }
    return TrainingPlanLink(text: text, url: uri);
  }
}

class TrainingPlanListEntry {
  const TrainingPlanListEntry({required this.marker, required this.parts});

  /// Bullet or number.
  final String marker;
  final List<TrainingPlanInlinePart> parts;

  static TrainingPlanListEntry? fromJson(Object? body) {
    if (body is! Map) {
      return null;
    }
    final Object? marker = body['marker'];
    return TrainingPlanListEntry(
      marker: marker is String ? marker : '•',
      parts: _parsedList(body['parts'], TrainingPlanInlinePart.fromJson),
    );
  }
}

class TrainingPlanImage {
  const TrainingPlanImage({required this.url, this.alt = ''});

  final String url;
  final String alt;

  static TrainingPlanImage? fromJson(Object? body) {
    if (body is! Map) {
      return null;
    }
    final Object? url = body['url'];
    final Object? alt = body['alt'];
    return url is String
        ? TrainingPlanImage(url: url, alt: alt is String ? alt : '')
        : null;
  }
}
