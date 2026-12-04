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
  testWidgets(
    'lista admin mostra funcionarios em cartoes com raio do DS e sem Divider',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: AdminArea(
            session: AppSession(
              token: 'mock-jwt-user-3',
              user: const User(
                id: 'user-3',
                name: 'Marcos Moraes',
                email: 'marcos@cuco.com.br',
                role: 'admin',
              ),
            ),
            adminService: _FakeAdminService(),
            unreadCountLoader: () async => 0,
            coordinator: _FakeProfileCoordinator(),
          ),
          routes: <String, WidgetBuilder>{
            '/login': (_) => const Scaffold(body: Text('Login')),
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(_nav('Funcionários'));
      await tester.pumpAndSettle();

      for (final nome in <String>['Ana Ribeiro', 'Gabriel Silveira']) {
        expect(
          find.ancestor(
            of: find.text(nome),
            matching: find.byType(Card),
          ),
          findsOneWidget,
        );
      }

      expect(
        find.descendant(
          of: find.byKey(const Key('employee_list')),
          matching: find.byType(Divider),
        ),
        findsNothing,
      );

      final cards = find.descendant(
        of: find.byKey(const Key('employee_list')),
        matching: find.byType(InkWell),
      );
      expect(cards, findsNWidgets(2));
      final cardCount = cards.evaluate().length;
      for (var i = 0; i < cardCount; i++) {
        final inkWell = tester.widget<InkWell>(cards.at(i));
        expect(inkWell.borderRadius, AppRadius.lgAll);
      }
    },
  );
  testWidgets('detalhe admin nao usa altura fixa', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AdminArea(
          session: AppSession(
            token: 'mock-jwt-user-3',
            user: const User(
              id: 'user-3',
              name: 'Marcos Moraes',
              email: 'marcos@cuco.com.br',
              role: 'admin',
            ),
          ),
          adminService: _FakeAdminService(),
          unreadCountLoader: () async => 0,
          coordinator: _FakeProfileCoordinator(),
        ),
        routes: <String, WidgetBuilder>{
          '/login': (_) => const Scaffold(body: Text('Login')),
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(_nav('Funcionários'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ana Ribeiro'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('employee_detail')), findsOneWidget);
    expect(
      find.byWidgetPredicate((widget) => widget is SizedBox && widget.height == 280),
      findsNothing,
    );
  });
}

Finder _nav(String label) => find.descendant(
  of: find.byKey(const Key('app_navigation')),
  matching: find.text(label),
);

class _FakeAdminService implements AdminService {
  @override
  Future<AdminEmployeePage> listEmployees() async => AdminEmployeePage(
    items: const <AdminEmployee>[_ana, _gabriel],
    total: 2,
  );

  @override
  Future<AdminEmployee> employee(String id) async {
    return switch (id) {
      'user-1' => _ana,
      'user-2' => _gabriel,
      _ => throw StateError('not found'),
    };
  }
}

class _FakeProfileCoordinator implements ProfileCoordinator {
  @override
  void goToLogin() {}

  @override
  void goBack() {}
}

const _ana = AdminEmployee(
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

const _gabriel = AdminEmployee(
  id: 'user-2',
  name: 'Gabriel Silveira',
  nome: 'Gabriel Silveira',
  email: 'gabriel@cuco.com.br',
  role: 'collaborator',
  cargo: 'Colaborador',
  dadosDemonstracao: true,
  escalas: <Shift>[],
  horasNoMes: 0,
  ponto: null,
  trocas: <SwapData>[],
);
