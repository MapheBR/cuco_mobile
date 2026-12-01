import 'package:cuco_mobile/main.dart';
import 'package:cuco_mobile/shared/app_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => appSession.value = null);

  testWidgets('deep link /profile sem sessao redireciona para o login', (
    tester,
  ) async {
    appSession.value = null;
    await tester.pumpWidget(const CucoApp(initialRoute: '/profile'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login_email')), findsOneWidget);
    expect(find.text('Olá, Ana'), findsNothing);
  });

  testWidgets('deep link /shift-detail sem sessao redireciona para o login', (
    tester,
  ) async {
    appSession.value = null;
    await tester.pumpWidget(const CucoApp(initialRoute: '/shift-detail'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login_email')), findsOneWidget);
  });

  testWidgets('deep link /home sem sessao redireciona para o login', (
    tester,
  ) async {
    appSession.value = null;
    await tester.pumpWidget(const CucoApp(initialRoute: '/home'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login_email')), findsOneWidget);
  });
}
