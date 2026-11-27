import 'package:cuco_design_system/cuco_design_system.dart' as ds;
import 'package:flutter/foundation.dart';

import '../../shared/shift_formatter.dart';
import 'calendar_coordinator.dart';

/// Month state of the calendar scene.
class CalendarViewModel extends ChangeNotifier {
  CalendarViewModel({required this.coordinator});

  final CalendarCoordinator coordinator;

  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  int _selectedDay = DateTime.now().day;

  DateTime get month => _month;
  int get selectedDay => _selectedDay;
  String get monthLabel {
    final name = ShiftFormatter.monthLabel(_month).split(' ').first;
    return '$name ${_month.year}';
  }

  String get selectedDayLabel {
    final date = DateTime(_month.year, _month.month, _selectedDay);
    return ShiftFormatter.fullDayLabel(date);
  }

  Map<int, ds.ShiftStatus> get markers => <int, ds.ShiftStatus>{
        8: ds.ShiftStatus.confirmed,
        28: ds.ShiftStatus.confirmed,
        29: ds.ShiftStatus.pending,
        5: ds.ShiftStatus.pending,
      };

  void previousMonth() {
    _month = DateTime(_month.year, _month.month - 1);
    _selectedDay = 1;
    notifyListeners();
  }

  void nextMonth() {
    _month = DateTime(_month.year, _month.month + 1);
    _selectedDay = 1;
    notifyListeners();
  }

  void selectDay(int day) {
    _selectedDay = day;
    notifyListeners();
  }
}
