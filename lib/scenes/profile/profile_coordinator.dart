import '../../shared/app_navigator.dart';
import '../../shared/main_tab_coordinator.dart';

/// Navigation out of the profile scene.
abstract interface class ProfileCoordinator {
  void goToLogin();
  void goBack();
}

class DefaultProfileCoordinator implements ProfileCoordinator {
  const DefaultProfileCoordinator();

  @override
  void goToLogin() {
    AppNavigator.key.currentState?.pushNamedAndRemoveUntil('/login', (_) => false);
  }

  @override
  void goBack() {
    final navigator = AppNavigator.key.currentState;
    if (navigator != null && navigator.canPop()) {
      navigator.pop();
      return;
    }
    // With the fixed tab bar the profile is the root route: "Voltar" must
    // still take the user somewhere, so it opens the Início tab.
    const MainTabCoordinator().open(MainTabs.home);
  }
}
