import 'package:flutter/foundation.dart';

import '../../core/network/api_exception.dart';
import '../../shared/shift_formatter.dart';
import '../../data/models/shift.dart';
import '../../data/services/shift_service.dart';
import 'shift_detail_coordinator.dart';

/// State and actions of the shift detail scene.
class ShiftDetailViewModel extends ChangeNotifier {
  ShiftDetailViewModel({
    required this._shift,
    required this._shiftService,
    required this._coordinator,
  });

  Shift _shift;
  final ShiftService _shiftService;
  final ShiftDetailCoordinator _coordinator;

  bool _isLoading = false;
  String? _errorMessage;

  Shift get shift => _shift;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get canConfirm => _shift.status == ShiftStatus.pending && !_isLoading;
  bool get wasConfirmed => _shift.status == ShiftStatus.confirmed;

  /// Toast shown after a successful confirmation.
  String? get successMessage => _successMessage;
  String? _successMessage;

  /// How much of the shift has elapsed, used by the time rail.
  double get progress => ShiftFormatter.timeFraction(
        _shift.startTime,
        _shift.endTime,
      );

  void openSwap() => _coordinator.openSwap();
  void openAttendance() => _coordinator.openAttendance();

  Future<void> confirm() async {
    if (!canConfirm) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updated = await _shiftService.confirm(_shift.id);
      _shift = updated;
      _successMessage = 'Escala confirmada para ${_shift.date}.';
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Não foi possível confirmar a escala.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void back() => _coordinator.goBack();
}
