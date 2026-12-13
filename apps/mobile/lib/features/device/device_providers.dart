import 'package:fitness_challenge/features/device/data/device_installation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

final installationIdProvider = FutureProvider<String>((Ref ref) {
  return DeviceInstallation().resolve();
});

final appVersionProvider = FutureProvider<String>((Ref ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version} (${info.buildNumber})';
});
