import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/network/api_exception.dart';
import '../../shared/app_session.dart';
import 'login_coordinator.dart';
import 'server_login.dart';

/// State and actions of the login scene.
///
/// Injected dependencies keep the ViewModel testable without network or
/// widget tree — the same pattern started in class.
class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required this._serverLogin, required this._coordinator}) {
    _notice = sessionNotice.value;
    sessionNotice.addListener(_onNoticeChanged);
  }

  void _onNoticeChanged() {
    _notice = sessionNotice.value;
    notifyListeners();
  }

  final ServerLogin _serverLogin;
  final LoginCoordinator _coordinator;

  String _email = '';
  String _password = '';
  bool _isLoading = false;
  int _lockoutIn = 0;
  Timer? _lockoutTimer;
  String? _errorMessage;
  String? _notice;
  String? _emailError;
  String? _passwordError;

  String get email => _email;
  String get password => _password;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get emailError => _emailError;
  String? get passwordError => _passwordError;
  String? get notice => _notice;

  bool get canSubmit => !_isLoading && !isLocked;

  /// True while the temporary block is active.
  bool get isLocked => _lockoutIn > 0;

  /// Segundos restantes, vindos do `retryAfter` do servidor.
  int get lockoutIn => _lockoutIn;

  void _startLockout(int seconds) {
    _lockoutTimer?.cancel();
    _lockoutIn = seconds > 0 ? seconds : 60;
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_lockoutIn > 0) _lockoutIn--;
      if (_lockoutIn == 0) _lockoutTimer?.cancel();
      notifyListeners();
    });
  }

  /// Delegate password recovery navigation to the coordinator.
  void goToForgotPassword() => _coordinator.goToForgotPassword();

  void onEmailChanged(String value) {
    _email = value;
    _emailError = null;
    _errorMessage = null;
    notifyListeners();
  }

  void onPasswordChanged(String value) {
    _password = value;
    _passwordError = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Validates locally, calls the backend and delegates navigation.
  Future<void> submit() async {
    if (_isLoading) return;

    _emailError = _validateEmail(_email);
    _passwordError = _validatePassword(_password);
    if (_emailError != null || _passwordError != null) {
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _serverLogin.fetchLogin(
        email: _email.trim(),
        password: _password,
      );
      _isLoading = false;
      _lockoutTimer?.cancel();
      _lockoutIn = 0;
      notifyListeners();
      sessionNotice.value = null;
      _coordinator.goToHome(response.user, response.token);
    } on ApiException catch (error) {
      _isLoading = false;
      if (error.statusCode == 423 || error.code == 'too_many_attempts') {
        _startLockout(error.retryAfter);
      }
      _errorMessage = error.message;
      notifyListeners();
    } catch (_) {
      _isLoading = false;
      _errorMessage = 'Não foi possível entrar. Tente novamente.';
      notifyListeners();
    }
  }

  String? _validateEmail(String value) {
    final email = value.trim();
    if (email.isEmpty) return 'Informe seu e-mail.';
    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!pattern.hasMatch(email)) return 'Informe um e-mail válido.';
    return null;
  }

  String? _validatePassword(String value) {
    if (value.isEmpty) return 'Informe sua senha.';
    if (value.length < 6) return 'A senha deve ter pelo menos 6 caracteres.';
    return null;
  }

  @override
  void dispose() {
    sessionNotice.removeListener(_onNoticeChanged);
    _lockoutTimer?.cancel();
    super.dispose();
  }
}
