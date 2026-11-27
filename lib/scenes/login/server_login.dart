import '../../core/network/api_client.dart';
import '../../data/models/auth_response.dart';
import '../../data/services/auth_service.dart';
import 'user_preview.dart';

/// Authentication backend used by the login scene.
abstract interface class ServerLogin {
  Future<AuthResponse> fetchLogin({
    required String email,
    required String password,
  });
}

/// Offline [ServerLogin] for previews and widget tests.
class DefaultServerLogin implements ServerLogin {
  const DefaultServerLogin();

  @override
  Future<AuthResponse> fetchLogin({
    required String email,
    required String password,
  }) async {
    return AuthResponse(
      token: 'preview-token',
      tokenType: 'Bearer',
      expiresIn: 3600,
      user: _previewUser,
    );
  }

  static const _previewUser = UserPreview.fake;
}

/// Real [ServerLogin], talking to the CUCO API.
class ServerLoginImpl implements ServerLogin {
  const ServerLoginImpl(this._authService);

  final AuthService _authService;

  @override
  Future<AuthResponse> fetchLogin({
    required String email,
    required String password,
  }) {
    return _authService.login(email: email, password: password);
  }
}

/// Factory helper for the real backend.
abstract final class ServerLoginFactory {
  static ServerLogin http({required String baseUrl}) {
    return ServerLoginImpl(
      HttpAuthService(ApiClient(baseUrl: baseUrl)),
    );
  }
}
