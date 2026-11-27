import '../../data/models/shift.dart';
import '../../shared/app_navigator.dart';

abstract interface class ShiftsCoordinator {
  void openShiftDetail(Shift shift);
}

class DefaultShiftsCoordinator implements ShiftsCoordinator {
  const DefaultShiftsCoordinator();

  @override
  void openShiftDetail(Shift shift) {
    AppNavigator.key.currentState
        ?.pushNamed('/shift-detail', arguments: shift);
  }
}
