import 'package:cuco_mobile/data/services/preferences_storage.dart';
import 'package:cuco_mobile/data/services/session_storage.dart';
import 'package:cuco_mobile/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// E2E do fluxo crítico com o MockServer real (sem fakes de API).
/// Pré-requisito: `cd mock_server && npm start`.
///
/// Roda em `flutter-tester`: storages em memória evitam dependência de
/// canais nativos; o fluxo HTTP continua indo até o MockServer.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('login -> home -> registrar ponto', (tester) async {
    await app.main(
      sessionStorage: InMemorySessionStorage(),
      preferencesStorage: InMemoryPreferencesStorage(),
    );
    await tester.pumpAndSettle();

    // Sem sessão salva, a splash leva ao login.
    expect(find.byKey(const Key('login_email')), findsOneWidget);
    expect(find.byKey(const Key('login_password')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'ana@cuco.com.br',
    );
    await tester.enterText(find.byKey(const Key('login_password')), 'cuco123');
    await tester.tap(find.byKey(const Key('login_submit')));
    await tester.pumpAndSettle();
    await Future<void>.delayed(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();

    expect(find.text('Olá, Ana'), findsOneWidget);
    expect(find.byKey(const Key('home_quick_actions')), findsOneWidget);

    await tester.tap(find.text('Ponto'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('attendance_clock')), findsOneWidget);
    await tester.tap(find.text('Registrar saída'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Saída registrada'), findsOneWidget);
  });
}
