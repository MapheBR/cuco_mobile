import 'package:flutter/foundation.dart';

import '../../data/services/password_recovery_service.dart';

import 'forgot_password_coordinator.dart';

class ForgotPasswordViewModel extends ChangeNotifier {
  ForgotPasswordViewModel({required this.coordinator, required this.recovery});

  final ForgotPasswordCoordinator coordinator;
  final PasswordRecoveryService recovery;

  String _email = '';
  bool _isLoading = false;
  bool _sent = false;
  String? _emailError;

  String get email => _email;
  bool get isLoading => _isLoading;
  bool get sent => _sent;
  String? get emailError => _emailError;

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
      _sent = true;
    } catch (_) {
      // A resposta é neutra mesmo em falha: nunca revelar se a conta existe.
      _sent = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void back() => coordinator.goBack();
  void goToLogin() => coordinator.goToLogin();
}
