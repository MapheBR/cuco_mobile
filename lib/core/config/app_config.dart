import 'package:flutter/foundation.dart';

/// Build-time configuration of the CUCO app.
abstract final class AppConfig {
  /// The Android emulator reaches the host at `10.0.2.2`; the browser and
  /// desktop reach it at `localhost`. Picking the right default here avoids
  /// `net::ERR_CONNECTION_TIMED_OUT` when running on Web.
  ///
  /// Override explicitly with `--dart-define=API_BASE_URL=...`.
  /// Base URL testável por plataforma; usada por [baseUrl].
  static String baseUrlFor(bool isWeb, TargetPlatform platform) {
    if (isWeb) return 'http://localhost:3000/api/v1';
    return switch (platform) {
      TargetPlatform.android => 'http://10.0.2.2:3000/api/v1',
      _ => 'http://localhost:3000/api/v1',
    };
  }

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static final String baseUrl =
      _envBaseUrl.isEmpty ? baseUrlFor(kIsWeb, defaultTargetPlatform) : _envBaseUrl;

  static const String appName = 'CUCO';
  static const Duration requestTimeout = Duration(seconds: 10);
}
