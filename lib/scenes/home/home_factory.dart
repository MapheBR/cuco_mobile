import 'package:flutter/widgets.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/attendance_service.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/shift_service.dart';
import '../../shared/app_session.dart';
import 'home_coordinator.dart';
import 'home_view.dart';
import 'home_view_model.dart';

/// Assembles the dashboard scene with its dependencies injected.
abstract final class HomeFactory {
  static Widget make({required AppSession session}) {
    final client = ApiClient(baseUrl: AppConfig.baseUrl, token: session.token);
    final viewModel = HomeViewModel(
      shiftService: HttpShiftService(client),
      authService: HttpAuthService(client),
      notifications: NotificationService(client),
      attendance: AttendanceService(client),
      user: session.user,
      coordinator: const DefaultHomeCoordinator(),
    );
    return HomeView(viewModel: viewModel);
  }
}
