import 'package:cuco_mobile/core/network/api_exception.dart';
import 'package:cuco_mobile/data/models/auth_response.dart';
import 'package:cuco_mobile/data/models/user.dart';
import 'package:cuco_mobile/data/services/password_recovery_service.dart';
import 'package:cuco_mobile/scenes/forgot_password/forgot_password_coordinator.dart';
import 'package:cuco_mobile/scenes/forgot_password/forgot_password_view_model.dart';
import 'package:cuco_mobile/scenes/login/login_coordinator.dart';
import 'package:cuco_mobile/scenes/login/login_view_model.dart';
import 'package:cuco_mobile/scenes/login/server_login.dart';
import 'package:flutter_test/flutter_test.dart';

class _LoginCoord implements LoginCoordinator {
  @override
  void goToHome(User user, String token) {}

  @override
  void goToForgotPassword() {}
}

class _ForgotCoord implements ForgotPasswordCoordinator {
  @override
  void goBack() {}

  @override
  void goToLogin() {}
}

class _LockedLogin implements ServerLogin {
  @override
  Future<AuthResponse> fetchLogin({
    required String email,
    required String password,
  }) async {
    throw const ApiException(
      statusCode: 423,
      code: 'too_many_attempts',
      message: 'Muitas tentativas. Tente novamente em alguns minutos.',
      retryAfter: 60,
    );
  }
}

class _LockedLoginWithRetry implements ServerLogin {
  @override
  Future<AuthResponse> fetchLogin({
    required String email,
    required String password,
  }) async {
    throw const ApiException(
      statusCode: 423,
      code: 'too_many_attempts',
      message: 'Muitas tentativas.',
      retryAfter: 2,
    );
  }
}

void main() {
  testWidgets('bloqueio após 5 tentativas desabilita o submit', (tester) async {
    final vm = LoginViewModel(
      serverLogin: _LockedLogin(),
      coordinator: _LoginCoord(),
    );
    vm
      ..onEmailChanged('ana@cuco.com.br')
      ..onPasswordChanged('cuco123');

    await vm.submit();

    expect(vm.isLocked, isTrue);
    expect(vm.canSubmit, isFalse);
    expect(vm.errorMessage, contains('Muitas tentativas'));
    vm.dispose();
  });

  testWidgets('lockout usa retryAfter e destrava o botao', (tester) async {
    final vm = LoginViewModel(
      serverLogin: _LockedLoginWithRetry(),
      coordinator: _LoginCoord(),
    );
    vm
      ..onEmailChanged('ana@cuco.com.br')
      ..onPasswordChanged('cuco123');

    await vm.submit();
    expect(vm.lockoutIn, 2);
    expect(vm.canSubmit, isFalse);

    await tester.pump(const Duration(seconds: 2));
    expect(vm.lockoutIn, 0);
    expect(vm.canSubmit, isTrue);
    vm.dispose();
  });

  testWidgets('link enviado mostra o e-mail e o cronômetro de reenvio', (
    tester,
  ) async {
    final recovery = _CountingRecovery();
    final vm = ForgotPasswordViewModel(
      coordinator: _ForgotCoord(),
      recovery: recovery,
      resendSeconds: 2,
    );

    vm.onEmailChanged('ana@cuco.com.br');
    await vm.submit();
    await tester.pump();

    expect(vm.sent, isTrue);
    expect(vm.sentEmail, 'ana@cuco.com.br');
    expect(vm.resendIn, 2);
    expect(vm.canResend, isFalse);

    await tester.pump(const Duration(seconds: 2));
    expect(vm.resendIn, 0);
    expect(vm.canResend, isTrue);

    await vm.resend();
    expect(recovery.calls, 2);
    expect(vm.resendIn, 2);
    vm.dispose();
  });
}

class _CountingRecovery implements PasswordRecoveryService {
  int calls = 0;

  @override
  Future<String> request(String email) async {
    calls++;
    return 'Se houver uma conta para este e-mail, enviamos um link.';
  }
}
