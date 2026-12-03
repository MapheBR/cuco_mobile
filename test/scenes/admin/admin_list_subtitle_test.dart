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
  testWidgets('D-11 subtitulo sem middle dot cargo e email separados', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: AdminEmployeesView(viewModel: AdminEmployeesViewModel(service: _SubtitleAdminService())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CargoServidor'), findsOneWidget);
    expect(find.text('nome@servidor.test'), findsOneWidget);
    expect(find.textContaining('·'), findsNothing);
  });
}

class _SubtitleAdminService implements AdminService {
  @override
  Future<AdminEmployeePage> listEmployees() async => AdminEmployeePage(items: <AdminEmployee>[_employee], total: 1);

  @override
  Future<AdminEmployee> employee(String id) async => _employee;

  static final AdminEmployee _employee = AdminEmployee(
    id: 'user-1',
    name: 'NomeServidor',
    nome: 'NomeServidor',
    email: 'nome@servidor.test',
    role: 'collaborator',
    cargo: 'CargoServidor',
    dadosDemonstracao: false,
    escalas: const <Shift>[],
    horasNoMes: 0,
    ponto: null,
    trocas: const <SwapData>[],
  );
}
