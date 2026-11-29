import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dev and prod share the API until production is split', () {
    final dev = AppConfig.parse('dev');
    final prod = AppConfig.parse('prod');

    expect(dev.environment, AppEnvironment.dev);
    expect(prod.environment, AppEnvironment.prod);
    expect(dev.apiBaseUrl, prod.apiBaseUrl);
    expect(dev.apiBaseUrl, AppConfig.sharedApiBaseUrl);
  });

  test('an unknown environment name is rejected', () {
    expect(() => AppConfig.parse('staging'), throwsArgumentError);
  });
}
