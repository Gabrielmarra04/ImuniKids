import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

/// Recuperação de senha do responsável pela tela de login

class RecuperarSenhaApi {
  RecuperarSenhaApi({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  static const String solicitarPath =
      '/api/v1/auth/responsavel/recuperar-senha/solicitar';

  static const String confirmarPath =
      '/api/v1/auth/responsavel/recuperar-senha/confirmar';

  static const Duration timeout = Duration(seconds: 30);

  Future<void> solicitarCodigo({required String email}) async {
    final response = await _post(solicitarPath, {'email': email});

    if (response.statusCode == 202) return;

    throw _erro(response, mensagem400: 'Informe um e-mail válido.');
  }

  Future<void> confirmar({
    required String email,
    required String codigo,
    required String novaSenha,
  }) async {
    final response = await _post(confirmarPath, {
      'email': email,
      'codigo': codigo,
      'novaSenha': novaSenha,
    });

    if (response.statusCode == 204) return;

    throw _erro(
      response,
      mensagem400: 'Informe o código de 6 dígitos e uma nova senha com ao menos 6 caracteres.',
    );
  }

  Future<http.Response> _post(String path, Map<String, String> corpo) {
    return _client
        .post(
          Uri.parse('$baseUrl$path'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode(corpo),
        )
        .timeout(timeout);
  }

  static ApiException _erro(
    http.Response response, {
    required String mensagem400,
  }) {
    final body = _corpoJson(response.body);
    final errorCode = body?['errorCode'] as String?;

    switch (response.statusCode) {
      case 400:
        return ApiException(
          statusCode: 400,
          errorCode: errorCode,
          message: errorCode == 'CODIGO_INVALIDO'
              ? 'Código inválido ou expirado. Confira o código ou peça um novo.'
              : mensagem400,
        );

      case 429:
        return ApiException(
          statusCode: 429,
          errorCode: errorCode,
          message: 'Muitas tentativas em pouco tempo. Aguarde um minuto e tente novamente.',
        );

      default:
        return ApiException(
          statusCode: response.statusCode,
          errorCode: errorCode,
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
