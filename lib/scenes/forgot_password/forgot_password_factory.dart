import 'package:flutter/widgets.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../data/services/password_recovery_service.dart';
import '../../shared/app_session.dart';
import 'forgot_password_coordinator.dart';
import 'forgot_password_view.dart';
import 'forgot_password_view_model.dart';

abstract final class ForgotPasswordFactory {
  static Widget make() => ForgotPasswordView(
    viewModel: ForgotPasswordViewModel(
      coordinator: const DefaultForgotPasswordCoordinator(),
      recovery: PasswordRecoveryService(
        ApiClient(baseUrl: AppConfig.baseUrl, token: appSession.value?.token),
      ),
    ),
  );
}
