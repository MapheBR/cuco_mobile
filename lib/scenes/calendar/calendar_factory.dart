import 'package:flutter/widgets.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../data/services/shift_service.dart';
import '../../shared/app_session.dart';
import 'calendar_coordinator.dart';
import 'calendar_view.dart';
import 'calendar_view_model.dart';

abstract final class CalendarFactory {
  static Widget make() => CalendarView(
    viewModel: CalendarViewModel(
      coordinator: const DefaultCalendarCoordinator(),
      service: HttpShiftService(
        ApiClient(baseUrl: AppConfig.baseUrl, token: appSession.value?.token),
      ),
    ),
  );
}
