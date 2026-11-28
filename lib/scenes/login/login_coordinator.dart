import '../../data/models/user.dart';
import '../../shared/app_navigator.dart';
import '../../shared/app_session.dart';

/// Navegação fora da tela de login.
abstract interface class LoginCoordinator {
  void goToHome(User user, String token);
  void goToForgotPassword();
}

/// Guarda a sessão e abre a casca persistente das abas principais.
class DefaultLoginCoordinator implements LoginCoordinator {
  const DefaultLoginCoordinator();

  @override
  void goToHome(User user, String token) {
    appSession.value = AppSession(user: user, token: token);
    AppNavigator.key.currentState?.pushReplacementNamed('/main');
  }

  @override
  void goToForgotPassword() {
    AppNavigator.key.currentState?.pushNamed('/forgot-password');
  }
}
