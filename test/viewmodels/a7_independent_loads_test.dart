import 'package:cuco_mobile/core/network/api_exception.dart';
import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/data/models/user.dart';
import 'package:cuco_mobile/data/services/attendance_service.dart';
import 'package:cuco_mobile/data/services/notification_service.dart';
import 'package:cuco_mobile/scenes/home/home_coordinator.dart';
import 'package:cuco_mobile/scenes/home/home_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

class _FailingNotifications implements NotificationService {
  @override
  Future<NotificationSnapshot> list() async {
    throw const ApiException(
      statusCode: 500,
      code: 'internal_error',
      message: 'Falha injetada no teste A7.',
    );
  }

  @override
  Future<int> markAllRead() async => 0;
}

class _Attendance implements AttendanceService {
  @override
  Future<AttendanceData> today() async => const AttendanceData(
        date: '2026-12-01',
        entry: '08:00',
        breakTime: null,
        exit: null,
        worked: null,
        location: 'Recepção',
      );

  @override
  Future<AttendanceData> clock(String action, {String? time}) async => today();
}

class _HomeCoord implements HomeCoordinator {
  @override
  void openShiftDetail(Shift shift) {}
  @override
  void openProfile(User user) {}
  @override
  void goToProfile(User user) {}
  @override
  void goToLogin() {}
  @override
  void openCalendar() {}
  @override
  void openShifts() {}
  @override
  void openSwaps() {}
  @override
  void openNotifications() {}
  @override
  void openAttendance() {}
}

void main() {
  test('A7: falha nas notificacoes nao apaga escalas nem summary', () async {
    final vm = HomeViewModel(
      shiftService: FakeShiftService(),
      authService: FakeAuthService(),
      user: fakeUser,
      coordinator: _HomeCoord(),
      notifications: _FailingNotifications(),
      attendance: _Attendance(),
    );

    await vm.load();

    expect(vm.shifts, hasLength(2));
    expect(vm.totalLabel, '2');
    expect(vm.confirmedLabel, '1');
    expect(vm.isOnShift, isTrue);
    expect(vm.unreadCount, 0);
  });
}
