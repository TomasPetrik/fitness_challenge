import 'dart:io';

import 'package:fitness_challenge/features/heart_rate_monitor/data/saved_straps_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'saved straps come back newest first and a broken file is empty',
    () async {
      final directory = await Directory.systemTemp.createTemp('saved_straps');
      addTearDown(() => directory.delete(recursive: true));
      final store = FileSavedStrapsStore(() async => directory);

      expect(await store.read(), isEmpty);

      await store.write(const <SavedStrap>[
        SavedStrap(id: 'strap-2', name: 'TICKR'),
        SavedStrap(id: 'strap-1', name: 'Polar H10'),
      ]);

      final List<SavedStrap> stored = await store.read();
      expect(stored.map((SavedStrap strap) => strap.id), <String>[
        'strap-2',
        'strap-1',
      ]);
      expect(stored.first.name, 'TICKR');

      await File(
        '${directory.path}/saved_straps.json',
      ).writeAsString('not json', flush: true);
      expect(await store.read(), isEmpty);
      expect(
        decodeSavedStraps(<Object?>[
          <String, String>{'id': 'a', 'name': 'Polar'},
          <String, String>{'id': 'a', 'name': 'Again'},
          <String, String>{'name': 'Missing id'},
        ]).map((SavedStrap strap) => strap.name),
        <String>['Polar'],
      );
      expect(
        strapListText(const <SavedStrap>[
          SavedStrap(id: 'strap-1', name: 'Polar H10'),
          SavedStrap(id: 'strap-2', name: '  '),
        ]),
        'Polar H10, strap-2',
      );
      expect(strapListText(const <SavedStrap>[]), isEmpty);
    },
  );
}
