import '../data/services/preferences_storage.dart';
import '../data/services/session_storage.dart';
import 'app_session.dart';

/// Ponto único de entrada/saída da sessão.
///
/// O token vive apenas em [SessionStorage] (secure storage). Preferências
/// guardam somente dados não sensíveis, como o último e-mail digitado.
abstract final class SessionManager {
  /// Substituível em testes; produção usa secure storage + shared preferences.
  static SessionStorage storage = InMemorySessionStorage();

  static PreferencesStorage preferences = InMemoryPreferencesStorage();

  static Future<void> save(AppSession session) async {
    appSession.value = session;
    await storage.saveToken(session.token);
  }

  static Future<void> saveLastEmail(String email) =>
      preferences.saveLastEmail(email);

  static Future<String?> readLastEmail() => preferences.readLastEmail();

  static Future<void> clear() async {
    appSession.value = null;
    await storage.clear();
    await preferences.clearSession();
  }
}
