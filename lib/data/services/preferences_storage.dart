import 'package:shared_preferences/shared_preferences.dart';

/// Preferências não sensíveis. Nunca guardar token aqui.
abstract interface class PreferencesStorage {
  Future<String?> readLastEmail();
  Future<void> saveLastEmail(String email);
  Future<void> clearSession();
}

/// Implementação com `shared_preferences` (apenas e-mail, sem secret).
class SharedPreferencesStorage implements PreferencesStorage {
  const SharedPreferencesStorage(this._preferences);

  static const String lastEmailKey = 'cuco_last_email';

  final SharedPreferences _preferences;

  @override
  Future<String?> readLastEmail() async => _preferences.getString(lastEmailKey);

  @override
  Future<void> saveLastEmail(String email) async =>
      _preferences.setString(lastEmailKey, email);

  @override
  Future<void> clearSession() async => _preferences.remove(lastEmailKey);
}

/// Storage em memória para testes.
class InMemoryPreferencesStorage implements PreferencesStorage {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> readLastEmail() async =>
      _values[SharedPreferencesStorage.lastEmailKey];

  @override
  Future<void> saveLastEmail(String email) async =>
      _values[SharedPreferencesStorage.lastEmailKey] = email;

  @override
  Future<void> clearSession() async =>
      _values.remove(SharedPreferencesStorage.lastEmailKey);
}
