import 'package:flutter/widgets.dart';

import '../../core/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../data/models/shift.dart';
import '../../data/services/shift_service.dart';
import '../../shared/app_session.dart';
import 'shift_detail_coordinator.dart';
import 'shift_detail_view.dart';
import 'shift_detail_view_model.dart';

/// Assembles the shift detail scene with its dependencies injected.
abstract final class ShiftDetailFactory {
  static Widget make({required Shift shift}) {
    final session = appSession.value;
    final client = ApiClient(
      baseUrl: AppConfig.baseUrl,
      token: session?.token,
    );
    final viewModel = ShiftDetailViewModel(
      shift: shift,
      shiftService: HttpShiftService(client),
      coordinator: const DefaultShiftDetailCoordinator(),
    );
    return ShiftDetailView(viewModel: viewModel);
  }
}
