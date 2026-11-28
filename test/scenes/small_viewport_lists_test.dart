import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:cuco_mobile/scenes/attendance/attendance_coordinator.dart';
import 'package:cuco_mobile/scenes/attendance/attendance_view.dart';
import 'package:cuco_mobile/scenes/attendance/attendance_view_model.dart';
import 'package:cuco_mobile/scenes/calendar/calendar_coordinator.dart';
import 'package:cuco_mobile/scenes/calendar/calendar_view.dart';
import 'package:cuco_mobile/scenes/calendar/calendar_view_model.dart';
import 'package:cuco_mobile/scenes/forgot_password/forgot_password_coordinator.dart';
import 'package:cuco_mobile/scenes/forgot_password/forgot_password_view.dart';
import 'package:cuco_mobile/scenes/forgot_password/forgot_password_view_model.dart';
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
import '../fakes_prototype.dart';

class _CalendarCoord implements CalendarCoordinator {
  @override
  void openShiftDetail(dynamic shift) {}
}

class _ShiftsCoord implements ShiftsCoordinator {
  @override
  void openShiftDetail(dynamic shift) {}
}

class _NotificationsCoord implements NotificationsCoordinator {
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

class _ForgotCoord implements ForgotPasswordCoordinator {
  @override
  void goBack() {}

  @override
  void goToLogin() {}
}

Widget _app(Widget home) => MaterialApp(theme: AppTheme.light(), home: home);

Future<void> _pump(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 32));
  }
}

void _smallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 480);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('calendar does not overflow on a small viewport', (tester) async {
    _smallViewport(tester);
    await tester.pumpWidget(
      _app(
        CalendarView(
          viewModel: CalendarViewModel(
            coordinator: _CalendarCoord(),
            service: FakeShiftService(),
          ),
        ),
      ),
    );
    await _pump(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shifts list does not overflow on a small viewport', (
    tester,
  ) async {
    _smallViewport(tester);
    await tester.pumpWidget(
      _app(
        ShiftsView(
          viewModel: ShiftsViewModel(
            coordinator: _ShiftsCoord(),
            service: FakeShiftService(),
          ),
        ),
      ),
    );
    await _pump(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('notifications do not overflow on a small viewport', (
    tester,
  ) async {
    final vm = NotificationsViewModel(
      coordinator: _NotificationsCoord(),
      service: const FakeNotificationService(),
    );
    _smallViewport(tester);
    await tester.pumpWidget(_app(NotificationsView(viewModel: vm)));
    await _pump(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('swaps do not overflow on a small viewport', (tester) async {
    _smallViewport(tester);
    await tester.pumpWidget(
      _app(
        SwapsView(
          viewModel: SwapsViewModel(
            coordinator: _SwapsCoord(),
            service: const FakeSwapService(),
          ),
        ),
      ),
    );
    await _pump(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('attendance does not overflow on a small viewport', (
    tester,
  ) async {
    _smallViewport(tester);
    await tester.pumpWidget(
      _app(
        AttendanceView(
          viewModel: AttendanceViewModel(
            coordinator: _AttendanceCoord(),
            service: const FakeAttendanceService(),
          ),
        ),
      ),
    );
    await _pump(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('forgot password does not overflow on a small viewport', (
    tester,
  ) async {
    _smallViewport(tester);
    await tester.pumpWidget(
      _app(
        ForgotPasswordView(
          viewModel: ForgotPasswordViewModel(
            coordinator: _ForgotCoord(),
            recovery: const FakePasswordRecoveryService(),
          ),
        ),
      ),
    );
    await _pump(tester);
    expect(tester.takeException(), isNull);
  });
}
