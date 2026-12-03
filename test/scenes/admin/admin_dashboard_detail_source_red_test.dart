import 'dart:async';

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
    'dashboard admin soma escalas, horas e trocas dos detalhes',
    (tester) async {
      await _pumpAdmin(tester, _DetailSourceAdminService());

      expect(ShiftFormatter.hours(36), '36h');
      expect(_hasValue('dashboard_employees', '2'), findsOneWidget);
      expect(_hasValue('dashboard_confirmed_shifts', '3'), findsOneWidget);
      expect(_hasValue('dashboard_hours', '36h'), findsOneWidget);
      expect(_hasValue('dashboard_trocas', '2'), findsOneWidget);
      expect(_withinDashboard('Ana Ribeiro'), findsNothing);
      expect(_withinDashboard('Gabriel Silveira'), findsNothing);
      expect(find.byKey(const Key('dashboard_partial')), findsNothing);
    },
  );

  testWidgets(
    'dashboard mostra loading enquanto os detalhes carregam',
    (tester) async {
      final service = _DetailSourceAdminService(gateDetails: true);
      await _pumpAdmin(tester, service, settle: false);
      await tester.pump();
      await tester.pump();

      expect(find.byKey(const Key('dashboard_loading')), findsOneWidget);
      expect(find.text('Carregando resumo...'), findsOneWidget);

      service.releaseDetails();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dashboard_loading')), findsNothing);
      expect(_hasValue('dashboard_hours', '36h'), findsOneWidget);
    },
  );

  testWidgets(
    'falha em um detalhe preservation os demais e sinaliza dado parcial',
    (tester) async {
      await _pumpAdmin(tester, _DetailSourceAdminService(failGabriel: true));

      expect(find.byKey(const Key('dashboard_partial')), findsOneWidget);
      expect(find.text('Resumo parcial.'), findsOneWidget);
      expect(_hasValue('dashboard_employees', '2'), findsOneWidget);
      expect(_hasValue('dashboard_confirmed_shifts', '3'), findsOneWidget);
      expect(_hasValue('dashboard_hours', '36h'), findsOneWidget);
      expect(_hasValue('dashboard_trocas', '2'), findsOneWidget);
    },
  );
}

Future<void> _pumpAdmin(
  WidgetTester tester,
  AdminService service, {
  bool settle = true,
}) async {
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
  await tester.pump();
  if (settle) await tester.pumpAndSettle();
}

Finder _withinDashboard(String text) => find.descendant(
      of: find.byKey(const Key('admin_dashboard')),
      matching: find.text(text),
    );

Finder _hasValue(String key, String text) => find.descendant(
      of: find.byKey(Key(key)),
      matching: find.text(text),
    );

class _DetailSourceAdminService implements AdminService {
  _DetailSourceAdminService({this.gateDetails = false, this.failGabriel = false});

  final bool gateDetails;
  final bool failGabriel;
  final Map<String, Completer<void>> _gates = <String, Completer<void>>{};

  @override
  Future<AdminEmployeePage> listEmployees() async {
    if (gateDetails) {
      for (final id in <String>['user-1', 'user-2']) {
        _gates[id] = Completer<void>();
      }
    }
    return AdminEmployeePage(
      items: <AdminEmployee>[_summaryAna, _summaryGabriel],
      total: 2,
    );
  }

  @override
  Future<AdminEmployee> employee(String id) async {
    final gate = _gates[id];
    if (gate != null) await gate.future;
    if (failGabriel && id == 'user-2') throw StateError('network');
    if (id == 'user-1') return _detailAna;
    if (id == 'user-2') return _detailGabriel;
    throw StateError('not found');
  }

  void releaseDetails() {
    for (final gate in _gates.values) {
      if (!gate.isCompleted) gate.complete();
    }
  }
}

final _summaryAna = AdminEmployee(
  id: 'user-1',
  name: 'Ana Ribeiro',
  nome: 'Ana Ribeiro',
  email: 'ana@cuco.com.br',
  role: 'collaborator',
  cargo: 'CargoAnaServidor',
  dadosDemonstracao: true,
  escalas: const <Shift>[],
  horasNoMes: 0,
  ponto: null,
  trocas: const <SwapData>[],
);

const _summaryGabriel = AdminEmployee(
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

final _detailAna = AdminEmployee(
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
  horasNoMes: 36,
  ponto: null,
  trocas: const <SwapData>[_swap1, _swap2],
);

const _detailGabriel = AdminEmployee(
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

const _swap2 = SwapData(
  id: 'swap-2',
  title: 'TrocaServidorDois',
  subtitle: 'ServidorDemo',
  status: 'accepted',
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
