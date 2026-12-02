import 'dart:async';

import '../../data/models/user.dart';
import '../../shared/app_navigator.dart';
import '../../shared/app_session.dart';
import '../../shared/session_manager.dart';

/// Navegação fora da tela de login.
abstract interface class LoginCoordinator {
  void goToHome(User user, String token);
  void goToForgotPassword();
}

/// Guarda a sessão (token só no secure storage) e abre a casca das abas.
class DefaultLoginCoordinator implements LoginCoordinator {
  const DefaultLoginCoordinator();

  @override
  void goToHome(User user, String token) {
    unawaited(SessionManager.save(AppSession(user: user, token: token)));
    unawaited(SessionManager.saveLastEmail(user.email));
    final route = user.role == 'admin' ? '/admin' : '/main';
    AppNavigator.key.currentState?.pushReplacementNamed(route);
  }

  @override
  void goToForgotPassword() {
    AppNavigator.key.currentState?.pushNamed('/forgot-password');
  }
}
