import 'dart:async';

import 'package:fitness_challenge/features/timer/data/training_runtime.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.petrixon.fch/training_runtime');
  final log = <Map<String, Object?>>[];

  setUp(() async {
    log.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
          if (call.method == 'setKeepScreenOn') {
            log.add(Map<String, Object?>.from(call.arguments as Map));
            return null;
          }
          return null;
        });
    final runtime = TrainingRuntime.instance;
    runtime.setLifecycle(AppLifecycleState.resumed);
    await runtime.syncKeepScreenOn(running: false);
    log.clear();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('keep screen on while timer runs in foreground', () async {
    final runtime = TrainingRuntime.instance;
    runtime.setLifecycle(AppLifecycleState.resumed);

    await runtime.syncKeepScreenOn(running: true);

    expect(log, <Map<String, Object?>>[
      const <String, bool>{'enabled': true},
    ]);
  });

  test('release keep screen on when paused', () async {
    final runtime = TrainingRuntime.instance;
    runtime.setLifecycle(AppLifecycleState.resumed);

    await runtime.syncKeepScreenOn(running: true);
    await runtime.syncKeepScreenOn(running: false);

    expect(log.last, const <String, bool>{'enabled': false});
  });

  test(
    'release hits the platform even when Dart already thinks it is off',
    () async {
      final runtime = TrainingRuntime.instance;
      runtime.setLifecycle(AppLifecycleState.resumed);
      await runtime.syncKeepScreenOn(running: false);
      log.clear();

      await runtime.syncKeepScreenOn(running: false);

      expect(log, <Map<String, Object?>>[
        const <String, bool>{'enabled': false},
      ]);
    },
  );

  test('release keep screen on when app leaves foreground', () async {
    final runtime = TrainingRuntime.instance;
    runtime.setLifecycle(AppLifecycleState.resumed);
    await runtime.syncKeepScreenOn(running: true);
    log.clear();

    runtime.setLifecycle(AppLifecycleState.paused);
    await Future<void>.delayed(Duration.zero);

    expect(log, <Map<String, Object?>>[
      const <String, bool>{'enabled': false},
    ]);
  });

  test('restore keep screen on when app resumes a running timer', () async {
    final runtime = TrainingRuntime.instance;
    runtime.setLifecycle(AppLifecycleState.resumed);
    await runtime.syncKeepScreenOn(running: true);
    runtime.setLifecycle(AppLifecycleState.paused);
    await Future<void>.delayed(Duration.zero);
    log.clear();

    runtime.setLifecycle(AppLifecycleState.resumed);
    await Future<void>.delayed(Duration.zero);

    expect(log, <Map<String, Object?>>[
      const <String, bool>{'enabled': true},
    ]);
  });

  test('a late enable cannot keep the screen on after release', () async {
    final Completer<void> enableGate = Completer<void>();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
          if (call.method == 'setKeepScreenOn') {
            final Map<String, Object?> args = Map<String, Object?>.from(
              call.arguments as Map,
            );
            log.add(args);
            if (args['enabled'] == true) {
              await enableGate.future;
            }
            return null;
          }
          return null;
        });

    final runtime = TrainingRuntime.instance;
    runtime.setLifecycle(AppLifecycleState.resumed);
    final Future<void> enabling = runtime.syncKeepScreenOn(running: true);
    await Future<void>.delayed(Duration.zero);
    final Future<void> releasing = runtime.syncKeepScreenOn(running: false);
    enableGate.complete();
    await enabling;
    await releasing;

    expect(log.last, const <String, bool>{'enabled': false});
  });

  test('stopping the runtime releases keep screen on', () async {
    final runtime = TrainingRuntime.instance;
    runtime.setLifecycle(AppLifecycleState.resumed);
    await runtime.syncKeepScreenOn(running: true);
    log.clear();

    await runtime.stop();

    expect(log, <Map<String, Object?>>[
      const <String, bool>{'enabled': false},
    ]);
  });
}
