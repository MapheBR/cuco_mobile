import 'package:cuco_design_system/cuco_design_system.dart' hide ShiftStatus;
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/data/models/shift_page.dart';
import 'package:cuco_mobile/scenes/home/home_view.dart';
import 'package:cuco_mobile/scenes/home/home_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';
import '../../fakes_prototype.dart';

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
    notifications: const FakeNotificationService(),
    attendance: const FakeAttendanceService(),
  );
}

/// The dashboard is a lazy ListView: scroll until the target is mounted.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 5; i++) {
    if (finder.evaluate().isNotEmpty) break;
    await tester.drag(find.byType(ListView), const Offset(0, -380));
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('renders greeting, next shift, stat strip and timeline', (
    tester,
  ) async {
    final vm = _make(
      FakeShiftService(
        page: ShiftPage(
          items: [
            fakeShift().copyWith(date: '2999-01-01', id: 'shift-001'),
            fakeShift(status: ShiftStatus.pending).copyWith(
              date: '2999-01-02',
              id: 'shift-002',
            ),
          ],
          page: 1,
          perPage: 20,
          total: 2,
          totalPages: 1,
        ),
      ),
      FakeHomeCoordinator(),
    );
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    expect(find.text('Olá, Ana'), findsOneWidget);
    expect(find.byType(NextShiftHero), findsOneWidget);
    expect(find.byType(StatStrip), findsOneWidget);

    await _scrollTo(tester, find.byKey(const Key('shift_tile_shift-001')));
    expect(find.byKey(const Key('shift_tile_shift-001')), findsOneWidget);
    await _scrollTo(tester, find.byKey(const Key('shift_tile_shift-002')));
    expect(find.byKey(const Key('shift_tile_shift-002')), findsOneWidget);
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
    expect(
      find.text('Nenhuma escala encontrada para este filtro.'),
      findsOneWidget,
    );
  });

  testWidgets('shows an empty hero when there is no next shift', (tester) async {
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

    expect(find.text('Sem próximo turno.'), findsOneWidget);
    expect(find.byType(NextShiftHero), findsNothing);
    expect(find.text('Registrar saída'), findsNothing);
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

  testWidgets('tapping a timeline tile delegates to the coordinator', (
    tester,
  ) async {
    final coordinator = FakeHomeCoordinator();
    final vm = _make(FakeShiftService(), coordinator);
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.byKey(const Key('shift_tile_shift-002')));
    await tester.tap(find.byKey(const Key('shift_tile_shift-002')));
    await tester.pumpAndSettle();

    expect(coordinator.detailCalls, 1);
    expect(coordinator.openedShift?.id, 'shift-002');
    expect(coordinator.openedShift?.status, ShiftStatus.pending);
  });
}
