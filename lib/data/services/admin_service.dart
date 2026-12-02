import '../models/admin_employee.dart';
import '../../core/network/api_client.dart';

/// Contrato admin; MockServer ja expoe os endpoints, sem nova dependencia.
abstract interface class AdminService {
  Future<AdminEmployeePage> listEmployees();
  Future<AdminEmployee> employee(String id);
}

/// HTTP contra GET /api/v1/admin/employees[/{id}].
class HttpAdminService implements AdminService {
  const HttpAdminService(this._client);

  final ApiClient _client;

  @override
  Future<AdminEmployeePage> listEmployees() async {
    final json = await _client.get('/admin/employees');
    return AdminEmployeePage.fromJson(json);
  }

  @override
  Future<AdminEmployee> employee(String id) async {
    final json = await _client.get('/admin/employees/$id');
    return AdminEmployee.fromJson(json);
  }
}
