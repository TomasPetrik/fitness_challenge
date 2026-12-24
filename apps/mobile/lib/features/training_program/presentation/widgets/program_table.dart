import 'package:flutter/material.dart';

/// Titled table that scrolls sideways when the phone is too narrow.
class ProgramTable extends StatelessWidget {
  const ProgramTable({
    required this.columns,
    required this.rows,
    this.title,
    this.note,
    super.key,
  });

  /// Longer cells, such as a list of exercises, wrap at this width.
  static const double _maximumCellWidth = 220;

  final String? title;
  final List<String> columns;
  final List<List<String>> rows;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String? title = this.title;
    final String? note = this.note;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: <Widget>[
        if (title != null) Text(title, style: text.titleMedium),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            horizontalMargin: 8,
            columnSpacing: 16,
            dataRowMinHeight: 36,
            dataRowMaxHeight: double.infinity,
            columns: <DataColumn>[
              for (final String column in columns)
                DataColumn(label: _Cell(column)),
            ],
            rows: <DataRow>[
              for (final List<String> row in rows)
                DataRow(
                  cells: <DataCell>[
                    for (final String value in row) DataCell(_Cell(value)),
                  ],
                ),
            ],
          ),
        ),
        if (note != null) Text(note, style: text.bodySmall),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: ProgramTable._maximumCellWidth,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(value),
      ),
    );
  }
}
