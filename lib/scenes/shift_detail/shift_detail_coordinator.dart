import '../../shared/app_navigator.dart';

/// Navigation out of the shift detail scene.
abstract interface class ShiftDetailCoordinator {
  void goBack();
  void openSwap();
  void openAttendance();
}

class DefaultShiftDetailCoordinator implements ShiftDetailCoordinator {
  const DefaultShiftDetailCoordinator();

  @override
  void goBack() {
    final navigator = AppNavigator.key.currentState;
    if (navigator != null && navigator.canPop()) navigator.pop();
  }

  @override
  void openSwap() {
    AppNavigator.key.currentState?.pushNamed('/swaps');
  }

  @override
  void openAttendance() {
    AppNavigator.key.currentState?.pushNamed('/attendance');
  }
}
