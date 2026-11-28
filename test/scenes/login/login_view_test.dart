import 'package:cuco_design_system/cuco_design_system.dart';
import 'package:cuco_mobile/core/network/api_exception.dart';
import 'package:cuco_mobile/data/models/auth_response.dart';
import 'package:cuco_mobile/data/models/user.dart';
import 'package:cuco_mobile/scenes/login/login_coordinator.dart';
import 'package:cuco_mobile/scenes/login/login_factory.dart';
import 'package:cuco_mobile/scenes/login/login_view.dart';
import 'package:cuco_mobile/scenes/login/login_view_model.dart';
import 'package:cuco_mobile/scenes/login/server_login.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _user = User(
  id: 'user-1',
  name: 'Ana Ribeiro',
  email: 'ana@cuco.com.br',
  role: 'collaborator',
);

const _success = AuthResponse(
  token: 'mock-jwt-user-1',
  tokenType: 'Bearer',
  expiresIn: 3600,
  user: _user,
);

class _FakeServerLogin implements ServerLogin {
  _FakeServerLogin({this.error});

  final Object? error;
  int calls = 0;
  String? email;
  String? password;

  @override
  Future<AuthResponse> fetchLogin({
    required String email,
    required String password,
  }) async {
    calls++;
    this.email = email;
    this.password = password;
    if (error != null) throw error!;
    return _success;
  }
}

class _FakeLoginCoordinator implements LoginCoordinator {
  int calls = 0;
  int forgotCalls = 0;
  User? user;
  String? token;

  @override
  void goToHome(User user, String token) {
    calls++;
    this.user = user;
    this.token = token;
  }

  @override
  void goToForgotPassword() => forgotCalls++;
}

Widget _app(Widget home) => MaterialApp(theme: AppTheme.light(), home: home);

Future<void> _pump(WidgetTester tester, [int times = 6]) async {
  for (var i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  testWidgets('LoginFactory.make builds the login scene', (tester) async {
    await tester.pumpWidget(_app(LoginFactory.make()));
    await _pump(tester, 2);

    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('renders logo, e-mail, password and primary button', (
    tester,
  ) async {
    final viewModel = LoginViewModel(
      serverLogin: _FakeServerLogin(),
      coordinator: _FakeLoginCoordinator(),
    );
    await tester.pumpWidget(_app(LoginView(viewModel: viewModel)));
    await _pump(tester, 2);

    expect(find.byKey(const Key('login_logo')), findsOneWidget);
    expect(find.byType(CucoFlyingBird), findsNothing);
    expect(find.byType(AppTextField), findsNWidgets(2));
    expect(find.byType(PasswordField), findsOneWidget);

    final button = tester.widget<AppButton>(
      find.byKey(const Key('login_submit')),
    );
    expect(button.variant, AppButtonVariant.primary);
  });

  testWidgets('submits typed credentials and navigates on success', (
    tester,
  ) async {
    final server = _FakeServerLogin();
    final coordinator = _FakeLoginCoordinator();
    final viewModel = LoginViewModel(
      serverLogin: server,
      coordinator: coordinator,
    );
    await tester.pumpWidget(_app(LoginView(viewModel: viewModel)));
    await _pump(tester, 2);

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'ana@cuco.com.br',
    );
    await tester.enterText(find.byKey(const Key('login_password')), 'cuco123');
    await tester.tap(find.byKey(const Key('login_submit')));
    await _pump(tester);

    expect(server.calls, 1);
    expect(server.email, 'ana@cuco.com.br');
    expect(server.password, 'cuco123');
    expect(coordinator.calls, 1);
    expect(coordinator.user?.id, 'user-1');
    expect(coordinator.token, 'mock-jwt-user-1');
  });

  testWidgets('shows local validation errors without calling the server', (
    tester,
  ) async {
    final server = _FakeServerLogin();
    final viewModel = LoginViewModel(
      serverLogin: server,
      coordinator: _FakeLoginCoordinator(),
    );
    await tester.pumpWidget(_app(LoginView(viewModel: viewModel)));
    await _pump(tester, 2);

    await tester.tap(find.byKey(const Key('login_submit')));
    await _pump(tester, 2);

    expect(server.calls, 0);
    expect(viewModel.emailError, isNotNull);
    expect(viewModel.passwordError, isNotNull);
    expect(find.textContaining('Informe seu e-mail.'), findsOneWidget);
  });

  testWidgets('shows API error message and keeps the user on the scene', (
    tester,
  ) async {
    final server = _FakeServerLogin(
      error: const ApiException(
        statusCode: 401,
        code: 'invalid_credentials',
        message: 'E-mail ou senha incorretos.',
      ),
    );
    final coordinator = _FakeLoginCoordinator();
    final viewModel = LoginViewModel(
      serverLogin: server,
      coordinator: coordinator,
    );
    await tester.pumpWidget(_app(LoginView(viewModel: viewModel)));
    await _pump(tester, 2);

    await tester.enterText(
      find.byKey(const Key('login_email')),
      'ana@cuco.com.br',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'errada123',
    );
    await tester.tap(find.byKey(const Key('login_submit')));
    await _pump(tester);

    expect(coordinator.calls, 0);
    expect(find.byKey(const Key('login_error')), findsOneWidget);
    expect(find.text('E-mail ou senha incorretos.'), findsOneWidget);
  });
}
