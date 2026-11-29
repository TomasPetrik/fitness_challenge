import 'dart:convert';
import 'dart:typed_data';

import 'package:fitness_challenge/features/history/domain/saved_training.dart';

enum TrainingExportFormat { fit, tcx, csv }

Uint8List encodeTrainingExport(
  SavedTraining training,
  TrainingExportFormat format,
) {
  return switch (format) {
    TrainingExportFormat.csv => Uint8List.fromList(
      utf8.encode(encodeTrainingCsv(training)),
    ),
    TrainingExportFormat.tcx => Uint8List.fromList(
      utf8.encode(encodeTrainingTcx(training)),
    ),
    TrainingExportFormat.fit => encodeTrainingFit(training),
  };
}

String exportFileName(SavedTraining training, TrainingExportFormat format) {
  final stamp = training.startedAt.toUtc().toIso8601String().replaceAll(
    ':',
    '-',
  );
  final extension = switch (format) {
    TrainingExportFormat.fit => 'fit',
    TrainingExportFormat.tcx => 'tcx',
    TrainingExportFormat.csv => 'csv',
  };
  return 'heart-rate-$stamp.$extension';
}

String exportMimeType(TrainingExportFormat format) {
  return switch (format) {
    TrainingExportFormat.fit => 'application/vnd.ant.fit',
    TrainingExportFormat.tcx => 'application/vnd.garmin.tcx+xml',
    TrainingExportFormat.csv => 'text/csv',
  };
}

/// Table of time and heart rate. Garmin and Polar both open this as a sheet.
String encodeTrainingCsv(SavedTraining training) {
  final buffer = StringBuffer('timestamp,elapsed_seconds,heart_rate_bpm\n');
  for (final sample in training.samples) {
    final elapsed = sample.timestamp.difference(training.startedAt).inSeconds;
    buffer.writeln(
      '${sample.timestamp.toUtc().toIso8601String()},$elapsed,${sample.bpm}',
    );
  }
  return buffer.toString();
}

/// Garmin Training Center XML. Polar Flow and Garmin Connect import the track.
String encodeTrainingTcx(SavedTraining training) {
  final started = training.startedAt.toUtc().toIso8601String();
  final seconds = training.duration.inMilliseconds / 1000;
  final points = StringBuffer();
  for (final sample in training.samples) {
    points.writeln(
      '<Trackpoint>'
      '<Time>${sample.timestamp.toUtc().toIso8601String()}</Time>'
      '<HeartRateBpm><Value>${sample.bpm}</Value></HeartRateBpm>'
      '</Trackpoint>',
    );
  }
  return '''
<?xml version="1.0" encoding="UTF-8"?>
<TrainingCenterDatabase xmlns="http://www.garmin.com/xmlschemas/TrainingCenterDatabase/v2">
  <Activities>
    <Activity Sport="Other">
      <Id>$started</Id>
      <Lap StartTime="$started">
        <TotalTimeSeconds>$seconds</TotalTimeSeconds>
        <DistanceMeters>0</DistanceMeters>
        <Intensity>Active</Intensity>
        <TriggerMethod>Manual</TriggerMethod>
        <Track>
          $points
        </Track>
      </Lap>
    </Activity>
  </Activities>
</TrainingCenterDatabase>
''';
}

