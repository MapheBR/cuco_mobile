import 'package:flutter/foundation.dart';

import '../../data/models/admin_employee.dart';
import '../../data/services/admin_service.dart';

/// ViewModel da area administrativa; dados sempre vem do servidor.
class AdminEmployeesViewModel extends ChangeNotifier {
  AdminEmployeesViewModel({required this._service});

  final AdminService _service;

  List<AdminEmployee> _employees = <AdminEmployee>[];
  bool _loading = false;
  String? _error;
  AdminEmployee? _selected;
  String? _selectedId;
  bool _selectedLoading = false;
  String? _selectedError;

  List<AdminEmployee> get employees => List<AdminEmployee>.unmodifiable(_employees);
  bool get loading => _loading;
  String? get error => _error;
  bool get isEmpty => !_loading && _error == null && _employees.isEmpty;
  AdminEmployee? get selected => _selected;
  bool get selectedLoading => _selectedLoading;
  String? get selectedError => _selectedError;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final page = await _service.listEmployees();
      _employees = page.items
          .where((employee) => employee.role == 'collaborator')
          .toList(growable: false);
    } catch (_) {
      _error = 'Nao foi possivel carregar funcionarios.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> retry() => load();

  void clearSelection() {
    _selected = null;
    _selectedId = null;
    _selectedError = null;
    _selectedLoading = false;
    notifyListeners();
  }

  Future<void> retryDetail() async {
    final id = _selectedId;
    if (id == null) return;
    await selectEmployee(id);
  }

  Future<void> selectEmployee(String id) async {
    _selectedId = id;
    _selectedLoading = true;
    _selectedError = null;
    notifyListeners();
    try {
      _selected = await _service.employee(id);
    } catch (_) {
      _selected = null;
      _selectedError = 'Nao foi possivel carregar funcionario.';
    } finally {
      _selectedLoading = false;
      notifyListeners();
    }
  }
}
