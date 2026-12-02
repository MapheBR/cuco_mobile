import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:cuco_mobile/data/models/admin_employee.dart';
import 'package:cuco_mobile/data/models/auth_response.dart';
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/data/models/user.dart';
import 'package:cuco_mobile/data/services/admin_service.dart';
import 'package:cuco_mobile/data/services/attendance_service.dart';
import 'package:cuco_mobile/data/services/preferences_storage.dart';
import 'package:cuco_mobile/data/services/session_storage.dart';
import 'package:cuco_mobile/data/services/swap_service.dart';
import 'package:cuco_mobile/scenes/admin/admin_employees_view.dart';
import 'package:cuco_mobile/scenes/admin/admin_employees_view_model.dart';
import 'package:cuco_mobile/scenes/login/login_coordinator.dart';
import 'package:cuco_mobile/scenes/login/login_view_model.dart';
import 'package:cuco_mobile/scenes/login/server_login.dart';
import 'package:cuco_mobile/shared/app_navigator.dart';
import 'package:cuco_mobile/shared/app_session.dart';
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

  tearDown(() {
    appSession.value = null;
    sessionNotice.value = null;
    SessionManager.storage = InMemorySessionStorage();
    SessionManager.preferences = InMemoryPreferencesStorage();
  });

  testWidgets(
    'admin pode voltar da lista e repetir o ciclo de detalhe e lista',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigator.key,
          theme: AppTheme.light(),
          home: const SizedBox(key: Key('start')),
          routes: <String, WidgetBuilder>{
            '/admin': (_) => Scaffold(
                  key: const Key('admin_shell'),
                  body: AdminEmployeesView(
                    viewModel: AdminEmployeesViewModel(
                      service: _FakeAdminService(),
                    ),
                  ),
                ),
          },
        ),
      );
      await tester.pumpAndSettle();

      final loginViewModel = LoginViewModel(
        serverLogin: const _ServerLoginReturning(
          AuthResponse(
            token: 'mock-jwt-user-3',
            tokenType: 'Bearer',
            expiresIn: 3600,
            user: marcos,
          ),
        ),
        coordinator: const DefaultLoginCoordinator(),
      );
      loginViewModel.onEmailChanged('marcos@cuco.com.br');
      loginViewModel.onPasswordChanged('cuco123');
      await loginViewModel.submit();
      await tester.pumpAndSettle();

      await _selectAndReturn(tester, 'Gabriel Silveira');
      await _selectAndReturn(tester, 'Ana Ribeiro');
    },
  );
}

Future<void> _selectAndReturn(WidgetTester tester, String employeeName) async {
  expect(find.byKey(const Key('employee_list')), findsOneWidget);
  await tester.tap(find.text(employeeName));
  await tester.pumpAndSettle();
  expect(find.byKey(const Key('employee_detail')), findsOneWidget);
  expect(
    find.descendant(
      of: find.byKey(const Key('employee_detail')),
      matching: find.text(employeeName),
    ),
    findsOneWidget,
  );
  expect(find.byKey(const Key('admin_back_to_list')), findsOneWidget);
  expect(find.text('Voltar à lista'), findsOneWidget);

  await tester.tap(find.byKey(const Key('admin_back_to_list')));
  await tester.pumpAndSettle();
  expect(find.byKey(const Key('employee_list')), findsOneWidget);
  expect(find.text('Ana Ribeiro'), findsOneWidget);
  expect(find.text('Gabriel Silveira'), findsOneWidget);
  expect(find.byKey(const Key('employee_detail')), findsNothing);
}

class _FakeAdminService implements AdminService {
  const _FakeAdminService();

  @override
  Future<AdminEmployeePage> listEmployees() async {
    return const AdminEmployeePage(
      items: <AdminEmployee>[_ana, _gabriel],
      total: 2,
    );
  }

  @override
  Future<AdminEmployee> employee(String id) async {
    if (id == 'user-1') return _ana;
    if (id == 'user-2') return _gabriel;
    throw StateError('not found');
  }
}

const _ana = AdminEmployee(
  id: 'user-1',
  name: 'Ana Ribeiro',
  nome: 'Ana Ribeiro',
  email: 'ana@cuco.com.br',
  role: 'collaborator',
  cargo: 'Colaboradora',
  dadosDemonstracao: false,
  escalas: <Shift>[],
  horasNoMes: 0,
  ponto: null,
  trocas: <SwapData>[],
);

const _gabriel = AdminEmployee(
  id: 'user-2',
  name: 'Gabriel Silveira',
  nome: 'Gabriel Silveira',
  email: 'gabriel@cuco.com.br',
  role: 'collaborator',
  cargo: 'Colaborador',
  dadosDemonstracao: false,
  escalas: <Shift>[],
  horasNoMes: 0,
  ponto: null,
  trocas: <SwapData>[],
);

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
