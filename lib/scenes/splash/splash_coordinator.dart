import '../../shared/app_navigator.dart';

/// Navigation out of the splash scene.
abstract interface class SplashCoordinator {
  void goToLogin();
  void goToHome();
}

class DefaultSplashCoordinator implements SplashCoordinator {
  const DefaultSplashCoordinator();

  @override
  void goToLogin() {
    AppNavigator.key.currentState?.pushReplacementNamed('/login');
  }

  @override
  void goToHome() {
    AppNavigator.key.currentState?.pushReplacementNamed('/main');
  }
}
