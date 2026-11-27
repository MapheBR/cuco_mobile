import 'package:flutter/widgets.dart';

import 'attendance_coordinator.dart';
import 'attendance_view.dart';
import 'attendance_view_model.dart';

abstract final class AttendanceFactory {
  static Widget make() => AttendanceView(
        viewModel: AttendanceViewModel(
          coordinator: const DefaultAttendanceCoordinator(),
        ),
      );
}
