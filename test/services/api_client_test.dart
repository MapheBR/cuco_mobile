import 'dart:convert';

import 'package:cuco_mobile/core/network/api_client.dart';
import 'package:cuco_mobile/core/network/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient({required this.statusCode, required this.body});

  final int statusCode;
  final String body;
  http.BaseRequest? lastRequest;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    lastRequest = request;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(body)),
      statusCode,
    );
  }
}

class _BrokenHttpClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    throw const SocketExceptionLike();
  }
}

class SocketExceptionLike implements Exception {
  const SocketExceptionLike();
}

void main() {
  group('ApiClient', () {
    test('adds the bearer token and parses a JSON response', () async {
      final httpClient = _FakeHttpClient(
        statusCode: 200,
        body: '{"status":"ok"}',
      );
      final client = ApiClient(
        baseUrl: 'http://localhost:3000/api/v1',
        httpClient: httpClient,
        token: 'mock-jwt-user-1',
      );

      final body = await client.get('/me');

      expect(body['status'], 'ok');
      expect(
        httpClient.lastRequest?.headers['Authorization'],
        'Bearer mock-jwt-user-1',
      );
      expect(
        httpClient.lastRequest?.url.toString(),
        'http://localhost:3000/api/v1/me',
      );
    });

    test('maps an error envelope to a typed ApiException', () async {
      final client = ApiClient(
        baseUrl: 'http://localhost:3000/api/v1',
        httpClient: _FakeHttpClient(
          statusCode: 401,
          body: '{"error":{"code":"unauthorized","message":"Token inválido."}}',
        ),
      );

      expect(
        () => client.get('/me'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.code, 'code', 'unauthorized')
              .having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('maps 204 responses to an empty map', () async {
      final client = ApiClient(
        baseUrl: 'http://localhost:3000/api/v1',
        httpClient: _FakeHttpClient(statusCode: 204, body: ''),
      );

      expect(await client.post('/auth/logout'), isEmpty);
    });

    test('maps connection failures to network_error', () async {
      final client = ApiClient(
        baseUrl: 'http://localhost:3000/api/v1',
        httpClient: _BrokenHttpClient(),
      );

      expect(
        () => client.get('/me'),
        throwsA(
          isA<ApiException>().having((e) => e.code, 'code', 'network_error'),
        ),
      );
    });
  });
}
