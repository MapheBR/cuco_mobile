import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'api_exception.dart';

/// Thin HTTP wrapper: JSON encoding, auth header, timeout and error mapping.
///
/// Services receive this client by injection, so ViewModel tests never open a
/// socket.
class ApiClient {
  /// Callback global para 401 em rotas autenticadas. Configurado no boot;
  /// nulo em testes e em clientes que não representam a sessão do app.
  static void Function()? onUnauthorized;

  static const Set<String> _publicAuthPaths = <String>{
    '/auth/login',
    '/auth/forgot-password',
  };

  ApiClient({required this.baseUrl, http.Client? httpClient, this.token})
    : _http = httpClient ?? http.Client();

  final String baseUrl;
  final String? token;
  final http.Client _http;

  ApiClient withToken(String token) =>
      ApiClient(baseUrl: baseUrl, token: token, httpClient: _http);

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final suffix = path.startsWith('/') ? path : '/$path';
    return Uri.parse(
      '$base$suffix',
    ).replace(queryParameters: query == null || query.isEmpty ? null : query);
  }

  Map<String, String> _headers() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final value = token;
    if (value != null && value.isNotEmpty) {
      headers['Authorization'] = 'Bearer $value';
    }
    return headers;
  }

  Future<Map<String, dynamic>> get(String path, [Map<String, String>? query]) =>
      _request('GET', path, query: query);

  Future<Map<String, dynamic>> post(String path, {Object? body}) =>
      _request('POST', path, body: body);

  Future<Map<String, dynamic>> patch(String path, {Object? body}) =>
      _request('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(String path) => _request('DELETE', path);

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final encodedBody = body == null ? null : jsonEncode(body);
    late final http.Response response;
    try {
      response = await _http
          .send(
            http.Request(method, _uri(path, query))
              ..headers.addAll(_headers())
              ..body = encodedBody ?? '',
          )
          .then(http.Response.fromStream)
          .timeout(AppConfig.requestTimeout);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        statusCode: 0,
        code: 'network_error',
        message: 'Sem conexão com o servidor. Verifique sua rede.',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return <String, dynamic>{};
      final decoded = jsonDecode(response.body);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return <String, dynamic>{'data': decoded};
    }

    if (response.statusCode == 401 && !_publicAuthPaths.contains(path)) {
      onUnauthorized?.call();
    }

    Object? decoded;
    try {
      decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    } catch (_) {
      decoded = null;
    }
    throw ApiException.fromResponse(
      statusCode: response.statusCode,
      decodedBody: decoded,
    );
  }

  void dispose() => _http.close();
}
