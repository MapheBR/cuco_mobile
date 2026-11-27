import 'package:flutter/foundation.dart';

/// Build-time configuration of the CUCO app.
abstract final class AppConfig {
  /// The Android emulator reaches the host at `10.0.2.2`; the browser and
  /// desktop reach it at `localhost`. Picking the right default here avoids
  /// `net::ERR_CONNECTION_TIMED_OUT` when running on Web.
  ///
  /// Override explicitly with `--dart-define=API_BASE_URL=...`.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: kIsWeb
        ? 'http://localhost:3000/api/v1'
        : 'http://10.0.2.2:3000/api/v1',
  );

  static const String appName = 'CUCO';
  static const Duration requestTimeout = Duration(seconds: 10);
}
