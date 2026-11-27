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
