import '../../core/network/api_client.dart';
import '../models/shift.dart';
import '../models/shift_page.dart';
import '../models/shift_summary.dart';

/// All shift operations declared in `docs/03-api-contracts.md`.
abstract interface class ShiftService {
  Future<ShiftPage> listShifts({
    ShiftStatus? status,
    int page = 1,
    int perPage = 20,
  });

  Future<ShiftSummary> summary();

  Future<Shift> detail(String id);

  Future<Shift> create({
    required String title,
    required String sector,
    required String date,
    required String startTime,
    required String endTime,
    String? notes,
  });

  Future<Shift> update(String id, Map<String, dynamic> changes);

  Future<Shift> confirm(String id);

  Future<void> remove(String id);
}

/// HTTP implementation backed by the CUCO MockServer.
class HttpShiftService implements ShiftService {
  const HttpShiftService(this._client);

  final ApiClient _client;

  @override
  Future<ShiftPage> listShifts({
    ShiftStatus? status,
    int page = 1,
    int perPage = 20,
  }) async {
    final query = <String, String>{
      'page': '$page',
      'perPage': '$perPage',
      if (status != null) 'status': status.wireValue,
    };
    final body = await _client.get('/shifts', query);
    return ShiftPage.fromJson(body);
  }

  @override
  Future<ShiftSummary> summary() async {
    final body = await _client.get('/shifts/summary');
    return ShiftSummary.fromJson(body);
  }

  @override
  Future<Shift> detail(String id) async {
    final body = await _client.get('/shifts/$id');
    return Shift.fromJson(body);
  }

  @override
  Future<Shift> create({
    required String title,
    required String sector,
    required String date,
    required String startTime,
    required String endTime,
    String? notes,
  }) async {
    final body = await _client.post(
      '/shifts',
      body: <String, dynamic>{
        'title': title,
        'sector': sector,
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'notes': ?notes,
      },
    );
    return Shift.fromJson(body);
  }

  @override
  Future<Shift> update(String id, Map<String, dynamic> changes) async {
    final body = await _client.patch('/shifts/$id', body: changes);
    return Shift.fromJson(body);
  }

  @override
  Future<Shift> confirm(String id) async {
    final body = await _client.post('/shifts/$id/confirm');
    return Shift.fromJson(body);
  }

  @override
  Future<void> remove(String id) async {
    await _client.delete('/shifts/$id');
  }
}
