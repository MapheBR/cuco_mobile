import '../../core/network/api_client.dart';

/// Estado do ponto do dia, vindo do servidor (relógio do servidor).
class AttendanceData {
  const AttendanceData({
    required this.date,
    required this.entry,
    required this.breakTime,
    required this.exit,
    required this.worked,
    required this.location,
  });

  final String date;
  final String? entry;
  final String? breakTime;
  final String? exit;
  final String? worked;
  final String location;

  factory AttendanceData.fromJson(Map<String, dynamic> json) => AttendanceData(
    date: '${json['date']}',
    entry: json['entry'] as String?,
    breakTime: json['break'] as String?,
    exit: json['exit'] as String?,
    worked: json['worked'] as String?,
    location: '${json['location'] ?? ''}',
  );
}

/// Registro de ponto no MockServer.
class AttendanceService {
  const AttendanceService(this._client);

  final ApiClient _client;

  Future<AttendanceData> today() async =>
      AttendanceData.fromJson(await _client.get('/attendance/today'));

  Future<AttendanceData> clock(String action, {String? time}) async {
    final json = await _client.post(
      '/attendance/clock',
      body: <String, dynamic>{'action': action, 'time': ?time},
    );
    return AttendanceData.fromJson(json);
  }
}
