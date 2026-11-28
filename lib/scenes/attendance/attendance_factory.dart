import 'package:flutter/widgets.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../data/services/attendance_service.dart';
import '../../shared/app_session.dart';
import 'attendance_coordinator.dart';
import 'attendance_view.dart';
import 'attendance_view_model.dart';

abstract final class AttendanceFactory {
  static Widget make() => AttendanceView(
    viewModel: AttendanceViewModel(
      coordinator: const DefaultAttendanceCoordinator(),
      service: AttendanceService(
        ApiClient(baseUrl: AppConfig.baseUrl, token: appSession.value?.token),
      ),
    ),
  );
}
