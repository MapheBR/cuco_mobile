import 'package:cuco_mobile/data/models/auth_response.dart';
import 'package:cuco_mobile/data/models/user.dart';
import 'package:cuco_mobile/scenes/login/login_coordinator.dart';
import 'package:cuco_mobile/scenes/login/login_view_model.dart';
import 'package:cuco_mobile/scenes/login/server_login.dart';
import 'package:cuco_mobile/shared/app_session.dart';
import 'package:flutter_test/flutter_test.dart';

class _Coord implements LoginCoordinator {
  @override
  void goToHome(User user, String token) {}

  @override
  void goToForgotPassword() {}
}

class _OkLogin implements ServerLogin {
  @override
  Future<AuthResponse> fetchLogin({
    required String email,
    required String password,
  }) async {
    return AuthResponse(
      token: 'jwt-novo',
      tokenType: 'Bearer',
      expiresIn: 3600,
      user: const User(
        id: 'user-1',
        name: 'Ana Ribeiro',
        email: 'ana@cuco.com.br',
        role: 'collaborator',
      ),
    );
  }
}

void main() {
  tearDown(() => sessionNotice.value = null);

  testWidgets('o login mostra o aviso de sessao expirada', (tester) async {
    sessionNotice.value = 'Sessão expirada, faça login novamente.';
    final vm = LoginViewModel(serverLogin: _OkLogin(), coordinator: _Coord());
    await tester.pumpAndSettle();

    expect(vm.notice, 'Sessão expirada, faça login novamente.');
    vm.dispose();
  });

  testWidgets('login bem sucedido limpa o aviso', (tester) async {
    sessionNotice.value = 'Sessão expirada, faça login novamente.';
    final vm = LoginViewModel(serverLogin: _OkLogin(), coordinator: _Coord());
    vm
      ..onEmailChanged('ana@cuco.com.br')
      ..onPasswordChanged('cuco123');

    await vm.submit();
    await tester.pumpAndSettle();

    expect(sessionNotice.value, isNull);
    vm.dispose();
  });
}
