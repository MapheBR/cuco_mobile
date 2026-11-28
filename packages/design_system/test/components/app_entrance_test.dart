import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

void main() {
  group('AppEntrance', () {
    testWidgets('com movimento reduzido devolve o filho sem animação', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: wrap(const AppEntrance(child: Text('conteúdo'))),
        ),
      );

      expect(find.text('conteúdo'), findsOneWidget);
      expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
    });

    testWidgets('entra com fade e termina opaco', (tester) async {
      await tester.pumpWidget(wrap(const AppEntrance(child: Text('conteúdo'))));

      expect(find.byType(TweenAnimationBuilder<double>), findsOneWidget);
      await tester.pumpAndSettle();

      final opacity = tester.widget<Opacity>(
        find.ancestor(
          of: find.text('conteúdo'),
          matching: find.byType(Opacity),
        ),
      );
      expect(opacity.opacity, 1);
    });
  });
}
