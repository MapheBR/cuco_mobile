import 'package:cuco_mobile/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  tearDown(() => ApiClient.onUnauthorized = null);

  test('401 em chamada autenticada dispara o handler global', () async {
    var calls = 0;
    ApiClient.onUnauthorized = () => calls++;
    final client = MockClient(
      (request) async => http.Response(
        '{"error":{"code":"unauthorized","message":"expirado"}}',
        401,
      ),
    );

    final api = ApiClient(
      baseUrl: 'http://localhost:3000/api/v1',
      token: 'jwt-expirado',
      httpClient: client,
    );

    expect(() => api.get('/me'), throwsA(isA<Exception>()));
    await Future<void>.delayed(Duration.zero);

    expect(calls, 1);
  });

  test('401 no login nao dispara o handler', () async {
    var calls = 0;
    ApiClient.onUnauthorized = () => calls++;
    final client = MockClient(
      (request) async => http.Response(
        '{"error":{"code":"invalid_credentials","message":"nao conferem"}}',
        401,
      ),
    );

    final api = ApiClient(
      baseUrl: 'http://localhost:3000/api/v1',
      httpClient: client,
    );

    try {
      await api.post('/auth/login', body: {'email': 'a', 'password': 'b'});
    } catch (_) {}

    expect(calls, 0);
  });

  test('401 em solicitacao publica de recuperacao nao dispara', () async {
    var calls = 0;
    ApiClient.onUnauthorized = () => calls++;
    final client = MockClient(
      (request) async =>
          http.Response('{"error":{"code":"invalid","message":"x"}}', 401),
    );

    final api = ApiClient(
      baseUrl: 'http://localhost:3000/api/v1',
      httpClient: client,
    );

    try {
      await api.post('/auth/forgot-password', body: {'email': 'a@b.com'});
    } catch (_) {}

    expect(calls, 0);
  });
}
