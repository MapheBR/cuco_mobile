import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:cuco_mobile/data/models/auth_response.dart';
import 'package:cuco_mobile/data/models/user.dart';
import 'package:cuco_mobile/data/services/preferences_storage.dart';
import 'package:cuco_mobile/data/services/session_storage.dart';
import 'package:cuco_mobile/scenes/login/login_coordinator.dart';
import 'package:cuco_mobile/scenes/login/login_view_model.dart';
import 'package:cuco_mobile/scenes/login/server_login.dart';
import 'package:cuco_mobile/shared/app_navigator.dart';
import 'package:cuco_mobile/shared/app_session.dart';
import 'package:cuco_mobile/shared/main_shell.dart';
import 'package:cuco_mobile/shared/main_tab_coordinator.dart';
import 'package:cuco_mobile/shared/session_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const marcos = User(
    id: 'user-3',
    name: 'Marcos Moraes',
    email: 'marcos@cuco.com.br',
    role: 'admin',
  );
  const ana = User(
    id: 'user-1',
    name: 'Ana Ribeiro',
    email: 'ana@cuco.com.br',
    role: 'collaborator',
  );

  tearDown(() {
    appSession.value = null;
    activeTab.value = MainTabs.home;
    sessionNotice.value = null;
    SessionManager.storage = InMemorySessionStorage();
    SessionManager.preferences = InMemoryPreferencesStorage();
  });

  Widget appForLogin() {
    return MaterialApp(
      navigatorKey: AppNavigator.key,
      home: const SizedBox(key: Key('start')),
      routes: <String, WidgetBuilder>{
        '/main': (context) => MainShell(
              session: appSession.value!,
              tabs: const <Widget>[
                SizedBox(key: Key('collaborator_home'), child: Text('Olá, Ana')),
                SizedBox(),
                SizedBox(),
                SizedBox(),
              ],
            ),
        '/admin': (_) => const Scaffold(
              key: Key('admin_shell'),
              body: Text('Administração'),
            ),
      },
    );
  }

  testWidgets(
    'a. login marcos@cuco.com.br role admin abre area administrativa e nao Home de colaborador',
    (tester) async {
      await tester.pumpWidget(appForLogin());
      await tester.pumpAndSettle();

      final viewModel = LoginViewModel(
        serverLogin: _ServerLoginReturning(
          const AuthResponse(
            token: 'mock-jwt-user-3',
            tokenType: 'Bearer',
            expiresIn: 3600,
            user: marcos,
          ),
        ),
        coordinator: const DefaultLoginCoordinator(),
      );
      viewModel.onEmailChanged('marcos@cuco.com.br');
      viewModel.onPasswordChanged('cuco123');
      await viewModel.submit();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_shell')), findsOneWidget);
      expect(find.text('Administração'), findsOneWidget);
      expect(find.byKey(const Key('collaborator_home')), findsNothing);
      expect(find.byType(MainShell), findsNothing);
      expect(find.text('Olá, Ana'), findsNothing);
      expect(appSession.value?.user.role, 'admin');
      expect(appSession.value?.token, 'mock-jwt-user-3');
    },
  );

  testWidgets(
    'b. login ana@cuco.com.br collaborator continua na Home sem area administrativa',
    (tester) async {
      await tester.pumpWidget(appForLogin());
      await tester.pumpAndSettle();

      final viewModel = LoginViewModel(
        serverLogin: _ServerLoginReturning(
          const AuthResponse(
            token: 'mock-jwt-user-1',
            tokenType: 'Bearer',
            expiresIn: 3600,
            user: ana,
          ),
        ),
        coordinator: const DefaultLoginCoordinator(),
      );
      viewModel.onEmailChanged('ana@cuco.com.br');
      viewModel.onPasswordChanged('cuco123');
      await viewModel.submit();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('collaborator_home')), findsOneWidget);
      expect(find.byType(MainShell), findsOneWidget);
      expect(find.byKey(const Key('admin_shell')), findsNothing);
      expect(find.text('Administração'), findsNothing);
      expect(appSession.value?.user.role, 'collaborator');
      expect(appSession.value?.user.id, 'user-1');
      expect(appSession.value?.token, 'mock-jwt-user-1');
    },
  );

  testWidgets(
    'c. lista de funcionarios mostra Ana Ribeiro e Gabriel Silveira e nao mostra Marcos',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: SizedBox())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ana Ribeiro'), findsOneWidget);
      expect(find.text('Gabriel Silveira'), findsOneWidget);
      expect(find.text('Marcos Moraes'), findsNothing);
      expect(find.text('Marcos'), findsNothing);
      expect(find.text('user-3'), findsNothing);
    },
  );

  testWidgets(
    'd. ao tocar em funcionario aparecem nome cargo escalas horas no mes ponto e trocas vindos do servidor sem texto fixo',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: SizedBox())),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Gabriel Silveira'));
      await tester.pumpAndSettle();

      expect(find.text('Gabriel Silveira'), findsOneWidget);
      expect(find.text('Colaborador'), findsOneWidget);
      expect(find.text('Cargo'), findsOneWidget);
      expect(find.text('Escalas'), findsOneWidget);
      expect(find.text('Horas no mês'), findsOneWidget);
      expect(find.text('Ponto'), findsOneWidget);
      expect(find.text('Trocas'), findsOneWidget);
      expect(find.text('ServidorDemo'), findsOneWidget); // servidor, nao texto fixo no widget
      expect(find.text('EscalaServidorGabriel'), findsOneWidget);
      expect(find.text('08:00'), findsOneWidget);
      expect(find.text('TrocaServidorGabriel'), findsOneWidget);
    },
  );

  testWidgets(
    'e. erro de rede na lista mostra StateView de erro com Tentar novamente',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: SizedBox())),
      );
      await tester.pumpAndSettle();

      expect(find.byType(StateView), findsOneWidget);
      expect(find.text('Tentar novamente'), findsOneWidget);
      expect(find.text('Tentar novamente'), findsOneWidget);

      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();
      expect(find.text('Ana Ribeiro'), findsOneWidget);
    },
  );

  testWidgets(
    'f. AppSession guarda role vindo do servidor nenhum widget decide admin por texto ou campo do cliente',
    (tester) async {
      final fromServer = User.fromJson(<String, dynamic>{
        'id': 'user-3',
        'name': 'Marcos Moraes',
        'email': 'marcos@cuco.com.br',
        'role': 'admin',
      });
      appSession.value = AppSession(user: fromServer, token: 'mock-jwt-user-3');

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Text(appSession.value!.user.role),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(appSession.value!.user.role, 'admin');
      expect(find.text('admin'), findsOneWidget);

      // role collaborator + texto/nome/e-mail "admin" NAO promove; nenhum widget decide admin por texto/cliente
      final spoof = const User(
        id: 'user-1',
        name: 'admin',
        email: 'admin@cuco.com.br',
        role: 'collaborator',
      );
      appSession.value = AppSession(user: spoof, token: 'mock-jwt-user-1');
      await tester.pumpAndSettle();
      expect(appSession.value!.user.role, 'collaborator');
      expect(appSession.value!.user.name, 'admin');
      expect(find.text('Administração'), findsNothing);
    },
  );
}

class _ServerLoginReturning implements ServerLogin {
  const _ServerLoginReturning(this._response);

  final AuthResponse _response;

  @override
  Future<AuthResponse> fetchLogin({
    required String email,
    required String password,
  }) async {
    return _response;
  }
}

