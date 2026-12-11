enum AppEnvironment { dev, prod }

/// Which backend this build talks to.
///
/// Dev and prod still share one API. Change [sharedApiBaseUrl] per
/// environment when production is split out.
final class AppConfig {
  const AppConfig({required this.environment, required this.apiBaseUrl});

  final AppEnvironment environment;
  final String apiBaseUrl;

  static const String sharedApiBaseUrl = 'https://fitness.petrixon.com';

  static final AppConfig current = parse(
    const String.fromEnvironment('APP_ENV', defaultValue: 'dev'),
  );

  static AppConfig parse(String name) {
    switch (name) {
      case 'dev':
        return const AppConfig(
          environment: AppEnvironment.dev,
          apiBaseUrl: sharedApiBaseUrl,
        );
      case 'prod':
        return const AppConfig(
          environment: AppEnvironment.prod,
          apiBaseUrl: sharedApiBaseUrl,
        );
      default:
        throw ArgumentError.value(name, 'APP_ENV', 'use dev or prod');
    }
  }
}
