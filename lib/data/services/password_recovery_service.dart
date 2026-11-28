import '../../core/network/api_client.dart';

/// Envio de link de redefinição. A resposta é sempre neutra por segurança.
class PasswordRecoveryService {
  const PasswordRecoveryService(this._client);

  final ApiClient _client;

  Future<String> request(String email) async {
    final json = await _client.post(
      '/auth/forgot-password',
      body: <String, dynamic>{'email': email},
    );
    return '${json['message']}';
  }
}
