import 'package:cuco_design_system/cuco_design_system.dart' hide ShiftStatus;
import 'package:cuco_mobile/data/models/admin_employee.dart';
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/data/models/user.dart';
import 'package:cuco_mobile/data/services/admin_service.dart';
import 'package:cuco_mobile/data/services/swap_service.dart';
import 'package:cuco_mobile/scenes/admin/admin_area.dart';
import 'package:cuco_mobile/scenes/profile/profile_coordinator.dart';
import 'package:cuco_mobile/shared/app_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppSession session;
  late _FakeAdminService service;
  late _FakeProfileCoordinator coordinator;

  setUp(() {
    session = AppSession(
      token: 'mock-jwt-user-3',
      user: const User(
        id: 'user-3',
        name: 'Marcos Moraes',
        email: 'marcos@cuco.com.br',
        role: 'admin',
      ),
    );
    service = _FakeAdminService();
    coordinator = _FakeProfileCoordinator();
  });

  Future<void> pumpAdmin(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AdminArea(
          session: session,
          adminService: service,
          unreadCountLoader: () async => 2,
          coordinator: coordinator,
        ),
        routes: <String, WidgetBuilder>{
          '/login': (_) => const Scaffold(body: Text('Login')),
        },
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'casca administrativa tem cabecalho CUCO, sino e quatro abas',
    (tester) async {
      await pumpAdmin(tester);

      expect(find.text('CUCO'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Notificações, 2 não lidas'),
        findsOneWidget,
      );
      expect(find.text('Início'), findsOneWidget);
      expect(find.text('Funcionários'), findsOneWidget);
      expect(find.text('Trocas'), findsOneWidget);
      expect(find.text('Perfil'), findsOneWidget);
    },
  );

  testWidgets(
    'abas Funcionarios, Inicio, Trocas e Perfil mostram o conteúdo correto',
    (tester) async {
      await pumpAdmin(tester);

      expect(find.byKey(const Key('admin_dashboard')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('admin_dashboard')),
          matching: find.text('Marcos Moraes'),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('admin_dashboard')),
          matching: find.text('Ana Ribeiro'),
        ),
        findsNothing,
      );

      await tester.tap(find.text('Funcionários'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('employee_list')), findsOneWidget);

      await tester.tap(find.text('Início'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('admin_dashboard')), findsOneWidget);

      await tester.tap(find.text('Trocas'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('admin_swaps')), findsOneWidget);
      expect(find.text('TrocaServidorUm'), findsOneWidget);

      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      expect(find.text('Marcos Moraes'), findsOneWidget);
      expect(find.text('marcos@cuco.com.br'), findsOneWidget);
      expect(find.text('Sair'), findsOneWidget);

      await tester.tap(find.text('Sair'));
      await tester.pumpAndSettle();
      expect(coordinator.goToLoginCalls, 1);
    },
  );
}

class _FakeAdminService implements AdminService {
  @override
  Future<AdminEmployeePage> listEmployees() async {
    return AdminEmployeePage(
      items: <AdminEmployee>[_anaSummary, _gabrielSummary],
      total: 2,
    );
  }

  @override
  Future<AdminEmployee> employee(String id) async {
    if (id == 'user-1') return _anaDetail;
    if (id == 'user-2') return _gabrielDetail;
    throw StateError('not found');
  }
}

class _FakeProfileCoordinator implements ProfileCoordinator {
  int goToLoginCalls = 0;

  @override
  void goToLogin() => goToLoginCalls++;

  @override
  void goBack() {}
}

const _anaSummary = AdminEmployee(
  id: 'user-1',
  name: 'Ana Ribeiro',
  nome: 'Ana Ribeiro',
  email: 'ana@cuco.com.br',
  role: 'collaborator',
  cargo: 'CargoAnaServidor',
  dadosDemonstracao: true,
  escalas: <Shift>[],
  horasNoMes: 0,
  ponto: null,
  trocas: <SwapData>[],
);

const _gabrielSummary = AdminEmployee(
  id: 'user-2',
  name: 'Gabriel Silveira',
  nome: 'Gabriel Silveira',
  email: 'gabriel@cuco.com.br',
  role: 'collaborator',
  cargo: 'CargoGabrielServidor',
  dadosDemonstracao: true,
  escalas: <Shift>[],
  horasNoMes: 0,
  ponto: null,
  trocas: <SwapData>[],
);

const _swap1 = SwapData(
  id: 'swap-1',
  title: 'TrocaServidorUm',
  subtitle: 'ServidorDemo',
  status: 'awaiting',
);

final _anaDetail = AdminEmployee(
  id: 'user-1',
  name: 'Ana Ribeiro',
  nome: 'Ana Ribeiro',
  email: 'ana@cuco.com.br',
  role: 'collaborator',
  cargo: 'CargoAnaServidor',
  dadosDemonstracao: true,
  escalas: <Shift>[
    Shift(
      id: 'shift-1',
      title: 'EscalaServidor',
      sector: 'SetorServidor',
      date: '2026-12-03',
      startTime: '08:00',
      endTime: '16:00',
      status: ShiftStatus.confirmed,
      collaboratorId: 'user-1',
      collaboratorName: 'Ana Ribeiro',
      notes: null,
      createdAt: '2026-12-02T10:00:00Z',
    ),
  ],
  horasNoMes: 8,
  ponto: null,
  trocas: <SwapData>[_swap1],
);

const _gabrielDetail = AdminEmployee(
  id: 'user-2',
  name: 'Gabriel Silveira',
  nome: 'Gabriel Silveira',
  email: 'gabriel@cuco.com.br',
  role: 'collaborator',
  cargo: 'CargoGabrielServidor',
  dadosDemonstracao: true,
  escalas: <Shift>[],
  horasNoMes: 0,
  ponto: null,
  trocas: <SwapData>[],
);
