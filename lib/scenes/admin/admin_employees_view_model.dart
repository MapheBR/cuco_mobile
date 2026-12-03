import 'package:flutter/foundation.dart';

import '../../data/models/admin_employee.dart';
import '../../data/services/admin_service.dart';
import '../../data/services/swap_service.dart';

/// Resumo exibido no dashboard; todos os valores vem do servidor.
class AdminDashboardSummary {
  const AdminDashboardSummary({
    this.employees = 0,
    this.confirmedShifts = 0,
    this.hoursInMonth = 0,
    this.swaps = 0,
  });

  final int employees;
  final int confirmedShifts;
  final double hoursInMonth;
  final int swaps;
}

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
  AdminDashboardSummary _dashboard = const AdminDashboardSummary();
  List<SwapData> _swaps = <SwapData>[];
  bool _dashboardLoading = false;
  bool _dashboardPartial = false;

  List<AdminEmployee> get employees => List<AdminEmployee>.unmodifiable(_employees);
  bool get loading => _loading;
  String? get error => _error;
  bool get isEmpty => !_loading && _error == null && _employees.isEmpty;
  AdminEmployee? get selected => _selected;
  bool get selectedLoading => _selectedLoading;
  String? get selectedError => _selectedError;
  AdminDashboardSummary get dashboard => _dashboard;
  List<SwapData> get swaps => List<SwapData>.unmodifiable(_swaps);
  bool get dashboardLoading => _dashboardLoading;
  bool get dashboardPartial => _dashboardPartial;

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
    if (_error == null) await _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    _dashboardLoading = true;
    _dashboardPartial = false;
    notifyListeners();

    final details = <AdminEmployee>[];
    var failed = false;
    for (final employee in _employees) {
      try {
        details.add(await _service.employee(employee.id));
      } catch (_) {
        failed = true;
      }
    }

    _swaps = details
        .expand((employee) => employee.trocas)
        .toList(growable: false);
    _dashboard = AdminDashboardSummary(
      employees: _employees.length,
      confirmedShifts: details
          .expand((employee) => employee.escalas)
          .where((shift) => shift.status.name == 'confirmed')
          .length,
      hoursInMonth: details.fold<double>(
        0,
        (total, employee) => total + employee.horasNoMes,
      ),
      swaps: details.fold<int>(
        0,
        (total, employee) => total + employee.trocas.length,
      ),
    );
    _dashboardPartial = failed;
    _dashboardLoading = false;
    notifyListeners();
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
