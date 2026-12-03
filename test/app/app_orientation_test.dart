import 'package:fitness_challenge/app/app_orientation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final List<List<String>> requested = <List<String>>[];

  setUp(() {
    requested.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (
          MethodCall call,
        ) async {
          if (call.method == 'SystemChrome.setPreferredOrientations') {
            requested.add((call.arguments as List<Object?>).cast<String>());
          }
          return null;
        });
    return AppOrientation.lockPortrait();
  });

  tearDown(() async {
    await AppOrientation.lockPortrait();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
    await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  });

  test('the app stays portrait until a full-screen chart opens', () async {
    requested.clear();

    await AppOrientation.enterChart();
    expect(AppOrientation.chartIsOpen, isTrue);
    await AppOrientation.leaveChart();
    await AppOrientation.leaveChart();
    expect(AppOrientation.chartIsOpen, isFalse);
    await AppOrientation.reapply();

    expect(requested, <List<String>>[
      <String>[
        'DeviceOrientation.landscapeLeft',
        'DeviceOrientation.landscapeRight',
      ],
      <String>['DeviceOrientation.portraitUp'],
      <String>['DeviceOrientation.portraitUp'],
      <String>['DeviceOrientation.portraitUp'],
    ]);
  });
}
