import 'package:flutter/foundation.dart';

import '../data/models/user.dart';

/// Immutable snapshot of the signed-in user.
class AppSession {
  const AppSession({required this.user, required this.token});

  final User user;
  final String token;
}

/// Process-wide session. `null` means "not signed in".
final ValueNotifier<AppSession?> appSession = ValueNotifier<AppSession?>(null);

/// Aviso global mostrado na tela de login (ex.: sessão expirada por 401).
final ValueNotifier<String?> sessionNotice = ValueNotifier<String?>(null);

/// Mensagem padrão quando o token expira em uma chamada corrente.
const String kSessionExpiredMessage = 'Sessão expirada, faça login novamente.';
