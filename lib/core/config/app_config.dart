/// Build-time configuration of the CUCO app.
abstract final class AppConfig {
  /// Override with `--dart-define=API_BASE_URL=...`.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api/v1',
  );

  static const String appName = 'CUCO';
  static const Duration requestTimeout = Duration(seconds: 10);
}
