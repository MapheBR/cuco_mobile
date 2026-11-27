import '../../shared/app_navigator.dart';

abstract interface class SwapsCoordinator {
  void goBack();
}

class DefaultSwapsCoordinator implements SwapsCoordinator {
  const DefaultSwapsCoordinator();

  @override
  void goBack() {
    final navigator = AppNavigator.key.currentState;
    if (navigator != null && navigator.canPop()) navigator.pop();
  }
}
