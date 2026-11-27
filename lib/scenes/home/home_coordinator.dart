import 'package:flutter/material.dart';

import '../../data/models/shift.dart';
import '../../data/models/user.dart';
import '../../shared/app_navigator.dart';
import '../profile/profile_factory.dart';
import '../shift_detail/shift_detail_factory.dart';

/// Navigation out of the dashboard scene.
abstract interface class HomeCoordinator {
  void openShiftDetail(Shift shift);
  void goToProfile(User user);
  void goToLogin();
}

class DefaultHomeCoordinator implements HomeCoordinator {
  const DefaultHomeCoordinator();

  @override
  void openShiftDetail(Shift shift) {
    AppNavigator.key.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => ShiftDetailFactory.make(shift: shift),
      ),
    );
  }

  @override
  void goToProfile(User user) {
    AppNavigator.key.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileFactory.make(user: user),
      ),
    );
  }

  @override
  void goToLogin() {
    AppNavigator.key.currentState?.pushNamedAndRemoveUntil('/login', (_) => false);
  }
}
