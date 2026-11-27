import 'package:cuco_design_system/cuco_design_system.dart' hide ShiftStatus;
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/data/models/shift_page.dart';
import 'package:cuco_mobile/scenes/home/home_view.dart';
import 'package:cuco_mobile/scenes/home/home_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

Widget _app(HomeViewModel vm) => MaterialApp(
      theme: AppTheme.light(),
      home: HomeView(viewModel: vm),
    );

HomeViewModel _make(FakeShiftService service, FakeHomeCoordinator coordinator) {
  return HomeViewModel(
    shiftService: service,
    authService: FakeAuthService(),
    user: fakeUser,
    coordinator: coordinator,
  );
}

void main() {
  testWidgets('renders greeting, summary and shift cards', (tester) async {
    final vm = _make(FakeShiftService(), FakeHomeCoordinator());
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    expect(find.text('Olá, Ana'), findsOneWidget);
    expect(find.byType(ShiftSummaryCard), findsOneWidget);
    expect(find.byType(ShiftCard), findsNWidgets(2));
    expect(find.byKey(const Key('shift_card_shift-001')), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('tapping a filter changes the ViewModel filter', (tester) async {
    final vm = _make(FakeShiftService(), FakeHomeCoordinator());
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('shift_filter_pending')));
    await tester.pumpAndSettle();

    expect(vm.filter, ShiftFilter.pending);
  });

  testWidgets('shows the empty state when there are no shifts', (tester) async {
    const emptyPage = ShiftPage(
      items: <Shift>[],
      page: 1,
      perPage: 20,
      total: 0,
      totalPages: 0,
    );
    final vm = _make(FakeShiftService(page: emptyPage), FakeHomeCoordinator());
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    expect(find.byType(StateView), findsOneWidget);
    expect(find.text('Nenhuma escala encontrada para este filtro.'), findsOneWidget);
  });

  testWidgets('shows the error state with a retry action', (tester) async {
    final vm = _make(
      FakeShiftService(error: ApiError('Falha na API')),
      FakeHomeCoordinator(),
    );
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    expect(find.text('Falha na API'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
  });

  testWidgets('tapping a shift card delegates to the coordinator', (
    tester,
  ) async {
    final coordinator = FakeHomeCoordinator();
    final vm = _make(FakeShiftService(), coordinator);
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('shift_card_shift-002')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shift_card_shift-002')));
    await tester.pumpAndSettle();

    expect(coordinator.detailCalls, 1);
    expect(coordinator.openedShift?.id, 'shift-002');
    expect(coordinator.openedShift?.status, ShiftStatus.pending);
  });
}
