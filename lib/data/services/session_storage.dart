import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Armazenamento do token de acesso.
///
/// A interface existe para que testes e bootstraps não dependam de plugin.
abstract interface class SessionStorage {
  Future<String?> readToken();
  Future<void> saveToken(String token);
  Future<void> clear();
}

/// Implementação real: Keychain (iOS), Keystore (Android) e storage
/// criptografado no Web. O token **nunca** vai para `shared_preferences`.
class SecureSessionStorage implements SessionStorage {
  const SecureSessionStorage(this._storage);

  /// Chave única; alterá-la invalidaria sessões anteriores.
  static const String tokenKey = 'cuco_access_token';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readToken() => _storage.read(key: tokenKey);

  @override
  Future<void> saveToken(String token) =>
      _storage.write(key: tokenKey, value: token);

  @override
  Future<void> clear() => _storage.delete(key: tokenKey);
}

/// Storage em memória, usado apenas em testes e no modo preview.
class InMemorySessionStorage implements SessionStorage {
  InMemorySessionStorage([this._token]);

  String? _token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> saveToken(String token) async => _token = token;

  @override
  Future<void> clear() async => _token = null;
}
