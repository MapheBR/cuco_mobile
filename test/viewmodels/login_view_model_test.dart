import 'package:cuco_mobile/scenes/login/login_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  group('LoginViewModel', () {
    test('validates e-mail and password before calling the server', () async {
      final server = FakeLoginServer();
      final coordinator = FakeLoginCoordinator();
      final vm = LoginViewModel(
        serverLogin: server,
        coordinator: coordinator,
      );

      vm.onEmailChanged('invalido');
      vm.onPasswordChanged('123');
      await vm.submit();

      expect(server.calls, 0);
      expect(vm.emailError, 'Informe um e-mail válido.');
      expect(vm.passwordError, 'A senha deve ter pelo menos 6 caracteres.');
      expect(coordinator.calls, 0);
    });

    test('logs in and delegates navigation on success', () async {
      final server = FakeLoginServer();
      final coordinator = FakeLoginCoordinator();
      final vm = LoginViewModel(
        serverLogin: server,
        coordinator: coordinator,
      );

      vm.onEmailChanged('ana@cuco.com.br');
      vm.onPasswordChanged('cuco123');
      await vm.submit();

      expect(server.calls, 1);
      expect(vm.isLoading, isFalse);
      expect(vm.errorMessage, isNull);
      expect(coordinator.calls, 1);
      expect(coordinator.user?.id, 'user-1');
      expect(coordinator.token, 'mock-jwt-user-1');
    });

    test('exposes the API error and does not navigate', () async {
      final server = FakeLoginServer(
        error: const ApiError('E-mail ou senha incorretos.'),
      );
      final coordinator = FakeLoginCoordinator();
      final vm = LoginViewModel(
        serverLogin: server,
        coordinator: coordinator,
      );

      vm.onEmailChanged('ana@cuco.com.br');
      vm.onPasswordChanged('errada123');
      await vm.submit();

      expect(vm.errorMessage, 'E-mail ou senha incorretos.');
      expect(vm.isLoading, isFalse);
      expect(coordinator.calls, 0);
    });

    test('changing a field clears its error', () async {
      final vm = LoginViewModel(
        serverLogin: FakeLoginServer(),
        coordinator: FakeLoginCoordinator(),
      );

      await vm.submit();
      expect(vm.emailError, isNotNull);

      vm.onEmailChanged('ana@cuco.com.br');
      expect(vm.emailError, isNull);
    });
  });
}
