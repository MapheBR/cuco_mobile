import 'dart:async';

import '../../data/models/shift.dart';
import '../../data/models/user.dart';
import '../../shared/app_navigator.dart';
import '../../shared/session_manager.dart';

/// Navigation out of the dashboard scene (v4: four tabs + shortcuts).
abstract interface class HomeCoordinator {
  void openShiftDetail(Shift shift);
  void openProfile(User user);
  void goToProfile(User user);
  void goToLogin();
  void openCalendar();
  void openShifts();
  void openSwaps();
  void openNotifications();
  void openAttendance();
}

class DefaultHomeCoordinator implements HomeCoordinator {
  const DefaultHomeCoordinator();

  void _push(String route) {
    AppNavigator.key.currentState?.pushNamed(route);
  }

  @override
  void openShiftDetail(Shift shift) {
    AppNavigator.key.currentState?.pushNamed('/shift-detail', arguments: shift);
  }

  @override
  void openProfile(User user) => _push('/profile');

  @override
  void goToProfile(User user) => openProfile(user);

  @override
  void goToLogin() {
    unawaited(SessionManager.clear());
    AppNavigator.key.currentState?.pushNamedAndRemoveUntil(
      '/login',
      (_) => false,
    );
  }

  @override
  void openCalendar() => _push('/calendar');

  @override
  void openShifts() => _push('/shifts');

  @override
  void openSwaps() => _push('/swaps');

  @override
  void openNotifications() => _push('/notifications');

  @override
  void openAttendance() => _push('/attendance');
}
