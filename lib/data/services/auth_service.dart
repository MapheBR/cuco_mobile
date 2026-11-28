import '../../core/network/api_client.dart';
import '../models/auth_response.dart';
import '../models/user.dart';

/// Authentication operations used by the login and profile scenes.
abstract interface class AuthService {
  Future<AuthResponse> login({required String email, required String password});

  Future<User> currentUser({String? token});

  Future<void> logout();
}

/// HTTP implementation backed by the CUCO MockServer.
class HttpAuthService implements AuthService {
  const HttpAuthService(this._client);

  final ApiClient _client;

  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final body = await _client.post(
      '/auth/login',
      body: <String, dynamic>{'email': email, 'password': password},
    );
    return AuthResponse.fromJson(body);
  }

  @override
  Future<User> currentUser({String? token}) async {
    final client = token == null ? _client : _client.withToken(token);
    final body = await client.get('/me');
    return User.fromJson(body);
  }

  @override
  Future<void> logout() async {
    await _client.post('/auth/logout');
  }
}
