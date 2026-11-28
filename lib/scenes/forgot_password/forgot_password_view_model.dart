import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/services/password_recovery_service.dart';
import 'forgot_password_coordinator.dart';

class ForgotPasswordViewModel extends ChangeNotifier {
  ForgotPasswordViewModel({
    required this.coordinator,
    required this.recovery,
    this.resendSeconds = 45,
  });

  final ForgotPasswordCoordinator coordinator;
  final PasswordRecoveryService recovery;

  /// Duração do contrarrelógio de reenvio (45 s no wireframe v6).
  final int resendSeconds;

  String _email = '';
  String _sentEmail = '';
  bool _isLoading = false;
  bool _sent = false;
  int _resendIn = 0;
  Timer? _resendTimer;
  String? _emailError;

  String get email => _email;
  String get sentEmail => _sentEmail;
  bool get isLoading => _isLoading;
  bool get sent => _sent;
  String? get emailError => _emailError;

  int get resendIn => _resendIn;
  bool get canResend => _resendIn == 0;

  void onEmailChanged(String value) {
    _email = value;
    _emailError = null;
    notifyListeners();
  }

  Future<void> submit() async {
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.trim());
    if (!valid) {
      _emailError = 'Informe um e-mail válido.';
      notifyListeners();
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      await recovery.request(_email.trim());
      _sentEmail = _email.trim();
      _sent = true;
      _startResendCountdown();
    } catch (_) {
      // A resposta é neutra mesmo em falha: nunca revelar se a conta existe.
      _sentEmail = _email.trim();
      _sent = true;
      _startResendCountdown();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resend() async {
    if (!canResend) return;
    try {
      await recovery.request(_sentEmail);
    } catch (_) {
      // Silencioso por segurança: a tela continua idêntica.
    }
    _startResendCountdown();
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();
    _resendIn = resendSeconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_resendIn > 0) {
        _resendIn--;
        notifyListeners();
      }
      if (_resendIn == 0) _resendTimer?.cancel();
    });
  }

  void back() => coordinator.goBack();
  void goToLogin() => coordinator.goToLogin();

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }
}
