import 'package:flutter/foundation.dart';

import '../../data/services/attendance_service.dart';
import 'attendance_coordinator.dart';
import '../../core/network/api_exception.dart';

/// Time-clock state. Entrada, pausa e saída vêm do servidor.
class AttendanceViewModel extends ChangeNotifier {
  AttendanceViewModel({required this.coordinator, required this.service}) {
    load();
  }

  final AttendanceCoordinator coordinator;
  final AttendanceService service;

  AttendanceData? _data;
  String? _message;
  String? _errorMessage;

  AttendanceData? get data => _data;
  String? get message => _message;
  String? get errorMessage => _errorMessage;

  /// Horário do aparelho apenas para o relógio; os registros vêm do servidor.
  String get clockLabel {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  String get entryLabel => _data?.entry ?? '--:--';
  String get breakLabel => _data?.breakTime ?? 'não registrada';
  String get workedLabel => _data?.worked ?? '0h00 trabalhadas';
  String get locationLabel => _data?.location ?? 'Local não informado';

  Future<void> load() async {
    try {
      _data = await service.today();
      _errorMessage = null;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Não foi possível carregar o ponto do dia.';
    }
    notifyListeners();
  }

  Future<void> registerPause() => _clock('break', 'Pausa registrada');

  Future<void> registerExit() => _clock('exit', 'Saída registrada');

  Future<void> _clock(String action, String label) async {
    try {
      _data = await service.clock(action);
      _message =
          '$label às ${action == 'exit' ? _data?.exit : _data?.breakTime}.';
    } catch (_) {
      _message = 'Não foi possível registrar. Tente novamente.';
    }
    notifyListeners();
  }

  void back() => coordinator.goBack();
}
