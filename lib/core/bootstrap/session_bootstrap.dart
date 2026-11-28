import '../../data/services/auth_service.dart';
import '../../data/services/session_storage.dart';
import '../network/api_exception.dart';
import '../../shared/app_session.dart';

/// Restaura a sessão no boot do app.
///
/// Sem token: segue para a splash. Com token: valida em `GET /me`; 401 limpa
/// o storage; falha de rede mantém o token para a próxima tentativa.
class SessionBootstrap {
  const SessionBootstrap({required this.storage, required this.auth});

  final SessionStorage storage;
  final AuthService auth;

  Future<AppSession?> restore() async {
    final token = await storage.readToken();
    if (token == null || token.isEmpty) return null;

    try {
      final user = await auth.currentUser(token: token);
      return AppSession(user: user, token: token);
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        await storage.clear();
        sessionNotice.value = kSessionExpiredMessage;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
