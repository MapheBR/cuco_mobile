import 'package:flutter/foundation.dart';

import 'attendance_coordinator.dart';

/// Time-clock state. Times come from the server in a real backend.
class AttendanceViewModel extends ChangeNotifier {
  AttendanceViewModel({required this.coordinator});

  final AttendanceCoordinator coordinator;

  String get clockLabel => '10:42';
  String get entryLabel => '08:00';
  String get workedLabel => '2h42 trabalhadas';
  String? get message => _message;

  String? _message;

  void registerPause() {
    _message = 'Pausa registrada às 10:42.';
    notifyListeners();
  }

  void registerExit() {
    _message = 'Saída registrada às 10:42.';
    notifyListeners();
  }

  void back() => coordinator.goBack();
}
