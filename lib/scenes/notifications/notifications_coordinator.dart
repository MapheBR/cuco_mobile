import '../../shared/app_navigator.dart';

abstract interface class NotificationsCoordinator {
  void goBack();
}

class DefaultNotificationsCoordinator implements NotificationsCoordinator {
  const DefaultNotificationsCoordinator();

  @override
  void goBack() {
    final navigator = AppNavigator.key.currentState;
    if (navigator != null && navigator.canPop()) navigator.pop();
  }
}