/// Minimal FIT activity file. Both Garmin and Polar import heart-rate records.
Uint8List encodeTrainingFit(SavedTraining training) {
  final messages = BytesBuilder(copy: false);
  final started = _fitStamp(training.startedAt);
  final ended = _fitStamp(training.endedAt);
  final elapsedMs = training.duration.inMilliseconds;
  final average = training.averageBpm ?? 0;
  final maximum = training.maxBpm ?? 0;

  _definition(
    messages,
    local: 0,
    global: 0,
    fields: const <_FitField>[
      _FitField(0, 1, 0x00),
      _FitField(1, 2, 0x84),
      _FitField(2, 2, 0x84),
      _FitField(4, 4, 0x86),
    ],
  );
  _data(
    messages,
    local: 0,
    values: <int>[4, ..._u16(255), ..._u16(1), ..._u32(started)],
  );

  _definition(
    messages,
    local: 1,
    global: 21,
    fields: const <_FitField>[
      _FitField(253, 4, 0x86),
      _FitField(0, 1, 0x00),
      _FitField(1, 1, 0x00),
    ],
  );
  _data(messages, local: 1, values: <int>[..._u32(started), 0, 0]);

  _definition(
    messages,
    local: 2,
    global: 20,
    fields: const <_FitField>[_FitField(253, 4, 0x86), _FitField(3, 1, 0x02)],
  );
  for (final sample in training.samples) {
    final bpm = sample.bpm.clamp(0, 255);
    _data(
      messages,
      local: 2,
      values: <int>[..._u32(_fitStamp(sample.timestamp)), bpm],
    );
  }

  _data(messages, local: 1, values: <int>[..._u32(ended), 0, 1]);

  _definition(
    messages,
    local: 3,
    global: 19,
    fields: const <_FitField>[
      _FitField(253, 4, 0x86),
      _FitField(2, 4, 0x86),
      _FitField(7, 4, 0x86),
      _FitField(8, 4, 0x86),
    ],
  );
  _data(
    messages,
    local: 3,
    values: <int>[
      ..._u32(ended),
      ..._u32(started),
      ..._u32(elapsedMs),
      ..._u32(elapsedMs),
    ],
  );

  _definition(
    messages,
    local: 4,
    global: 18,
    fields: const <_FitField>[
      _FitField(253, 4, 0x86),
      _FitField(2, 4, 0x86),
      _FitField(5, 1, 0x00),
      _FitField(7, 4, 0x86),
      _FitField(8, 4, 0x86),
      _FitField(16, 1, 0x02),
      _FitField(17, 1, 0x02),
    ],
  );
  _data(
    messages,
    local: 4,
    values: <int>[
      ..._u32(ended),
      ..._u32(started),
      10,
      ..._u32(elapsedMs),
      ..._u32(elapsedMs),
      average.clamp(0, 255),
      maximum.clamp(0, 255),
    ],
  );

  _definition(
    messages,
    local: 5,
    global: 34,
    fields: const <_FitField>[
      _FitField(253, 4, 0x86),
      _FitField(0, 4, 0x86),
      _FitField(1, 2, 0x84),
      _FitField(2, 1, 0x00),
    ],
  );
  _data(
    messages,
    local: 5,
    values: <int>[..._u32(ended), ..._u32(elapsedMs), ..._u16(1), 0],
  );

  final body = messages.toBytes();
  final header = BytesBuilder(copy: false);
  header.addByte(14);
  header.addByte(0x20);
  header.add(_u16(2132));
  header.add(_u32(body.length));
  header.add(<int>[0x2E, 0x46, 0x49, 0x54]);
  final headerBytes = header.toBytes();
  final headerCrc = _fitCrc(headerBytes);
  final file = BytesBuilder(copy: false)
    ..add(headerBytes)
    ..add(_u16(headerCrc))
    ..add(body);
  final fileBytes = file.toBytes();
  final fileCrc = _fitCrc(fileBytes);
  return Uint8List.fromList(<int>[...fileBytes, ..._u16(fileCrc)]);
}

final class _FitField {
  const _FitField(this.number, this.size, this.baseType);

  final int number;
  final int size;
  final int baseType;
}

void _definition(
  BytesBuilder out, {
  required int local,
  required int global,
  required List<_FitField> fields,
}) {
  out
    ..addByte(0x40 | local)
    ..addByte(0)
    ..addByte(0)
    ..add(_u16(global))
    ..addByte(fields.length);
  for (final field in fields) {
    out
      ..addByte(field.number)
      ..addByte(field.size)
      ..addByte(field.baseType);
  }
}

void _data(BytesBuilder out, {required int local, required List<int> values}) {
  out
    ..addByte(local)
    ..add(values);
}

List<int> _u16(int value) {
  return <int>[value & 0xFF, (value >> 8) & 0xFF];
}

List<int> _u32(int value) {
  return <int>[
    value & 0xFF,
    (value >> 8) & 0xFF,
    (value >> 16) & 0xFF,
    (value >> 24) & 0xFF,
  ];
}

int _fitStamp(DateTime time) {
  final epoch = DateTime.utc(1989, 12, 31);
  return time.toUtc().difference(epoch).inSeconds;
}

const List<int> _crcTable = <int>[
  0x0000,
  0xCC01,
  0xD801,
  0x1400,
  0xF001,
  0x3C00,
  0x2800,
  0xE401,
  0xA001,
  0x6C00,
  0x7800,
  0xB401,
  0x5000,
  0x9C01,
  0x8801,
  0x4400,
];

int _fitCrc(List<int> bytes) {
  var crc = 0;
  for (final byte in bytes) {
    var tmp = _crcTable[crc & 0xF];
    crc = (crc >> 4) & 0x0FFF;
    crc = crc ^ tmp ^ _crcTable[byte & 0xF];
    tmp = _crcTable[crc & 0xF];
    crc = (crc >> 4) & 0x0FFF;
    crc = crc ^ tmp ^ _crcTable[(byte >> 4) & 0xF];
  }
  return crc;
}
