import 'package:cuco_design_system/cuco_design_system.dart' as ds;
import 'package:flutter/foundation.dart';

import '../../data/models/shift.dart';
import '../../shared/main_tab_coordinator.dart';
import '../../shared/shift_formatter.dart';
import 'shifts_coordinator.dart';

/// Filtered, week-grouped shift list state.
class ShiftsViewModel extends ChangeNotifier {
  ShiftsViewModel({required this.coordinator});

  final ShiftsCoordinator coordinator;

  ds.ShiftFilter _filter = ds.ShiftFilter.all;
  List<Shift> _shifts = <Shift>[];
  String? _errorMessage;

  ds.ShiftFilter get filter => _filter;
  String? get errorMessage => _errorMessage;
  List<Shift> get shifts => List<Shift>.unmodifiable(_shifts);
  String get weekLabel => 'Semana de 28 nov';

  /// Presentation-ready items — the View never builds DTOs.
  List<ds.ShiftViewData> get items => _shifts.map(_toViewData).toList();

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

  void load() {
    _shifts = <Shift>[
      Shift(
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
      ),
      Shift(
        id: 'shift-004',
        title: 'Suporte',
        sector: 'Turno da tarde',
        date: '2026-11-29',
        startTime: '13:00',
        endTime: '21:00',
        status: ShiftStatus.pending,
        collaboratorId: 'user-1',
        collaboratorName: 'Ana Ribeiro',
        notes: null,
        createdAt: '2026-11-20T10:00:00Z',
      ),
    ];
    notifyListeners();
  }

  void setFilter(ds.ShiftFilter value) {
    _filter = value;
    notifyListeners();
  }

  void openShift(Shift shift) => coordinator.openShiftDetail(shift);
  void openTab(int index) => const MainTabCoordinator().open(index);

  void openShiftById(String id) {
    for (final shift in _shifts) {
      if (shift.id == id) {
        coordinator.openShiftDetail(shift);
        return;
      }
    }
  }
}
