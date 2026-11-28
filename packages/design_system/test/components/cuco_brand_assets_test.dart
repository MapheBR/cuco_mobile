import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

/// Reads the asset path of the [Image] rendered inside [finder].
String _assetOf(WidgetTester tester, Finder finder) {
  final image = tester.widget<Image>(
    find.descendant(of: finder, matching: find.byType(Image)),
  );
  return (image.image as AssetImage).assetName;
}

void main() {
  group('Marca CUCO', () {
    testWidgets('CucoLogoImage usa a arte oficial para fundo escuro', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const CucoLogoImage(width: 200, onDark: true)),
      );

      expect(
        _assetOf(tester, find.byType(CucoLogoImage)),
        CucoBrandAssets.logoOnDark,
      );
      expect(tester.getSize(find.byType(CucoLogoImage)).width, 200);
      expect(
        tester.getSize(find.byType(CucoLogoImage)).height,
        closeTo(200 / CucoBrandAssets.logoAspectRatio, 0.01),
      );
    });

    testWidgets('CucoLogoImage troca para a variante clara', (tester) async {
      await tester.pumpWidget(
        wrap(const CucoLogoImage(width: 120, onDark: false)),
      );

      expect(
        _assetOf(tester, find.byType(CucoLogoImage)),
        CucoBrandAssets.logoOnLight,
      );
    });

    testWidgets('CucoLockup repassa a largura e a variante', (tester) async {
      await tester.pumpWidget(wrap(const CucoLockup(width: 240, onDark: true)));

      expect(
        _assetOf(tester, find.byType(CucoLockup)),
        CucoBrandAssets.logoOnDark,
      );
      expect(tester.getSize(find.byType(CucoLockup)).width, 240);
    });

    testWidgets('CucoWordmark usa a altura pedida como cap height', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const CucoWordmark(fontSize: 20, onDark: true)),
      );

      expect(
        _assetOf(tester, find.byType(CucoWordmark)),
        CucoBrandAssets.wordmarkOnDark,
      );
      expect(tester.getSize(find.byType(CucoWordmark)).height, 20);
      expect(
        tester.getSize(find.byType(CucoWordmark)).width,
        closeTo(20 * CucoBrandAssets.wordmarkAspectRatio, 0.01),
      );
    });

    testWidgets('CucoMarkImage usa a arte do pássaro por variante', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const CucoMarkImage(height: 30, onDark: false)),
      );

      expect(
        _assetOf(tester, find.byType(CucoMarkImage)),
        CucoBrandAssets.markOnLight,
      );
      expect(tester.getSize(find.byType(CucoMarkImage)).height, 30);
    });
  });
}
