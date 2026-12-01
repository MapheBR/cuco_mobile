import 'package:cuco_mobile/data/models/shift.dart';
import 'package:cuco_mobile/data/models/user.dart';
import 'package:cuco_mobile/data/services/attendance_service.dart';
import 'package:cuco_mobile/data/services/notification_service.dart';
import 'package:cuco_mobile/data/services/swap_service.dart';
import 'package:cuco_mobile/scenes/home/home_coordinator.dart';
import 'package:cuco_mobile/scenes/home/home_view_model.dart';
import 'package:cuco_mobile/scenes/swaps/swaps_coordinator.dart';
import 'package:cuco_mobile/scenes/swaps/swaps_view_model.dart';
import 'package:cuco_mobile/shared/app_events.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

class _ToggleNotifications implements NotificationService {
  int unreadCount = 1;

  @override
  Future<NotificationSnapshot> list() async =>
      NotificationSnapshot(items: const [], unreadCount: unreadCount);

  @override
  Future<int> markAllRead() async => 0;
}

class _ListSpy implements SwapService {
  int listCalls = 0;

  @override
  Future<List<SwapData>> list() async {
    listCalls++;
    return const [];
  }

  @override
  Future<SwapData> create({required String title, required String subtitle}) async =>
      SwapData(id: 'x', title: title, subtitle: subtitle, status: 'awaiting');

  @override
  Future<void> cancel(String id) async {}
}

class _Attendance implements AttendanceService {
  @override
  Future<AttendanceData> today() async => const AttendanceData(
        date: '2026-12-01',
        entry: null,
        breakTime: null,
        exit: null,
        worked: null,
        location: '',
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

class _SwapsCoord implements SwapsCoordinator {
  @override
  void goBack() {}
}

void main() {
  testWidgets('C4: sino atualiza quando a revisao de notificacoes muda', (
    tester,
  ) async {
    final notifications = _ToggleNotifications();
    final home = HomeViewModel(
      shiftService: FakeShiftService(),
      authService: FakeAuthService(),
      user: fakeUser,
      coordinator: _HomeCoord(),
      notifications: notifications,
      attendance: _Attendance(),
    );
    await home.load();
    expect(home.unreadCount, 1);

    notifications.unreadCount = 0;
    notificationRevision.value++;
    await tester.pumpAndSettle();

    expect(home.unreadCount, 0);
    home.dispose();
  });

  testWidgets('C4: aba Trocas recarrega quando a revisao muda', (tester) async {
    final spy = _ListSpy();
    final vm = SwapsViewModel(coordinator: _SwapsCoord(), service: spy);
    await tester.pumpAndSettle();
    final before = spy.listCalls;

    swapRevision.value++;
    await tester.pumpAndSettle();

    expect(spy.listCalls, greaterThan(before));
    vm.dispose();
  });
}
