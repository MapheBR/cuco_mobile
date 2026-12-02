/// Typed failure returned by any HTTP call to the CUCO MockServer.
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.code,
    required this.message,
    this.retryAfter = 0,
  });

  final int statusCode;

  /// Segundos para tentar novamente (enviado pelo servidor em 423).
  final int retryAfter;

  /// Machine-readable code from the API contract (`invalid_credentials`, etc).
  final String code;

  /// Human-readable, pt-BR message safe to show in the UI.
  final String message;

  bool get isUnauthorized => statusCode == 401;
  bool get isNotFound => statusCode == 404;
  bool get isValidation => statusCode == 422;

  /// Builds an exception from the standard error envelope.
  factory ApiException.fromResponse({
    required int statusCode,
    required Object? decodedBody,
  }) {
    if (decodedBody is Map) {
      final error = decodedBody['error'];
      if (error is Map) {
        return ApiException(
          statusCode: statusCode,
          code: '${error['code'] ?? 'unknown_error'}',
          message:
              '${error['message'] ?? 'Não foi possível completar a solicitação.'}',
          retryAfter: error['retryAfter'] is int
              ? error['retryAfter'] as int
              : int.tryParse('${error['retryAfter']}') ?? 0,
        );
      }
    }
    return ApiException(
      statusCode: statusCode,
      code: 'http_error',
      message: _genericMessage(statusCode),
    );
  }

  static String _genericMessage(int statusCode) => switch (statusCode) {
    400 => 'Requisição inválida.',
    401 => 'Sua sessão expirou. Entre novamente.',
    404 => 'Recurso não encontrado.',
    409 => 'Esta operação não está disponível no momento.',
    422 => 'Verifique os campos informados.',
    >= 500 => 'Servidor indisponível. Tente novamente mais tarde.',
    _ => 'Não foi possível completar a solicitação.',
  };

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}
