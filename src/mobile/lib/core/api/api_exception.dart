/// Erro HTTP convertido em objeto de domínio pela camada de API.
class ApiException implements Exception {
  const ApiException({required this.statusCode, required this.message, this.errorCode});

  /// Status HTTP da resposta.
  final int statusCode;

  /// Código de erro devolvido pelo backend (ex.: `CREDENCIAIS_INVALIDAS`).
  final String? errorCode;

  /// Mensagem amigável pronta para exibição na interface.
  final String message;

  @override
  String toString() =>
      'ApiException{statusCode: $statusCode, errorCode: $errorCode, message: $message}';
}
