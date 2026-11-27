import 'package:flutter/widgets.dart';

import 'shifts_coordinator.dart';
import 'shifts_view.dart';
import 'shifts_view_model.dart';

abstract final class ShiftsFactory {
  static Widget make() => ShiftsView(
        viewModel: ShiftsViewModel(
          coordinator: const DefaultShiftsCoordinator(),
        ),
      );
}
