import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fitness_challenge/app/theme/app_theme.dart';
import 'package:fitness_challenge/app/units/measurement_system_controller.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_device.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_measurement.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/domain/heart_rate_session.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/state/heart_rate_monitor_state.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/training_session/presentation/widgets/emom_session_view.dart';
import 'package:fitness_challenge/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_ring_checker.dart';
import 'golden_ring_states.dart';
import 'golden_test_app.dart';
import 'golden_test_data.dart';

/// Screen sizes in logical pixels, smallest first. The ring takes three fifths
/// of the width.
const List<(String, Size)> _displays = <(String, Size)>[
  ('320', Size(320, 568)),
  ('360', Size(360, 640)),
  ('375', Size(375, 667)),
  ('393', Size(393, 852)),
  ('432', Size(432, 963)),
  ('480', Size(480, 1040)),
  ('768', Size(768, 1024)),
];

/// The usual text size, and the largest one of the plain iPhone slider.
const List<double> _textScales = <double>[1, 1.35];

const int _columns = 6;
const double _sheetRatio = 1.25;

/// Draws every state of the training ring on every display in one language.
///
/// It writes one picture per display with all states, and a report of the texts
/// that do not fit. It needs a folder: `./scripts/export_golden.sh ring`. Each
/// language has its own test file, so they run at the same time.
void drawRingSheets(String language) {
  const String folder = String.fromEnvironment('GOLDEN_RING_ROOT');

  setUpAll(() => loadGoldenFonts(everyScript: true));

  testWidgets(
    'ring states in $language',
    (WidgetTester tester) async {
      final List<RingState> states = ringStates();
      expect(<String>{
        for (final RingState state in states) state.id,
      }, hasLength(states.length));
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final List<Map<String, Object>> sheets = <Map<String, Object>>[];
      for (final double scale in _textScales) {
        for (final (String name, Size size) in _displays) {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          sheets.add(
            await _sheet(
              tester,
              states: states,
              locale: Locale(language),
              width: size.width,
              file: '$folder/${language}_${name}_${(scale * 100).round()}',
              facts: <String, Object>{
                'language': language,
                'display': name,
                'textScale': scale,
              },
            ),
          );
        }
      }
      await tester.runAsync(
        () => File('$folder/$language.json').writeAsString(jsonEncode(sheets)),
      );
    },
    skip: folder.isEmpty,
    timeout: const Timeout(Duration(minutes: 10)),
  );
}

Future<Map<String, Object>> _sheet(
  WidgetTester tester, {
  required List<RingState> states,
  required Locale locale,
  required double width,
  required String file,
  required Map<String, Object> facts,
}) async {
  final RingChecker checker = RingChecker(tester);
  final double cellHeight = width * 3 / 5 + 96;
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder)..scale(_sheetRatio);
  final List<ui.Image> images = <ui.Image>[];
  final List<Map<String, Object>> cells = <Map<String, Object>>[];
  final GlobalKey boundary = GlobalKey();
  for (final (int index, RingState state) in states.indexed) {
    await tester.pumpWidget(
      _screen(state: state, locale: locale, boundary: boundary),
    );
    // The button fades to the color of the phase.
    await tester.pump(const Duration(milliseconds: 300));
    final Object? error = tester.takeException();
    cells.add(<String, Object>{
      'id': state.id,
      'kind': state.kind.name,
      'phase': state.phase,
      'detail': state.detail,
      'nameSize': double.parse(checker.nameSize().toStringAsFixed(1)),
      'findings': <Object>[
        for (final RingFinding finding in checker.check()) finding.toJson(),
      ],
      if (error != null) 'error': '$error'.split('\n').first,
    });
    final Rect dial = tester.getRect(checker.dial);
    final OffsetLayer layer =
        tester.renderObject(find.byKey(boundary)).debugLayer! as OffsetLayer;
    final ui.Image image = layer.toImageSync(
      Rect.fromLTWH(0, dial.top - 4, width, cellHeight),
      pixelRatio: _sheetRatio,
    );
    images.add(image);
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(
        index % _columns * width,
        index ~/ _columns * cellHeight,
        width,
        cellHeight,
      ),
      Paint(),
    );
  }
  final int rows = (states.length / _columns).ceil();
  final ui.Picture picture = recorder.endRecording();
  await tester.runAsync(() async {
    final ui.Image sheet = await picture.toImage(
      (width * _columns * _sheetRatio).round(),
      (cellHeight * rows * _sheetRatio).round(),
    );
    final ByteData? png = await sheet.toByteData(
      format: ui.ImageByteFormat.png,
    );
    await File('$file.png').writeAsBytes(png!.buffer.asUint8List());
    sheet.dispose();
  });
  picture.dispose();
  for (final ui.Image image in images) {
    image.dispose();
  }
  return <String, Object>{
    ...facts,
    'file': '${file.split('/').last}.png',
    'columns': _columns,
    'cellWidth': width,
    'cellHeight': cellHeight,
    'cells': cells,
  };
}

Widget _screen({
  required RingState state,
  required Locale locale,
  required GlobalKey boundary,
}) {
  final DateTime opened = DateTime(2026, 12, 1, 9);
  return ProviderScope(
    overrides: [
      measurementSystemProvider.overrideWith(GoldenUnits.new),
      athleteProfileProvider.overrideWith(
        () => GoldenAthlete(const AthleteProfileReady(GoldenTestData.profile)),
      ),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.dark,
      home: RepaintBoundary(
        key: boundary,
        child: Scaffold(
          body: EmomSessionView(
            timer: state.timer,
            kind: state.kind,
            plan: state.emom,
            strengthPlan: state.strength,
            strengthLoadKg: state.loadKg,
            target: state.target,
            // Three digits are the widest pulse.
            heart: HeartRateMonitorLive(
              device: const HeartRateDevice(
                id: 'strap',
                name: 'Polar H10',
                connectionStatus: HeartRateConnectionStatus.connected,
              ),
              session: const HeartRateSession.empty().add(
                HeartRateMeasurement(bpm: 188, timestamp: opened),
              ),
              connectedAt: opened,
            ),
            chartFrom: opened,
            onStartOrPause: () {},
            onReset: () {},
            onDoneSet: state.strength == null ? null : () {},
            onSkipRest: state.strength == null ? null : () {},
          ),
        ),
      ),
    ),
  );
}
