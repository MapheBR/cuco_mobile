import '../../shared/app_navigator.dart';

abstract interface class ForgotPasswordCoordinator {
  void goBack();
  void goToLogin();
}

class DefaultForgotPasswordCoordinator implements ForgotPasswordCoordinator {
  const DefaultForgotPasswordCoordinator();

  @override
  void goBack() {
    final navigator = AppNavigator.key.currentState;
    if (navigator != null && navigator.canPop()) navigator.pop();
  }

  @override
  void goToLogin() {
    AppNavigator.key.currentState?.pushReplacementNamed('/login');
  }
}
