import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/perfil_models.dart';
import 'api_exception.dart';

/// Perfil do responsável autenticado (RF-117).

class PerfilApi {
  PerfilApi({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  static const String perfilPath = '/api/v1/responsavel/perfil';

  static const Duration timeout = Duration(seconds: 30);

  Map<String, String> _headers(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  Future<PerfilResponsavel> obter({required String token}) async {
    final response = await _client
        .get(Uri.parse('$baseUrl$perfilPath'), headers: _headers(token))
        .timeout(timeout);
    return _tratar(response);
  }

  Future<PerfilResponsavel> atualizar({
    required String token,
    required String nomeCompleto,
    required String email,
    required String telefone,
  }) async {
    final response = await _client
        .put(
          Uri.parse('$baseUrl$perfilPath'),
          headers: _headers(token),
          body: jsonEncode(
            AtualizarPerfilRequest(
              nomeCompleto: nomeCompleto,
              email: email,
              telefone: telefone,
            ).toJson(),
          ),
        )
        .timeout(timeout);
    return _tratar(response);
  }

  Future<void> alterarSenha({
    required String token,
    required String senhaAtual,
    required String novaSenha,
  }) async {
    final response = await _client
        .put(
          Uri.parse('$baseUrl$perfilPath/senha'),
          headers: _headers(token),
          body: jsonEncode({'senhaAtual': senhaAtual, 'novaSenha': novaSenha}),
        )
        .timeout(timeout);

    if (response.statusCode == 204) return;

    if (response.statusCode == 400) {
      String? errorCode;
      try {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        if (body is Map<String, dynamic>) {
          errorCode = body['errorCode'] as String?;
        }
      } on FormatException {
        errorCode = null;
      }

      throw ApiException(
        statusCode: 400,
        errorCode: errorCode,
        message: errorCode == 'SENHA_ATUAL_INCORRETA'
            ? 'A senha atual está incorreta.'
            : 'Informe a senha atual e uma nova senha com ao menos 6 caracteres.',
      );
    }

    _tratar(response);
    throw ApiException(
      statusCode: response.statusCode,
      message: 'Erro inesperado do servidor (HTTP ${response.statusCode}).',
    );
  }

  PerfilResponsavel _tratar(http.Response response) {
    Map<String, dynamic>? body;
    try {
      body = response.body.isEmpty
          ? null
          : jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } on FormatException {
      body = null;
    }

    final errorCode = body?['errorCode'] as String?;

    switch (response.statusCode) {
      case 200:
        if (body == null) {
          throw const ApiException(
            statusCode: 200,
            message: 'Resposta inesperada do servidor.',
          );
        }
        return PerfilResponsavel.fromJson(body);

      case 400:
        throw ApiException(
          statusCode: 400,
          errorCode: errorCode,
          message: 'Informe o nome completo (3 a 120 caracteres), um e-mail válido e um telefone com DDD.',
        );

      case 401:
        throw ApiException(
          statusCode: 401,
          errorCode: errorCode,
          message: 'Sua sessão expirou. Faça login novamente.',
        );

      case 403:
        throw ApiException(
          statusCode: 403,
          errorCode: errorCode,
          message: 'Você não tem permissão para acessar este perfil.',
        );

      case 404:
        throw ApiException(
          statusCode: 404,
          errorCode: errorCode,
          message: 'Conta de responsável não encontrada.',
        );

      case 409:
        throw ApiException(
          statusCode: 409,
          errorCode: errorCode,
          message: 'Este e-mail já está em uso por outra conta.',
        );

      default:
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Erro inesperado do servidor (HTTP ${response.statusCode}).',
        );
    }
  }

  void close() => _client.close();
}
