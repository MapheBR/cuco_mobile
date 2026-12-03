import 'package:cuco_design_system/cuco_design_system.dart' hide ShiftStatus;
import 'package:cuco_mobile/data/models/admin_employee.dart';
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/data/services/admin_service.dart';
import 'package:cuco_mobile/data/services/swap_service.dart';
import 'package:cuco_mobile/scenes/admin/admin_employees_view.dart';
import 'package:cuco_mobile/scenes/admin/admin_employees_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Tentar novamente no detalhe recarrega o mesmo funcionario',
    (tester) async {
      final service = _RetryAdminService();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: AdminEmployeesView(
              viewModel: AdminEmployeesViewModel(service: service),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      service.failNextEmployeeCall = true;
      await tester.tap(find.text('Gabriel Silveira'));
      await tester.pumpAndSettle();

      expect(find.text('Nao foi possivel carregar funcionario.'), findsOneWidget);
      expect(find.text('Tentar novamente'), findsOneWidget);
      expect(service.callsForUser2, 2); // resumo + primeira seleção

      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();

      expect(service.callsForUser2, 3); // resumo + seleção + retry
      expect(find.byKey(const Key('employee_detail')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('employee_detail')),
          matching: find.text('Gabriel Silveira'),
        ),
        findsOneWidget,
      );
      expect(find.text('CargoGabrielServidor'), findsOneWidget);
    },
  );
}

class _RetryAdminService implements AdminService {
  bool failNextEmployeeCall = false;
  int callsForUser2 = 0;

  @override
  Future<AdminEmployeePage> listEmployees() async {
    return const AdminEmployeePage(
      items: <AdminEmployee>[_ana, _gabriel],
      total: 2,
    );
  }

  @override
  Future<AdminEmployee> employee(String id) async {
    if (id == 'user-2') callsForUser2++;
    if (failNextEmployeeCall) {
      failNextEmployeeCall = false;
      throw StateError('network');
    }
    if (id == 'user-1') return _ana;
    return _gabriel;
  }
}

const _ana = AdminEmployee(
  id: 'user-1',
  name: 'Ana Ribeiro',
  nome: 'Ana Ribeiro',
  email: 'ana@cuco.com.br',
  role: 'collaborator',
  cargo: 'CargoAnaServidor',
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
  cargo: 'CargoGabrielServidor',
  dadosDemonstracao: false,
  escalas: <Shift>[],
  horasNoMes: 0,
  ponto: null,
  trocas: <SwapData>[],
);
