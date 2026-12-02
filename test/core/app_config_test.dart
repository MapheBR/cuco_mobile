import 'package:cuco_mobile/core/config/app_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Web usa localhost mesmo com defaultTargetPlatform Android', () {
    expect(
      AppConfig.baseUrlFor(true, TargetPlatform.android),
      'http://localhost:3000/api/v1',
    );
  });

  test('Emulador Android usa 10.0.2.2', () {
    expect(
      AppConfig.baseUrlFor(false, TargetPlatform.android),
      'http://10.0.2.2:3000/api/v1',
    );
  });

  test('Desktop usa localhost', () {
    for (final platform in [
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.macOS,
    ]) {
      expect(
        AppConfig.baseUrlFor(false, platform),
        'http://localhost:3000/api/v1',
      );
    }
  });

  test('Simulador iOS usa localhost', () {
    expect(
      AppConfig.baseUrlFor(false, TargetPlatform.iOS),
      'http://localhost:3000/api/v1',
    );
  });
}
