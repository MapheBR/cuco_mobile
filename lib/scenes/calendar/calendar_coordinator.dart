import '../../data/models/shift.dart';
import '../../shared/app_navigator.dart';

abstract interface class CalendarCoordinator {
  void openShiftDetail(Shift shift);
}

class DefaultCalendarCoordinator implements CalendarCoordinator {
  const DefaultCalendarCoordinator();

  @override
  void openShiftDetail(Shift shift) {
    AppNavigator.key.currentState
        ?.pushNamed('/shift-detail', arguments: shift);
  }
}
