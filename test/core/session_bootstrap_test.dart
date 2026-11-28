import 'package:cuco_mobile/core/bootstrap/session_bootstrap.dart';
import 'package:cuco_mobile/core/network/api_exception.dart';
import 'package:cuco_mobile/data/services/auth_service.dart';
import 'package:cuco_mobile/data/services/session_storage.dart';
import 'package:cuco_mobile/data/models/auth_response.dart';
import 'package:cuco_mobile/data/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

class _Storage implements SessionStorage {
  _Storage(this.token);
  String? token;
  int clears = 0;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> clear() async {
    token = null;
    clears++;
  }
}

class _Auth implements AuthService {
  _Auth({this.user, this.error});
  final User? user;
  final ApiException? error;
  int calls = 0;

  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<User> currentUser({String? token}) async {
    calls++;
    if (error != null) throw error!;
    return user!;
  }

  @override
  Future<void> logout() async {}
}

const _user = User(
  id: 'user-1',
  name: 'Ana Ribeiro',
  email: 'ana@cuco.com.br',
  role: 'collaborator',
);

void main() {
  test('sem token nao consulta o servidor', () async {
    final storage = _Storage(null);
    final auth = _Auth(user: _user);

    final session = await SessionBootstrap(
      storage: storage,
      auth: auth,
    ).restore();

    expect(session, isNull);
    expect(auth.calls, 0);
    expect(storage.clears, 0);
  });

  test('token valido restaura a sessao com o usuario do /me', () async {
    final storage = _Storage('jwt-valido');
    final auth = _Auth(user: _user);

    final session = await SessionBootstrap(
      storage: storage,
      auth: auth,
    ).restore();

    expect(auth.calls, 1);
    expect(session?.token, 'jwt-valido');
    expect(session?.user.name, 'Ana Ribeiro');
    expect(storage.clears, 0);
  });

  test('token expirado (401) limpa o storage', () async {
    final storage = _Storage('jwt-expirado');
    final auth = _Auth(
      error: const ApiException(
        statusCode: 401,
        code: 'unauthorized',
        message: 'Sua sessão expirou.',
      ),
    );

    final session = await SessionBootstrap(
      storage: storage,
      auth: auth,
    ).restore();

    expect(session, isNull);
    expect(storage.token, isNull);
    expect(storage.clears, 1);
  });

  test('falha de rede nao apaga o token', () async {
    final storage = _Storage('jwt');
    final auth = _Auth(
      error: const ApiException(
        statusCode: 0,
        code: 'network_error',
        message: 'Sem conexão.',
      ),
    );

    final session = await SessionBootstrap(
      storage: storage,
      auth: auth,
    ).restore();

    expect(session, isNull);
    expect(storage.token, 'jwt');
  });
}
