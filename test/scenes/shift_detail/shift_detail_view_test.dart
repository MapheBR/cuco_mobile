import 'package:cuco_design_system/cuco_design_system.dart' hide ShiftStatus;
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/scenes/shift_detail/shift_detail_view.dart';
import 'package:cuco_mobile/scenes/shift_detail/shift_detail_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

Widget _app(ShiftDetailViewModel vm) => MaterialApp(
      theme: AppTheme.light(),
      home: ShiftDetailView(viewModel: vm),
    );

ShiftDetailViewModel _make({
  required Shift shift,
  required FakeShiftService service,
  FakeShiftDetailCoordinator? coordinator,
}) {
  return ShiftDetailViewModel(
    shift: shift,
    shiftService: service,
    coordinator: coordinator ?? FakeShiftDetailCoordinator(),
  );
}

void main() {
  testWidgets('renders the shift details', (tester) async {
    final vm = _make(
      shift: fakeShift(),
      service: FakeShiftService(),
    );
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    expect(find.text('Recepção — Turno da manhã'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text('16:00'), findsOneWidget);
    expect(find.text('8h'), findsOneWidget);
    expect(find.byType(ShiftStatusChip), findsOneWidget);
    expect(find.text('Escala confirmada'), findsOneWidget);
  });

  testWidgets('confirm action updates the status chip', (tester) async {
    final vm = _make(
      shift: fakeShift(status: ShiftStatus.pending),
      service: FakeShiftService(),
    );
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('shift_detail_confirm')), findsOneWidget);
    await tester.tap(find.byKey(const Key('shift_detail_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Escala confirmada'), findsOneWidget);
    expect(find.byKey(const Key('shift_detail_confirm')), findsNothing);
  });

  testWidgets('shows the API error when confirmation fails', (tester) async {
    final vm = _make(
      shift: fakeShift(status: ShiftStatus.pending),
      service: FakeShiftService(error: ApiError('Não foi possível confirmar.')),
    );
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('shift_detail_confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('shift_detail_error')), findsOneWidget);
    expect(find.text('Não foi possível confirmar.'), findsOneWidget);
  });

  testWidgets('back button delegates to the coordinator', (tester) async {
    final coordinator = FakeShiftDetailCoordinator();
    final vm = _make(
      shift: fakeShift(),
      service: FakeShiftService(),
      coordinator: coordinator,
    );
    await tester.pumpWidget(_app(vm));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('shift_detail_back')));
    await tester.pumpAndSettle();

    expect(coordinator.calls, 1);
  });
}
