import 'package:flutter/material.dart';

import '../../data/models/user.dart';
import '../../shared/app_navigator.dart';
import '../../shared/app_session.dart';
import '../home/home_factory.dart';

/// Navigation out of the login scene.
abstract interface class LoginCoordinator {
  void goToHome(User user, String token);
  void goToForgotPassword();
}

/// Pushes the dashboard and stores the signed-in session.
class DefaultLoginCoordinator implements LoginCoordinator {
  const DefaultLoginCoordinator();

  @override
  void goToHome(User user, String token) {
    final session = AppSession(user: user, token: token);
    appSession.value = session;
    AppNavigator.key.currentState?.pushReplacement(
      MaterialPageRoute<void>(builder: (_) => HomeFactory.make(session: session)),
    );
  }

  @override
  void goToForgotPassword() {
    AppNavigator.key.currentState?.pushNamed('/forgot-password');
  }
}
