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
  /// Fallback used when the scene is opened by a deep link.
  static const Shift previewShift = Shift(
    id: 'shift-001',
    title: 'Recepção',
    sector: 'Turno da manhã',
    date: '2026-11-28',
    startTime: '08:00',
    endTime: '16:00',
    status: ShiftStatus.confirmed,
    collaboratorId: 'user-1',
    collaboratorName: 'Ana Ribeiro',
    notes: null,
    createdAt: '2026-11-20T10:00:00Z',
  );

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
