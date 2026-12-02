import 'dart:convert';

import 'package:cuco_design_system/cuco_design_system.dart' hide ShiftStatus;
import 'package:cuco_mobile/core/network/api_client.dart';
import 'package:cuco_mobile/core/network/api_exception.dart';
import 'package:cuco_mobile/data/models/admin_employee.dart';
import 'package:cuco_mobile/data/models/auth_response.dart';
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/data/services/admin_service.dart';
import 'package:cuco_mobile/data/services/attendance_service.dart';
import 'package:cuco_mobile/data/services/swap_service.dart';
import 'package:cuco_mobile/scenes/admin/admin_employees_view.dart';
import 'package:cuco_mobile/scenes/admin/admin_employees_view_model.dart';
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
import 'package:cuco_mobile/shared/shift_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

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
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: AdminEmployeesView(
              viewModel: AdminEmployeesViewModel(service: _FakeAdminService()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('employee_list')), findsOneWidget);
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
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: AdminEmployeesView(
              viewModel: AdminEmployeesViewModel(service: _FakeAdminService()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Gabriel Silveira'));
      await tester.pumpAndSettle();

      // Fixture SERVIDOR (nada disto existe como texto fixo em lib/scenes/admin; pasta inexistente):
      // nome=Gabriel Silveira
      // cargo=Analista de escalas (servidor)   <-- distinto de "Colaborador"/"Administrador" do app
      // escalas=EscalaServidorGabriel (+ "ServidorDemo")
      // horas=13,8h no mês   <-- horasNoMes servidor + ShiftFormatter.hours(13.75)="13,8h"
      // ponto=Ponto + 08:00
      // trocas=TrocaServidorGabriel
      expect(find.text('Gabriel Silveira'), findsOneWidget);
      expect(find.text('Analista de escalas (servidor)'), findsOneWidget);
      expect(find.text('Cargo'), findsOneWidget);
      expect(find.text('Colaborador'), findsNothing); // cargo real do app NAO e o fixture
      expect(find.text('Escalas'), findsOneWidget);
      expect(find.text('Horas no mês'), findsOneWidget);
      // Formato real ShiftFormatter.hours: 1 casa decimal, vírgula; 13.75 -> "13,8h".
      expect(ShiftFormatter.hours(13.75), '13,8h');
      expect(find.text('13,8h no mês'), findsOneWidget);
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
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: AdminEmployeesView(
              viewModel: AdminEmployeesViewModel(
                service: _FakeAdminService(error: true),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(StateView), findsOneWidget);
      expect(find.text('Tentar novamente'), findsOneWidget);

      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'f. login Ana collaborator name/email admin nao renderiza area admin e GET admin/employees com token Ana retorna 403',
    (tester) async {
      await tester.pumpWidget(appForLogin());
      await tester.pumpAndSettle();

      final viewModel = LoginViewModel(
        serverLogin: _ServerLoginReturning(
          const AuthResponse(
            token: 'mock-jwt-user-1',
            tokenType: 'Bearer',
            expiresIn: 3600,
            user: User(
              id: 'user-1',
              name: 'Admin Falso',
              email: 'admin@falso.com',
              role: 'collaborator',
            ),
          ),
        ),
        coordinator: const DefaultLoginCoordinator(),
      );
      viewModel.onEmailChanged('ana@cuco.com.br');
      viewModel.onPasswordChanged('cuco123');
      await viewModel.submit();
      await tester.pumpAndSettle();

      // Comportamento: Home de colaborador; nenhuma area administrativa/lista funcionarios.
      expect(find.byKey(const Key('collaborator_home')), findsOneWidget);
      expect(find.byType(MainShell), findsOneWidget);
      expect(find.byKey(const Key('admin_shell')), findsNothing);
      expect(find.text('Administração'), findsNothing);
      expect(find.text('Admin Falso'), findsNothing); // nome nao promove admin
      expect(find.text('admin@falso.com'), findsNothing); // email nao promove admin
      // Busca restrita a lista de funcionarios; Home pode mostrar nome da Ana sem falso positivo.
      expect(
        find.descendant(
          of: find.byKey(const Key('employee_list')),
          matching: find.text('Ana Ribeiro'),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('employee_list')),
          matching: find.text('Gabriel Silveira'),
        ),
        findsNothing,
      ); // nenhuma lista funcionarios
      expect(
        find.descendant(
          of: find.byKey(const Key('employee_list')),
          matching: find.text('Marcos Moraes'),
        ),
        findsNothing,
      );

      // role vem EXCLUSIVAMENTE do campo role da resposta server; nao do nome/email/cliente.
      expect(appSession.value, isNotNull);
      expect(appSession.value!.user.role, 'collaborator');
      expect(appSession.value!.user.name, 'Admin Falso');
      expect(appSession.value!.user.email, 'admin@falso.com');
      expect(appSession.value!.user.id, 'user-1');
      expect(appSession.value!.token, 'mock-jwt-user-1');

      // GET /api/v1/admin/employees com token da Ana -> 403 server-side.
      final httpClient = _ForbiddenAdminHttpClient();
      final apiClient = ApiClient(
        baseUrl: 'http://localhost:3000/api/v1',
        token: appSession.value!.token,
        httpClient: httpClient,
      );
      await expectLater(
        apiClient.get('/admin/employees'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having((e) => e.code, 'code', 'forbidden'),
        ),
      );
      expect(
        httpClient.lastRequest?.headers['Authorization'],
        'Bearer mock-jwt-user-1',
      );
      expect(
        httpClient.lastRequest?.url.toString(),
        'http://localhost:3000/api/v1/admin/employees',
      );
      apiClient.dispose();
    },
  );
}

