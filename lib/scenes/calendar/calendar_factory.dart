import 'package:flutter/widgets.dart';

import 'calendar_coordinator.dart';
import 'calendar_view.dart';
import 'calendar_view_model.dart';

abstract final class CalendarFactory {
  static Widget make() => CalendarView(
        viewModel: CalendarViewModel(
          coordinator: const DefaultCalendarCoordinator(),
        ),
      );
}
