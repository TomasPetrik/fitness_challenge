import 'package:fitness_challenge/features/account/domain/training_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses plan json', () {
    final TrainingPlanDocument? doc = TrainingPlanDocument.fromJson(<String, Object?>{
      'title': 'Profesionál',
      'license': 'Licencované pre a@b.cz',
      'chapters': <Map<String, Object?>>[
        <String, Object?>{
          'id': 'intro',
          'title': 'Úvod',
          'group': 0,
          'start_page': 0,
          'page_count': 1,
        },
      ],
      'pages': <Map<String, Object?>>[
        <String, Object?>{
          'blocks': <Map<String, Object?>>[
            <String, Object?>{'type': 'heading', 'level': 1, 'text': 'Úvod'},
            <String, Object?>{
              'type': 'table',
              'columns': <String>['A'],
              'rows': <List<String>>[<String>['1']],
            },
          ],
        },
      ],
    });
    expect(doc, isNotNull);
    expect(doc!.pages.single.blocks, hasLength(2));
    expect(doc.pages.single.blocks.last.type, 'table');
  });
}