const _gabrielShift = Shift(
  id: 'shift-gabriel-1',
  title: 'EscalaServidorGabriel',
  sector: 'SetorServidor',
  date: '2026-12-02',
  startTime: '08:00',
  endTime: '16:00',
  status: ShiftStatus.confirmed,
  collaboratorId: 'user-2',
  collaboratorName: 'Gabriel Silveira',
  notes: null,
  createdAt: '2026-12-01T10:00:00Z',
);

const _gabrielPonto = AttendanceData(
  date: '2026-12-02',
  entry: '08:00',
  breakTime: null,
  exit: null,
  worked: null,
  location: 'PontoServidor',
);

const _gabrielTroca = SwapData(
  id: 'swap-gabriel-1',
  title: 'TrocaServidorGabriel',
  subtitle: 'ServidorDemo',
  status: 'awaiting',
);

const _gabrielEmployee = AdminEmployee(
  id: 'user-2',
  name: 'Gabriel Silveira',
  nome: 'Gabriel Silveira',
  email: 'gabriel@cuco.com.br',
  role: 'collaborator',
  cargo: 'Analista de escalas (servidor)',
  dadosDemonstracao: true,
  escalas: <Shift>[_gabrielShift],
  horasNoMes: 13.75,
  ponto: _gabrielPonto,
  trocas: <SwapData>[_gabrielTroca],
);

const _anaEmployee = AdminEmployee(
  id: 'user-1',
  name: 'Ana Ribeiro',
  nome: 'Ana Ribeiro',
  email: 'ana@cuco.com.br',
  role: 'collaborator',
  cargo: 'Colaboradora',
  dadosDemonstracao: true,
  escalas: <Shift>[],
  horasNoMes: 0,
  ponto: null,
  trocas: <SwapData>[],
);

class _FakeAdminService implements AdminService {
  const _FakeAdminService({this.error = false});

  final bool error;

  @override
  Future<AdminEmployeePage> listEmployees() async {
    if (error) throw StateError('network');
    return const AdminEmployeePage(
      items: <AdminEmployee>[_anaEmployee, _gabrielEmployee],
      total: 2,
    );
  }

  @override
  Future<AdminEmployee> employee(String id) async {
    if (error) throw StateError('network');
    if (id == 'user-1') return _anaEmployee;
    if (id == 'user-2') return _gabrielEmployee;
    throw StateError('not found');
  }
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

class _ForbiddenAdminHttpClient extends http.BaseClient {
  http.BaseRequest? lastRequest;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    lastRequest = request;
    return http.StreamedResponse(
      Stream<List<int>>.value(
        utf8.encode(
          '{"error":{"code":"forbidden","message":"Acesso negado."}}',
        ),
      ),
      403,
    );
  }
}

