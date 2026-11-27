import 'package:flutter/foundation.dart';

import 'forgot_password_coordinator.dart';

class ForgotPasswordViewModel extends ChangeNotifier {
  ForgotPasswordViewModel({required this.coordinator});

  final ForgotPasswordCoordinator coordinator;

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
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _isLoading = false;
    _sent = true;
    notifyListeners();
  }

  void back() => coordinator.goBack();
  void goToLogin() => coordinator.goToLogin();
}
