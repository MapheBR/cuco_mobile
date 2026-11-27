import 'package:flutter/widgets.dart';

import 'forgot_password_coordinator.dart';
import 'forgot_password_view.dart';
import 'forgot_password_view_model.dart';

abstract final class ForgotPasswordFactory {
  static Widget make() => ForgotPasswordView(
        viewModel: ForgotPasswordViewModel(
          coordinator: const DefaultForgotPasswordCoordinator(),
        ),
      );
}
