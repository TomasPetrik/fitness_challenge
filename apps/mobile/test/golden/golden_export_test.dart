import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_device_config.dart';
import 'golden_screen_registry.dart';
import 'golden_screenshot_exporter.dart';
import 'golden_test_app.dart';

void main() {
  const String deviceId = String.fromEnvironment('GOLDEN_DEVICE');
  const String exportRoot = String.fromEnvironment('GOLDEN_EXPORT_ROOT');
  const String stamp = String.fromEnvironment('GOLDEN_STAMP');
  const String language = String.fromEnvironment(
    'GOLDEN_LANGUAGE',
    defaultValue: 'sk',
  );
  const bool fullHeight = bool.fromEnvironment(
    'GOLDEN_FULL_HEIGHT',
    defaultValue: false,
  );

  testWidgets(
    'exports screenshots for the requested devices',
    (WidgetTester tester) async {
      final List<GoldenDeviceConfig> devices = deviceId == 'all'
          ? GoldenDeviceConfig.all
          : <GoldenDeviceConfig>[GoldenDeviceConfig.byId(deviceId)];
      final Directory sandbox =
          await tester.runAsync(
                () => Directory.systemTemp.createTemp('fch-golden'),
              )
              as Directory;
      addTearDown(() async {
        debugDefaultTargetPlatformOverride = null;
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.view.resetPadding();
        tester.view.resetViewInsets();
        if (sandbox.existsSync()) {
          sandbox.deleteSync(recursive: true);
        }
      });
      await tester.runAsync(() async {
        stdout.writeln('loading fonts and local fixtures');
        await stdout.flush();
        await loadGoldenFonts(
          everyScript: language == 'ru' || language == 'ar',
        );
        await seedGoldenSandbox(sandbox);
      });
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      final BuildContext imageContext = tester.element(find.byType(SizedBox));
      await tester.runAsync(() async {
        await precacheImage(
          const AssetImage('assets/paywall/athlete.jpg'),
          imageContext,
        );
        await precacheImage(
          const AssetImage('assets/welcome/intro_still.jpg'),
          imageContext,
        );
        stdout.writeln(
          'fixtures ready, ${goldenScreenRegistry().length} screens',
        );
        await stdout.flush();
      });
      final List<GoldenShot> shots = goldenScreenRegistry();
      expect(shots, isNotEmpty);

      for (final GoldenDeviceConfig device in devices) {
        final Directory out = Directory(
          '$exportRoot/${stamp}_${device.folderName}_${language.toUpperCase()}',
        );
        final GoldenScreenshotExporter exporter = GoldenScreenshotExporter(
          device: device,
          directory: out,
          sandbox: sandbox,
          shots: shots,
          locale: const Locale(language),
          captureFullHeight: fullHeight,
        );
        final GoldenExportManifest manifest = await exporter.run(tester);
        // ignore: avoid_print
        print(manifest.summary);
        expect(manifest.successful, greaterThan(0), reason: manifest.summary);
        expect(File('${out.path}/manifest.json').existsSync(), isTrue);
        expect(File('${out.path}/summary.txt').existsSync(), isTrue);
        expect(manifest.failed, 0, reason: manifest.summary);
      }
      debugDefaultTargetPlatformOverride = null;
    },
    skip: deviceId.isEmpty || exportRoot.isEmpty || stamp.isEmpty,
    timeout: const Timeout(Duration(minutes: 20)),
  );
}
