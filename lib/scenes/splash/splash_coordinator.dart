import '../../shared/app_navigator.dart';

/// Navigation out of the splash scene.
abstract interface class SplashCoordinator {
  void goToLogin();
}

class DefaultSplashCoordinator implements SplashCoordinator {
  const DefaultSplashCoordinator();

  @override
  void goToLogin() {
    AppNavigator.key.currentState?.pushReplacementNamed('/login');
  }
}
