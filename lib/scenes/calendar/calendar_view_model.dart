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

  /// Shift of the selected day, supplied by the data layer.
  ds.ShiftViewData get selectedShift => ds.ShiftViewData(
        id: 'shift-001',
        title: 'Recepção',
        sector: 'Turno da manhã',
        dateLabel: ShiftFormatter.dateLabel(
          '${_month.year}-${_month.month.toString().padLeft(2, '0')}-${_selectedDay.toString().padLeft(2, '0')}',
        ),
        timeLabel: '08:00 – 16:00',
        statusLabel: 'Confirmada',
        status: ds.ShiftStatus.confirmed,
      );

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
