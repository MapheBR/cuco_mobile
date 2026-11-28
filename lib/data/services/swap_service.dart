import '../../core/network/api_client.dart';

/// Solicitação de troca vinda do backend.
class SwapData {
  const SwapData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.status,
  });

  final String id;
  final String title;
  final String subtitle;
  final String status;

  factory SwapData.fromJson(Map<String, dynamic> json) => SwapData(
    id: '${json['id']}',
    title: '${json['title']}',
    subtitle: '${json['subtitle'] ?? ''}',
    status: '${json['status']}',
  );
}

/// CRUD de trocas no MockServer.
class SwapService {
  const SwapService(this._client);

  final ApiClient _client;

  Future<List<SwapData>> list() async {
    final json = await _client.get('/swaps');
    return (json['items'] as List? ?? const <Object>[])
        .whereType<Map<String, dynamic>>()
        .map(SwapData.fromJson)
        .toList(growable: false);
  }

  Future<SwapData> create({
    required String title,
    required String subtitle,
  }) async {
    final json = await _client.post(
      '/swaps',
      body: <String, dynamic>{'title': title, 'subtitle': subtitle},
    );
    return SwapData.fromJson(json);
  }

  Future<void> cancel(String id) => _client.delete('/swaps/$id');
}
