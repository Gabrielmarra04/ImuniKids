import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

class RecuperarSenhaApi {
  RecuperarSenhaApi({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  static const String recuperarSenhaPath =
      '/api/v1/auth/responsavel/recuperar-senha';

  static const Duration timeout = Duration(seconds: 30);

  Future<void> recuperarSenha({
    required String email,
    required String novaSenha,
  }) async {
    final response = await _client
        .post(
          Uri.parse('$baseUrl$recuperarSenhaPath'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'novaSenha': novaSenha}),
        )
        .timeout(timeout);

    final body = _corpoJson(response.body);

    switch (response.statusCode) {
      case 204:
        return;

      case 400:
        throw ApiException(
          statusCode: 400,
          errorCode: body?['errorCode'] as String?,
          message:
              body?['message'] as String? ??
              'Dados inválidos. Verifique o e-mail e a senha.',
        );

      case 404:
        throw ApiException(
          statusCode: 404,
          errorCode: body?['errorCode'] as String?,
          message:
              body?['message'] as String? ??
              'Não foi encontrada uma conta com este e-mail.',
        );

      default:
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Erro inesperado do servidor (HTTP ${response.statusCode}).',
        );
    }
  }

  static Map<String, dynamic>? _corpoJson(String body) {
    if (body.isEmpty) return null;

    try {
      final decodificado = jsonDecode(body);
      return decodificado is Map<String, dynamic> ? decodificado : null;
    } on FormatException {
      return null;
    }
  }

  void close() => _client.close();
}
