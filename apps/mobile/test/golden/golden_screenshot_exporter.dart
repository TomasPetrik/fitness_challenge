import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_device_config.dart';
import 'golden_screen_registry.dart';
import 'golden_test_app.dart';

class GoldenShotResult {
  const GoldenShotResult({
    required this.id,
    required this.title,
    required this.group,
    required this.file,
    required this.success,
    this.width,
    this.height,
    this.error,
  });

  final String id;
  final String title;
  final String group;
  final String file;
  final bool success;
  final int? width;
  final int? height;
  final String? error;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'screen': title,
      'state': group,
      'file': file,
      'success': success,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (error != null) 'error': error,
    };
  }
}

class GoldenExportManifest {
  GoldenExportManifest({
    required this.generatedAt,
    required this.device,
    required this.results,
  });

  final DateTime generatedAt;
  final GoldenDeviceConfig device;
  final List<GoldenShotResult> results;

  int get successful =>
      results.where((GoldenShotResult row) => row.success).length;

  int get failed => results.length - successful;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'generatedAt': generatedAt.toIso8601String(),
      'device': device.displayName,
      'deviceId': device.id,
      'platform': device.platform.name,
      'physicalResolution': <String, Object>{
        'width': device.physicalWidth,
        'height': device.physicalHeight,
      },
      'logicalResolution': <String, Object>{
        'width': device.logicalWidth,
        'height': device.logicalHeight,
      },
      'devicePixelRatio': device.devicePixelRatio,
      'safeArea': <String, Object>{
        'top': device.safeTop,
        'bottom': device.safeBottom,
      },
      'orientation': 'portrait',
      'specNote': device.specNote,
      'successful': successful,
      'failed': failed,
      'screenshots': <Map<String, Object?>>[
        for (final GoldenShotResult row in results) row.toJson(),
      ],
    };
  }

  String get summary {
    final String status = failed == 0 ? 'SUCCESS' : 'PARTIAL';
    final StringBuffer buffer = StringBuffer()
      ..writeln('GOLDEN SCREENSHOT EXPORT')
      ..writeln()
      ..writeln('Device: ${device.displayName}')
      ..writeln('Physical: ${device.physicalWidth} x ${device.physicalHeight}')
      ..writeln('Logical: ${device.logicalWidth} x ${device.logicalHeight}')
      ..writeln('Device pixel ratio: ${device.devicePixelRatio}')
      ..writeln('Generated: ${generatedAt.toIso8601String()}')
      ..writeln()
      ..writeln('Total screens: ${results.length}')
      ..writeln('Successful: $successful')
      ..writeln('Failed: $failed')
      ..writeln()
      ..writeln('Status: $status');
    if (failed > 0) {
      buffer
        ..writeln()
        ..writeln('Failed screens:');
      for (final GoldenShotResult row in results) {
        if (row.success) {
          continue;
        }
        buffer.writeln('- ${row.id}: ${row.error}');
      }
    }
    return buffer.toString();
  }
}

class GoldenScreenshotExporter {
  GoldenScreenshotExporter({
    required this.device,
    required this.directory,
    required this.sandbox,
    required this.shots,
    this.locale = const Locale('sk'),
    this.captureFullHeight = false,
  });

  final GoldenDeviceConfig device;
  final Directory directory;
  final Directory sandbox;
  final List<GoldenShot> shots;
  final Locale locale;

  /// When true, scrollable screens also get a tall PNG with the full content.
  final bool captureFullHeight;

