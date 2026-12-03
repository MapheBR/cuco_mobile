import 'package:cuco_design_system/cuco_design_system.dart' hide ShiftStatus;
import 'package:cuco_mobile/data/models/admin_employee.dart';
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/data/services/admin_service.dart';
import 'package:cuco_mobile/data/services/swap_service.dart';
import 'package:cuco_mobile/scenes/admin/admin_employees_view.dart';
import 'package:cuco_mobile/scenes/admin/admin_employees_view_model.dart';
import 'package:cuco_mobile/scenes/admin/admin_swaps_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('D-07 icone semantico por funcionario e troca', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: AdminEmployeesView(viewModel: AdminEmployeesViewModel(service: _IconsAdminService())),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.person_outline), findsNWidgets(2));
  });

  testWidgets('D-07 icone na aba Trocas', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: AdminSwapsView(
            swaps: const <SwapData>[
              SwapData(id: 'swap-1', title: 'TrocaA', subtitle: 'SubtituloA', status: 'awaiting'),
            ],
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.swap_horiz_outlined), findsOneWidget);
  });
}

class _IconsAdminService implements AdminService {
  @override
  Future<AdminEmployeePage> listEmployees() async => AdminEmployeePage(
        items: <AdminEmployee>[_employee('user-1', 'Ana'), _employee('user-2', 'Gabriel')],
        total: 2,
      );

  @override
  Future<AdminEmployee> employee(String id) async => _employee(id, 'Detalhe');

  AdminEmployee _employee(String id, String name) => AdminEmployee(
        id: id,
        name: name,
        nome: name,
        email: '$id@example.com',
        role: 'collaborator',
        cargo: 'Cargo',
        dadosDemonstracao: false,
        escalas: const <Shift>[],
        horasNoMes: 0,
        ponto: null,
        trocas: const <SwapData>[],
      );
}
