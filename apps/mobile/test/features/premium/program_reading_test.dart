import 'dart:io';

import 'package:fitness_challenge/features/premium/data/program_reading_store.dart';
import 'package:fitness_challenge/features/premium/domain/program_reading.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const List<String> parts = <String>['1.1', '1.2', '1.3'];

  test('reading goes on at the opened part, then at the next unread', () {
    const ProgramReading fresh = ProgramReading();
    expect(fresh.nextUnread(parts), '1.1');
    final ProgramReading opened = fresh.at('1.2', 1);
    expect(opened.nextUnread(parts), '1.2');
    expect(opened.withRead(<String>['1.2']).nextUnread(parts), '1.3');
    // Skipped parts come after the end.
    expect(opened.withRead(<String>['1.2', '1.3']).nextUnread(parts), '1.1');
    expect(opened.withRead(parts).nextUnread(parts), isNull);
    // The part is not in the program any more.
    expect(fresh.at('9.9', 0).nextUnread(parts), '1.1');
  });

  test(
    'the marks survive a restart and are deleted with the account',
    () async {
      final Directory directory = await Directory.systemTemp.createTemp();
      addTearDown(() => directory.delete(recursive: true));
      ProgramReadingStore open() => ProgramReadingStore(() async => directory);

      final ProgramReadingStore store = open();
      expect(await store.load(), isEmpty);
      // Quick calls share one write, which keeps the latest state.
      final List<Future<void>> writes = <Future<void>>[
        for (var page = 0; page < 5; page++)
          store.save(<String, ProgramReading>{
            'a': ProgramReading(
              read: const <String>{'1.1'},
              partId: '1.2',
              partPage: page,
            ),
          }),
      ];
      await Future.wait(writes);
      final ProgramReading loaded = (await open().load())['a']!;
      expect(loaded.read, <String>{'1.1'});
      expect(loaded.partId, '1.2');
      expect(loaded.partPage, 4);

      await store.delete();
      expect(await open().load(), isEmpty);
      File('${directory.path}/program_reading.json').writeAsStringSync('{oops');
      expect(await open().load(), isEmpty);
    },
  );
}
