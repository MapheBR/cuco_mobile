import 'package:cuco_design_system/cuco_design_system.dart' hide ShiftStatus;
import 'package:cuco_mobile/data/models/admin_employee.dart';
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/data/services/admin_service.dart';
import 'package:cuco_mobile/data/services/swap_service.dart';
import 'package:cuco_mobile/scenes/admin/admin_employees_view.dart';
import 'package:cuco_mobile/scenes/admin/admin_employees_view_model.dart';
import 'package:cuco_mobile/shared/shift_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'dashboard admin mostra resumo calculado da lista sem dados fixos',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: AdminEmployeesView(
              viewModel: AdminEmployeesViewModel(
                service: _DashboardAdminService(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final dashboard = find.byKey(const Key('admin_dashboard'));
      expect(dashboard, findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('dashboard_employees')),
          matching: find.text('Funcionários'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('dashboard_employees')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('dashboard_confirmed_shifts')),
          matching: find.text('Escalas confirmadas'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('dashboard_confirmed_shifts')),
          matching: find.text('3'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('dashboard_hours')),
          matching: find.text('Horas no mês'),
        ),
        findsOneWidget,
      );
      expect(ShiftFormatter.hours(28), '28h');
      expect(
        find.descendant(
          of: find.byKey(const Key('dashboard_hours')),
          matching: find.text('28h'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: dashboard,
          matching: find.text('Ana Ribeiro'),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: dashboard,
          matching: find.text('Gabriel Silveira'),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'erro na lista do dashboard mostra Tentar novamente',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: AdminEmployeesView(
              viewModel: AdminEmployeesViewModel(
                service: _DashboardAdminService(error: true),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tentar novamente'), findsOneWidget);
    },
  );
}

class _DashboardAdminService implements AdminService {
  const _DashboardAdminService({this.error = false});

  final bool error;

  @override
  Future<AdminEmployeePage> listEmployees() async {
    if (error) throw StateError('network');
    return AdminEmployeePage(
      items: <AdminEmployee>[_anaEmployee, _gabrielEmployee],
      total: 2,
    );
  }

  @override
  Future<AdminEmployee> employee(String id) async {
    if (id == 'user-1') return _anaEmployee;
    if (id == 'user-2') return _gabrielEmployee;
    throw StateError('not found');
  }
}

final _anaEmployee = AdminEmployee(
  id: 'user-1',
  name: 'Ana Ribeiro',
  nome: 'Ana Ribeiro',
  email: 'ana@cuco.com.br',
  role: 'collaborator',
  cargo: 'CargoAnaServidor',
  dadosDemonstracao: true,
  escalas: <Shift>[
    _shift('shift-1', ShiftStatus.confirmed),
    _shift('shift-2', ShiftStatus.confirmed),
    _shift('shift-3', ShiftStatus.confirmed),
    _shift('shift-4', ShiftStatus.pending),
    _shift('shift-5', ShiftStatus.pending),
    _shift('shift-6', ShiftStatus.cancelled),
  ],
  horasNoMes: 28,
  ponto: null,
  trocas: const <SwapData>[],
);

const _gabrielEmployee = AdminEmployee(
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

Shift _shift(String id, ShiftStatus status) => Shift(
      id: id,
      title: 'EscalaServidor',
      sector: 'SetorServidor',
      date: '2026-12-03',
      startTime: '08:00',
      endTime: '16:00',
      status: status,
      collaboratorId: 'user-1',
      collaboratorName: 'Ana Ribeiro',
      notes: null,
      createdAt: '2026-12-02T10:00:00Z',
    );
