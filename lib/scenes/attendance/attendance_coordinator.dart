import '../../shared/app_navigator.dart';

abstract interface class AttendanceCoordinator {
  void goBack();
}

class DefaultAttendanceCoordinator implements AttendanceCoordinator {
  const DefaultAttendanceCoordinator();

  @override
  void goBack() {
    final navigator = AppNavigator.key.currentState;
    if (navigator != null && navigator.canPop()) navigator.pop();
  }
}
