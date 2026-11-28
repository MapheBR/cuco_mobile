import 'package:flutter/widgets.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../data/services/shift_service.dart';
import '../../shared/app_session.dart';
import 'shifts_coordinator.dart';
import 'shifts_view.dart';
import 'shifts_view_model.dart';

abstract final class ShiftsFactory {
  static Widget make() => ShiftsView(
    viewModel: ShiftsViewModel(
      coordinator: const DefaultShiftsCoordinator(),
      service: HttpShiftService(
        ApiClient(baseUrl: AppConfig.baseUrl, token: appSession.value?.token),
      ),
    ),
  );
}
