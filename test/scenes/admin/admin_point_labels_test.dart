import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:cuco_mobile/data/models/admin_employee.dart';
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/data/services/attendance_service.dart';
import 'package:cuco_mobile/data/services/swap_service.dart';
import 'package:cuco_mobile/scenes/admin/admin_employees_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('D-10 campos de ponto com rotulos e traco', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: AdminEmployeeDetail(
            employee: AdminEmployee(
              id: 'user-1',
              name: 'NomeServidor',
              nome: 'NomeServidor',
              email: 'nome@servidor.test',
              role: 'collaborator',
              cargo: 'CargoServidor',
              dadosDemonstracao: false,
              escalas: const <Shift>[],
              horasNoMes: 0,
              ponto: AttendanceData(
                date: '2026-12-03',
                entry: null,
                breakTime: null,
                exit: null,
                worked: null,
                location: 'LocalServidor',
              ),
              trocas: const <SwapData>[],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Entrada'), findsOneWidget);
    expect(find.text('Pausa'), findsOneWidget);
    expect(find.text('Saída'), findsOneWidget);
    expect(find.text('Trabalhado'), findsOneWidget);
    expect(find.text('Local'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(4));
    expect(find.text('LocalServidor'), findsOneWidget);
  });
}
