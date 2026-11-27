import 'package:flutter/widgets.dart';

import '../../core/config/app_config.dart';
import 'login_coordinator.dart';
import 'login_view.dart';
import 'login_view_model.dart';
import 'server_login.dart';

/// Assembles the login scene, injecting its dependencies into the ViewModel.
abstract final class LoginFactory {
  static Widget make({
    ServerLogin? serverLogin,
    LoginCoordinator? coordinator,
  }) {
    final viewModel = LoginViewModel(
      serverLogin: serverLogin ??
          ServerLoginFactory.http(baseUrl: AppConfig.baseUrl),
      coordinator: coordinator ?? const DefaultLoginCoordinator(),
    );
    return LoginView(viewModel: viewModel);
  }
}

/*
   server      = ServerLogin()
   coordinator = LoginCoordinator()
   viewModel   = ViewModel(server, coordinator) // injecao de dependencia
   view        = View(viewModel)                // injecao de dependencia
   factory.make() -> View (tela pronta para uso, visual e logica)
*/
