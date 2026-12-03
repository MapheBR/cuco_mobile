import 'dart:io';

import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:cuco_mobile/shared/app_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('D-09 numeros magicos da barra viram tokens sem mudar visual', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          bottomNavigationBar: AppNavigationBar(selectedIndex: 0, onDestinationSelected: (_) {}),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('app_navigation'))).height, AppSpacing.xxl * 2);
    expect(find.text('Início'), findsOneWidget);
    expect(find.text('Escalas'), findsOneWidget);
    expect(find.text('Trocas'), findsOneWidget);
    expect(find.text('Perfil'), findsOneWidget);

    final source = File('lib/shared/app_navigation_bar.dart').readAsStringSync();
    expect(source, isNot(contains('height: 64')));
    expect(source, isNot(contains('size: 22')));
    expect(source, isNot(contains('height: 2')));
    expect(source, isNot(contains('fontSize: 11')));
  });
}
