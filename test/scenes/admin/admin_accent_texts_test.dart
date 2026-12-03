import 'dart:async';

import 'package:cuco_design_system/cuco_design_system.dart' hide ShiftStatus;
import 'package:cuco_mobile/data/models/admin_employee.dart';
import 'package:cuco_mobile/data/services/admin_service.dart';
import 'package:cuco_mobile/scenes/admin/admin_employees_view.dart';
import 'package:cuco_mobile/scenes/admin/admin_employees_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('D-02 lista vazia com acento', (tester) async {
    await tester.pumpWidget(_wrap(AdminEmployeesView(viewModel: AdminEmployeesViewModel(service: _FakeAdminService()))));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum funcionário.'), findsOneWidget);
  });

  testWidgets('D-02 erro de lista com acento', (tester) async {
    await tester.pumpWidget(_wrap(AdminEmployeesView(viewModel: AdminEmployeesViewModel(service: _FakeAdminService(listError: true)))));
    await tester.pumpAndSettle();
    expect(find.text('Não foi possível carregar funcionários.'), findsOneWidget);
  });

  testWidgets('D-02 carregando lista com acento', (tester) async {
    final service = _BlockingAdminService();
    await tester.pumpWidget(_wrap(AdminEmployeesView(viewModel: AdminEmployeesViewModel(service: service))));
    await tester.pump();
    expect(find.text('Carregando funcionários...'), findsOneWidget);
  });

  testWidgets('D-02 carregando detalhe com acento', (tester) async {
    final service = _BlockingAdminService();
    final vm = AdminEmployeesViewModel(service: service);
    await tester.pumpWidget(_wrap(AdminEmployeesView(viewModel: vm, loadOnStart: false)));
    unawaited(vm.selectEmployee('user-1'));
    await tester.pump();
    expect(find.text('Carregando funcionário...'), findsOneWidget);
  });

  testWidgets('D-02 erro de detalhe com acento', (tester) async {
    final vm = AdminEmployeesViewModel(service: _FakeAdminService(detailError: true));
    await tester.pumpWidget(_wrap(AdminEmployeesView(viewModel: vm, loadOnStart: false)));
    await vm.selectEmployee('user-1');
    await tester.pumpAndSettle();
    expect(find.text('Não foi possível carregar funcionário.'), findsOneWidget);
  });
}

Widget _wrap(Widget child) => MaterialApp(theme: AppTheme.light(), home: Scaffold(body: child));

class _FakeAdminService implements AdminService {
  const _FakeAdminService({this.listError = false, this.detailError = false});

  final bool listError;
  final bool detailError;

  @override
  Future<AdminEmployeePage> listEmployees() async {
    if (listError) throw StateError('network');
    return const AdminEmployeePage(items: <AdminEmployee>[], total: 0);
  }

  @override
  Future<AdminEmployee> employee(String id) async {
    if (detailError) throw StateError('network');
    throw UnimplementedError();
  }
}

class _BlockingAdminService implements AdminService {
  final _list = Completer<AdminEmployeePage>();
  final _detail = Completer<AdminEmployee>();

  @override
  Future<AdminEmployeePage> listEmployees() => _list.future;

  @override
  Future<AdminEmployee> employee(String id) => _detail.future;
}
