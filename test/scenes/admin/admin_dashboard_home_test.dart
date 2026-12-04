import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:cuco_mobile/scenes/admin/admin_dashboard.dart';
import 'package:cuco_mobile/scenes/admin/admin_employees_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const summary = AdminDashboardSummary(
    employees: 2,
    confirmedShifts: 3,
    hoursInMonth: 40,
    swaps: 1,
  );

  const shift = ShiftViewData(
    id: 'shift-g01',
    title: 'Expedição — Turno da manhã',
    sector: 'Expedição',
    dateLabel: '04 dez',
    timeLabel: '07:00 – 15:00',
    statusLabel: 'Confirmada',
    status: ShiftStatus.confirmed,
    collaboratorName: 'Gabriel Silveira',
  );

  Widget app(Widget child) => MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(child: child),
        ),
      );

  testWidgets('mesma linguagem da Home: cabeçalho, card escuro, atalhos, '
      'indicadores e próximas escalas', (tester) async {
    await tester.pumpWidget(app(const AdminDashboard(
      summary: summary,
      userName: 'Marcos Moraes',
      upcomingShifts: <ShiftViewData>[shift],
    )));
    await tester.pumpAndSettle();

    // Greeting + date
    expect(find.text('Olá, Marcos'), findsOneWidget);
    // Single dark summary card (NextShiftHero language)
    expect(find.byKey(const Key('admin_summary_hero')), findsOneWidget);
    expect(find.text('Resumo administrativo'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
    expect(find.text('3 escalas confirmadas'), findsOneWidget);
    expect(find.byType(CucoWordmark), findsOneWidget);
    // Same 3-button quick actions pattern
    expect(find.byKey(const Key('admin_quick_actions')), findsOneWidget);
    final quick = find.byKey(const Key('admin_quick_actions'));
    expect(find.descendant(of: quick, matching: find.text('Funcionários')), findsOneWidget);
    expect(find.descendant(of: quick, matching: find.text('Trocas')), findsOneWidget);
    expect(find.descendant(of: quick, matching: find.text('Perfil')), findsOneWidget);
    // Compact indicators
    expect(find.byKey(const Key('admin_stat_strip')), findsOneWidget);
    expect(find.byKey(const Key('dashboard_employees')), findsOneWidget);
    expect(find.byKey(const Key('dashboard_confirmed_shifts')), findsOneWidget);
    expect(find.byKey(const Key('dashboard_hours')), findsOneWidget);
    expect(find.byKey(const Key('dashboard_trocas')), findsOneWidget);
    expect(find.text('Solicitações de troca'), findsOneWidget);
    // Upcoming shifts timeline (real data)
    expect(find.text('Próximas escalas da equipe'), findsOneWidget);
    expect(find.byType(ShiftTimelineTile), findsOneWidget);
    expect(find.text('Expedição — Turno da manhã'), findsOneWidget);
    expect(find.text('Expedição'), findsOneWidget);
    expect(find.text('07:00'), findsOneWidget);
    expect(find.text('15:00'), findsOneWidget);
    expect(find.text('Confirmada'), findsWidgets);
  });

  testWidgets('atalhos navegam para telas existentes', (tester) async {
    var employees = 0, swaps = 0, profile = 0, shifts = 0;
    await tester.pumpWidget(app(AdminDashboard(
      summary: summary,
      upcomingShifts: const <ShiftViewData>[shift],
      onOpenEmployees: () => employees++,
      onOpenSwaps: () => swaps++,
      onOpenProfile: () => profile++,
      onOpenShifts: () => shifts++,
    )));
    await tester.pumpAndSettle();

    final quick = find.byKey(const Key('admin_quick_actions'));
    await tester.tap(find.descendant(of: quick, matching: find.text('Funcionários')));
    await tester.tap(find.descendant(of: quick, matching: find.text('Trocas')));
    await tester.tap(find.descendant(of: quick, matching: find.text('Perfil')));
    await tester.tap(find.byType(ShiftTimelineTile));
    await tester.tap(find.byKey(const Key('admin_summary_hero')));

    expect(employees, 2); // quick action + hero
    expect(swaps, 1);
    expect(profile, 1);
    expect(shifts, 1);
  });

  testWidgets('estado vazio sem espaço enorme quando não há escalas',
      (tester) async {
    await tester.pumpWidget(app(const AdminDashboard(summary: summary)));
    await tester.pumpAndSettle();

    expect(find.byType(ShiftTimelineTile), findsNothing);
    expect(find.byType(StateView), findsOneWidget);
    expect(find.text('Nenhuma escala encontrada para a equipe.'), findsOneWidget);
  });

  testWidgets('dados dinâmicos; sem overflow em tela pequena', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app(const AdminDashboard(
      summary: AdminDashboardSummary(
        employees: 7,
        confirmedShifts: 9,
        hoursInMonth: 123.5,
        swaps: 4,
      ),
      userName: 'Ana Administradora',
      upcomingShifts: <ShiftViewData>[shift, shift],
    )));
    await tester.pumpAndSettle();

    expect(find.text('Olá, Ana'), findsOneWidget);
    expect(find.text('7'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
