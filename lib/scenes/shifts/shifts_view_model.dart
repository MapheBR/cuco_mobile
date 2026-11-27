import 'package:cuco_design_system/cuco_design_system.dart' as ds;
import 'package:flutter/foundation.dart';

import '../../data/models/shift.dart';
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
}
