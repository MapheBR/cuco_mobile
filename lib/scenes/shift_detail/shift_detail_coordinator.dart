import '../../shared/app_navigator.dart';

/// Navigation out of the shift detail scene.
abstract interface class ShiftDetailCoordinator {
  void goBack();
}

class DefaultShiftDetailCoordinator implements ShiftDetailCoordinator {
  const DefaultShiftDetailCoordinator();

  @override
  void goBack() {
    final navigator = AppNavigator.key.currentState;
    if (navigator != null && navigator.canPop()) navigator.pop();
  }
}