  Future<GoldenExportManifest> run(WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = device.platform;
    final List<GoldenShotResult> results = <GoldenShotResult>[];
    var index = 0;
    for (final GoldenShot shot in shots) {
      index += 1;
      await _log(tester, '${device.id} $index/${shots.length} ${shot.id}');
      results.addAll(await _exportShot(tester, shot));
    }
    await _reset(tester);
    final GoldenExportManifest manifest = GoldenExportManifest(
      generatedAt: DateTime.now(),
      device: device,
      results: results,
    );
    await tester.runAsync(() async {
      await directory.create(recursive: true);
      await File('${directory.path}/manifest.json').writeAsString(
        const JsonEncoder.withIndent('  ').convert(manifest.toJson()),
      );
      await File(
        '${directory.path}/summary.txt',
      ).writeAsString(manifest.summary);
    });
    debugDefaultTargetPlatformOverride = null;
    await _log(
      tester,
      '${device.id} done ${manifest.successful} ok, ${manifest.failed} failed',
    );
    return manifest;
  }

  Future<List<GoldenShotResult>> _exportShot(
    WidgetTester tester,
    GoldenShot shot,
  ) async {
    final List<GoldenShotResult> rows = <GoldenShotResult>[];
    try {
      await _applyView(tester, keyboard: shot.keyboard);
      if (shot.speedFitIntroSeen != null) {
        final bool seen = shot.speedFitIntroSeen!;
        await tester.runAsync(() => setSpeedFitIntroSeen(sandbox, seen));
      }
      await tester.pumpWidget(
        goldenTestApp(shot: shot, sandbox: sandbox, locale: locale),
      );
      await _settle(tester);
      if (shot.opensSetup) {
        await waitForGoldenSessionSetup(tester);
      }
      final GoldenPrepare? prepare = shot.prepare;
      if (prepare != null) {
        await prepare(tester);
        await tester.pump();
      }
      rows.add(await _writeCapture(tester, shot, shot.id, shot.folder));
      if (captureFullHeight) {
        final double? extra = _primaryVerticalScrollExtent(tester);
        if (extra != null) {
          final double fullLogicalHeight = device.logicalHeight + extra;
          try {
            await _applyView(
              tester,
              keyboard: shot.keyboard,
              logicalHeight: fullLogicalHeight,
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 200));
            final int fullHeightPx =
                (fullLogicalHeight * device.devicePixelRatio).round();
            rows.add(
              await _writeCapture(
                tester,
                shot,
                '${shot.id}_full',
                'states',
                expectedHeight: fullHeightPx,
              ),
            );
          } finally {
            await _applyView(tester, keyboard: shot.keyboard);
            await tester.pump();
          }
        }
      }
      if (shot.scroll) {
        final bool moved = await _scrollToEnd(tester);
        if (moved) {
          rows.add(
            await _writeCapture(tester, shot, '${shot.id}_scrolled', 'states'),
          );
        }
      }
      final String? leaked = _drain(tester);
      if (leaked != null && rows.isNotEmpty && rows.last.success) {
        rows[rows.length - 1] = GoldenShotResult(
          id: rows.last.id,
          title: rows.last.title,
          group: rows.last.group,
          file: rows.last.file,
          success: true,
          width: rows.last.width,
          height: rows.last.height,
          error: 'warning: $leaked',
        );
      }
    } on Object catch (error) {
      rows.add(
        GoldenShotResult(
          id: shot.id,
          title: shot.title,
          group: shot.folder,
          file: '${shot.folder}/${shot.id}.png',
          success: false,
          error: '$error'.split('\n').first,
        ),
      );
      await _reset(tester);
    }
    return rows;
  }

  Future<GoldenShotResult> _writeCapture(
    WidgetTester tester,
    GoldenShot shot,
    String id,
    String folder, {
    int? expectedWidth,
    int? expectedHeight,
  }) async {
    final Uint8List bytes = await _capture(tester);
    final ({int width, int height}) size = _pngSize(bytes);
    final int widthTarget = expectedWidth ?? device.exportWidth;
    final int heightTarget = expectedHeight ?? device.exportHeight;
    final bool dimensionsOk =
        (size.width - widthTarget).abs() <= 2 &&
        (size.height - heightTarget).abs() <= 2;
    final String relative = '$folder/$id.png';
    final File file = File('${directory.path}/$relative');
    await tester.runAsync(() async {
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
    });
    return GoldenShotResult(
      id: id,
      title: shot.title,
      group: folder,
      file: relative,
      success: dimensionsOk,
      width: size.width,
      height: size.height,
      error: dimensionsOk
          ? null
          : 'PNG is ${size.width}x${size.height}, expected ${widthTarget}x${heightTarget}',
    );
  }

  Future<Uint8List> _capture(WidgetTester tester) async {
    await tester.pump();
    final RenderRepaintBoundary boundary = tester
        .renderObject<RenderRepaintBoundary>(find.byKey(goldenRootKey));
    if (boundary.debugNeedsPaint) {
      await tester.pump();
    }
    final OffsetLayer layer = boundary.debugLayer! as OffsetLayer;
    final Future<ui.Image> imageFuture = layer.toImage(
      boundary.paintBounds,
      pixelRatio: device.devicePixelRatio,
    );
    final Uint8List? bytes = await tester.runAsync<Uint8List?>(() async {
      final ui.Image image = await imageFuture;
      try {
        final ByteData? data = await image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        return data?.buffer.asUint8List();
      } finally {
        image.dispose();
      }
    });
    if (bytes == null) {
      throw StateError('PNG encoder returned no bytes for ${boundary.size}');
    }
    return bytes;
  }

  double? _primaryVerticalScrollExtent(WidgetTester tester) {
    ScrollPosition? best;
    for (final Element element in find.byType(Scrollable).evaluate()) {
      final ScrollableState state =
          (element as StatefulElement).state as ScrollableState;
      final ScrollPosition position = state.position;
      if (position.axis != Axis.vertical || position.maxScrollExtent < 48) {
        continue;
      }
      if (best == null || position.maxScrollExtent > best.maxScrollExtent) {
        best = position;
      }
    }
    if (best == null) {
      return null;
    }
    return best.maxScrollExtent;
  }

  Future<bool> _scrollToEnd(WidgetTester tester) async {
    final Iterable<Element> elements = find.byType(Scrollable).evaluate();
    for (final Element element in elements) {
      final ScrollableState state =
          (element as StatefulElement).state as ScrollableState;
      final ScrollPosition position = state.position;
      if (position.axis != Axis.vertical || position.maxScrollExtent < 48) {
        continue;
      }
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      return true;
    }
    return false;
  }

  Future<void> _applyView(
    WidgetTester tester, {
    required bool keyboard,
    double? logicalHeight,
  }) async {
    final double ratio = device.devicePixelRatio;
    final double height = logicalHeight ?? device.logicalHeight;
    tester.view.devicePixelRatio = ratio;
    tester.view.physicalSize = Size(device.physicalWidth, height * ratio);
    final FakeViewPadding padding = FakeViewPadding(
      top: device.safeTop * ratio,
      bottom: device.safeBottom * ratio,
    );
    tester.view.padding = padding;
    tester.view.viewPadding = padding;
    tester.view.viewInsets = keyboard
        ? FakeViewPadding(bottom: device.keyboardInset * ratio)
        : const FakeViewPadding();
  }

  Future<void> _log(WidgetTester tester, String message) async {
    await tester.runAsync(() async {
      stdout.writeln(message);
      await stdout.flush();
    });
  }

  Future<void> _settle(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(() async {
      for (final Element element in find.byType(Image).evaluate()) {
        final Image image = element.widget as Image;
        await precacheImage(image.image, element);
      }
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  Future<void> _reset(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    _drain(tester);
  }

  String? _drain(WidgetTester tester) {
    final StringBuffer buffer = StringBuffer();
    Object? error = tester.takeException();
    while (error != null) {
      buffer.writeln(error);
      error = tester.takeException();
    }
    final String text = buffer.toString().trim();
    if (text.isEmpty) {
      return null;
    }
    return text;
  }

  ({int width, int height}) _pngSize(Uint8List bytes) {
    if (bytes.length < 24) {
      throw StateError('PNG is shorter than a header');
    }
    final ByteData data = ByteData.sublistView(bytes);
    return (width: data.getUint32(16), height: data.getUint32(20));
  }
}
