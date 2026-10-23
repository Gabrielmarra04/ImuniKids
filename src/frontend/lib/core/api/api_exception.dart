/// Erro HTTP convertido em objeto de domínio pela camada de API.
class ApiException implements Exception {
  const ApiException({required this.statusCode, required this.message, this.errorCode});

  final int statusCode;
  final String? errorCode;
  final String message;

  @override
  String toString() =>
      'ApiException{statusCode: $statusCode, errorCode: $errorCode, message: $message}';
}
