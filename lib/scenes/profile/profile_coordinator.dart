import '../../shared/app_navigator.dart';

/// Navegação fora da cena de perfil.
abstract interface class ProfileCoordinator {
  void goToLogin();
  void goBack();
}

class DefaultProfileCoordinator implements ProfileCoordinator {
  const DefaultProfileCoordinator();

  @override
  void goToLogin() {
    AppNavigator.key.currentState?.pushNamedAndRemoveUntil(
      '/login',
      (_) => false,
    );
  }

  @override
  void goBack() {
    final navigator = AppNavigator.key.currentState;
    if (navigator != null && navigator.canPop()) navigator.pop();
  }
}
