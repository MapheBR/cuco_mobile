import 'package:flutter/widgets.dart';

import '../../shared/app_session.dart';
import 'splash_coordinator.dart';
import 'splash_view.dart';
import 'splash_view_model.dart';

/// Assembles the splash scene with its dependencies injected.
abstract final class SplashFactory {
  static Widget make() {
    return SplashView(
      viewModel: SplashViewModel(
        coordinator: const DefaultSplashCoordinator(),
        hasSession: appSession.value != null,
      ),
    );
  }
}
