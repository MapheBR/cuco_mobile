import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:cuco_mobile/core/network/api_exception.dart';
import 'package:cuco_mobile/data/services/attendance_service.dart';
import 'package:cuco_mobile/data/services/notification_service.dart';
import 'package:cuco_mobile/data/services/swap_service.dart';
import 'package:cuco_mobile/scenes/attendance/attendance_coordinator.dart';
import 'package:cuco_mobile/scenes/attendance/attendance_view.dart';
import 'package:cuco_mobile/scenes/attendance/attendance_view_model.dart';
import 'package:cuco_mobile/scenes/calendar/calendar_coordinator.dart';
import 'package:cuco_mobile/scenes/calendar/calendar_view.dart';
import 'package:cuco_mobile/scenes/calendar/calendar_view_model.dart';
import 'package:cuco_mobile/scenes/notifications/notifications_coordinator.dart';
import 'package:cuco_mobile/scenes/notifications/notifications_view.dart';
import 'package:cuco_mobile/scenes/notifications/notifications_view_model.dart';
import 'package:cuco_mobile/scenes/shifts/shifts_coordinator.dart';
import 'package:cuco_mobile/scenes/shifts/shifts_view.dart';
import 'package:cuco_mobile/scenes/shifts/shifts_view_model.dart';
import 'package:cuco_mobile/scenes/swaps/swaps_coordinator.dart';
import 'package:cuco_mobile/scenes/swaps/swaps_view.dart';
import 'package:cuco_mobile/scenes/swaps/swaps_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

const _boom = ApiException(
  statusCode: 500,
  code: 'internal_error',
  message: 'Falha injetada no teste A4.',
);

Widget _app(Widget child) => MaterialApp(theme: AppTheme.light(), home: child);

class _ShiftsCoord implements ShiftsCoordinator {
  @override
  void openShiftDetail(dynamic shift) {}
}

class _CalendarCoord implements CalendarCoordinator {
  @override
  void openShiftDetail(dynamic shift) {}
}

class _NotifCoord implements NotificationsCoordinator {
  @override
  void goBack() {}
}

class _SwapsCoord implements SwapsCoordinator {
  @override
  void goBack() {}
}

class _AttendanceCoord implements AttendanceCoordinator {
  @override
  void goBack() {}
}

class _FailNotifications implements NotificationService {
  @override
  Future<NotificationSnapshot> list() async => throw _boom;

  @override
  Future<int> markAllRead() async => 0;
}

class _FailSwaps implements SwapService {
  @override
  Future<List<SwapData>> list() async => throw _boom;

  @override
  Future<SwapData> create({
    required String title,
    required String subtitle,
  }) async => throw _boom;

  @override
  Future<void> cancel(String id) async => throw _boom;
}

class _FailAttendance implements AttendanceService {
  @override
  Future<AttendanceData> today() async => throw _boom;

  @override
  Future<AttendanceData> clock(String action, {String? time}) async =>
      throw _boom;
}

void main() {
  testWidgets('A4: Escalas mostra erro com Tentar novamente', (tester) async {
    final vm = ShiftsViewModel(
      coordinator: _ShiftsCoord(),
      service: FakeShiftService(error: _boom),
    );
    await tester.pumpWidget(_app(ShiftsView(viewModel: vm)));
    await tester.pumpAndSettle();

    expect(vm.errorMessage, 'Falha injetada no teste A4.');
    expect(find.text('Falha injetada no teste A4.'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
  });

  testWidgets('A4: Calendario mostra erro com Tentar novamente', (
    tester,
  ) async {
    final vm = CalendarViewModel(
      coordinator: _CalendarCoord(),
      service: FakeShiftService(error: _boom),
    );
    await tester.pumpWidget(_app(CalendarView(viewModel: vm)));
    await tester.pumpAndSettle();

    expect(find.text('Falha injetada no teste A4.'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
  });

  testWidgets('A4: Notificacoes mostra erro com Tentar novamente', (
    tester,
  ) async {
    final vm = NotificationsViewModel(
      coordinator: _NotifCoord(),
      service: _FailNotifications(),
    );
    await tester.pumpWidget(_app(NotificationsView(viewModel: vm)));
    await tester.pumpAndSettle();

    expect(find.text('Falha injetada no teste A4.'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
  });

  testWidgets('A4: Trocas mostra erro com Tentar novamente', (tester) async {
    final vm = SwapsViewModel(
      coordinator: _SwapsCoord(),
      service: _FailSwaps(),
    );
    await tester.pumpWidget(_app(SwapsView(viewModel: vm)));
    await tester.pumpAndSettle();

    expect(find.text('Falha injetada no teste A4.'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
  });

  testWidgets('A4: Ponto mostra erro com Tentar novamente', (tester) async {
    final vm = AttendanceViewModel(
      coordinator: _AttendanceCoord(),
      service: _FailAttendance(),
    );
    await tester.pumpWidget(_app(AttendanceView(viewModel: vm)));
    await tester.pumpAndSettle();

    expect(find.text('Falha injetada no teste A4.'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
  });
}
