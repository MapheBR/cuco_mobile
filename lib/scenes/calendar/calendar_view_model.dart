import 'package:cuco_design_system/cuco_design_system.dart' as ds;
import 'package:flutter/foundation.dart';

import '../../data/models/shift.dart';
import '../../data/services/shift_service.dart';
import '../../shared/shift_formatter.dart';
import '../../shared/shift_presentation.dart';
import 'calendar_coordinator.dart';
import '../../core/network/api_exception.dart';

/// Month state of the calendar scene, backed by the real shift list.
class CalendarViewModel extends ChangeNotifier {
  CalendarViewModel({required this.coordinator, required this.service}) {
    load();
  }

  final CalendarCoordinator coordinator;
  final ShiftService service;

  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  int _selectedDay = DateTime.now().day;
  List<Shift> _shifts = <Shift>[];
  String? _errorMessage;

  DateTime get month => _month;
  int get selectedDay => _selectedDay;
  String? get errorMessage => _errorMessage;

  String get monthLabel {
    final name = ShiftFormatter.monthLabel(_month).split(' ').first;
    return '$name ${_month.year}';
  }

  String get selectedDayLabel {
    final date = DateTime(_month.year, _month.month, _selectedDay);
    return ShiftFormatter.fullDayLabel(date);
  }

  String get _selectedIso =>
      '${_month.year}-${_month.month.toString().padLeft(2, '0')}-'
      '${_selectedDay.toString().padLeft(2, '0')}';

  bool _belongsToMonth(Shift shift) {
    final date = ShiftFormatter.parseDate(shift.date);
    return date != null &&
        date.year == _month.year &&
        date.month == _month.month;
  }

  Map<int, ds.ShiftStatus> get markers {
    final result = <int, ds.ShiftStatus>{};
    for (final shift in _shifts.where(_belongsToMonth)) {
      final day = ShiftFormatter.parseDate(shift.date)?.day;
      if (day == null) continue;
      final status = switch (shift.status) {
        ShiftStatus.confirmed => ds.ShiftStatus.confirmed,
        ShiftStatus.pending => ds.ShiftStatus.pending,
        ShiftStatus.cancelled => ds.ShiftStatus.cancelled,
      };
      result[day] = status;
    }
    return result;
  }

  /// Shift of the selected day, mapped by the shared presentation layer.
  ds.ShiftViewData? get selectedShift {
    final found = _shifts
        .where((shift) => shift.date == _selectedIso)
        .map(ShiftPresentation.toViewData)
        .toList(growable: false);
    return found.isEmpty ? null : found.first;
  }

  Future<void> load() async {
    try {
      final page = await service.listShifts(perPage: 50);
      _shifts = List<Shift>.unmodifiable(page.items);
      _errorMessage = null;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Não foi possível carregar o calendário.';
    }
    notifyListeners();
  }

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

  void openSelectedShift() {
    for (final shift in _shifts) {
      if (shift.date == _selectedIso) {
        coordinator.openShiftDetail(shift);
        return;
      }
    }
  }
}
