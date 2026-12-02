import 'package:cuco_design_system/cuco_design_system.dart' as ds;
import 'package:flutter/foundation.dart';

import '../../data/models/shift.dart';
import '../../data/services/shift_service.dart';
import '../../shared/shift_formatter.dart';
import 'shifts_coordinator.dart';
import '../../core/network/api_exception.dart';

/// Filtered, week-grouped shift list state backed by the real API.
class ShiftsViewModel extends ChangeNotifier {
  ShiftsViewModel({required this.coordinator, required this.service}) {
    load();
  }

  final ShiftsCoordinator coordinator;
  final ShiftService service;

  ds.ShiftFilter _filter = ds.ShiftFilter.all;
  List<Shift> _shifts = <Shift>[];
  String? _errorMessage;
  bool _isLoading = false;

  ds.ShiftFilter get filter => _filter;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  List<Shift> get shifts => List<Shift>.unmodifiable(_shifts);

  String get weekLabel {
    final first = _shifts.isEmpty
        ? null
        : ShiftFormatter.parseDate(_shifts.first.date);
    return first == null
        ? 'Nenhuma escala'
        : 'Semana de ${first.day} ${ShiftFormatter.monthLabel(first)}';
  }

  /// Presentation-ready items — the View never builds DTOs.
  List<ds.ShiftViewData> get items {
    final status = _apiStatus;
    return _shifts
        .where((shift) => status == null || shift.status == status)
        .map(_toViewData)
        .toList(growable: false);
  }

  ds.ShiftViewData _toViewData(Shift shift) => ds.ShiftViewData(
    id: shift.id,
    title: shift.title,
    sector: shift.sector,
    dateLabel: ShiftFormatter.dateLabel(shift.date),
    timeLabel: ShiftFormatter.timeRange(shift.startTime, shift.endTime),
    statusLabel: shift.status.label,
    status: switch (shift.status) {
      ShiftStatus.confirmed => ds.ShiftStatus.confirmed,
      ShiftStatus.pending => ds.ShiftStatus.pending,
      ShiftStatus.cancelled => ds.ShiftStatus.cancelled,
    },
  );

  ShiftStatus? get _apiStatus => switch (_filter) {
    ds.ShiftFilter.all => null,
    ds.ShiftFilter.confirmed => ShiftStatus.confirmed,
    ds.ShiftFilter.pending => ShiftStatus.pending,
    ds.ShiftFilter.cancelled => ShiftStatus.cancelled,
  };

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      final page = await service.listShifts(status: _apiStatus);
      _shifts = List<Shift>.unmodifiable(page.items);
      _errorMessage = null;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Não foi possível carregar suas escalas.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setFilter(ds.ShiftFilter value) async {
    if (_filter == value) return;
    _filter = value;
    await load();
  }

  void openShift(Shift shift) => coordinator.openShiftDetail(shift);

  void openShiftById(String id) {
    for (final shift in _shifts) {
      if (shift.id == id) {
        coordinator.openShiftDetail(shift);
        return;
      }
    }
  }
}
