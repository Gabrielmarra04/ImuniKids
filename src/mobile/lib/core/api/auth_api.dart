import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/login_models.dart';
import 'api_exception.dart';

/// Chamadas de autenticação do módulo do **responsável** (RF-102).
///
/// Contratos implementados em `src/backend/Controllers/AuthResponsavelController.cs`:
/// * `POST /api/v1/auth/responsavel/cadastro`
///   → `201` com `CadastroResponsavelResponse`;
///   → `400` com `{errorCode, message}` (ex.: `CPF_INVALIDO`, `DADOS_INVALIDOS`);
///   → `409` com `{errorCode, message}` (ex.: `EMAIL_JA_CADASTRADO`);
/// * `POST /api/v1/auth/responsavel/login`
///   → `200` com `{token, tipoUsuario, expiraEm}`;
///   → `400` com `{errorCode: DADOS_INVALIDOS}`;
///   → `401` com `{errorCode: CREDENCIAIS_INVALIDAS}`.
class AuthApi {
  AuthApi({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  /// URL base do servidor (devolvida por `ApiConfig.discoverBaseUrl`).
  final String baseUrl;

  final http.Client _client;

  static const String cadastroPath = '/api/v1/auth/responsavel/cadastro';

  static const String loginPath = '/api/v1/auth/responsavel/login';

  /// Cadastra um responsável.
  ///
  /// Lança [ApiException] para respostas de erro do backend. Falhas de rede
  /// (SocketException/TimeoutException) propagam como estão sendo capturadas
  /// por quem chama.
  Future<CadastroResponsavelResponse> cadastro({
    required String nomeCompleto,
    required String cpf,
    required String parentesco,
    required String email,
    required String telefone,
    required String senha,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl$cadastroPath'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(
        CadastroResponsavelRequest(
          nomeCompleto: nomeCompleto,
          cpf: cpf,
          parentesco: parentesco,
          email: email,
          telefone: telefone,
          senha: senha,
        ).toJson(),
      ),
    );

    final body = _corpoJson(response.body);

    switch (response.statusCode) {
      case 201:
        if (body == null) {
          throw ApiException(
            statusCode: 201,
            message: 'Resposta inesperada do servidor.',
          );
        }
        return CadastroResponsavelResponse.fromJson(body);

      case 400:
        throw ApiException(
          statusCode: 400,
          errorCode: body?['errorCode'] as String?,
          message:
              body?['message'] as String? ??
              'Dados inválidos. Revise os campos e tente novamente.',
        );

      // 409: e-mail ou CPF já cadastrado — o caminho é o login, não o cadastro.
      case 409:
        throw ApiException(
          statusCode: 409,
          errorCode: body?['errorCode'] as String?,
          message:
              body?['message'] as String? ??
              'Já existe uma conta com estes dados. Utilize o login.',
        );

      default:
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Erro inesperado do servidor (HTTP ${response.statusCode}).',
        );
    }
  }

  /// Realiza o login do responsável.
  ///
  /// Lança [ApiException] para respostas de erro do backend. Falhas de rede
  /// (SocketException/TimeoutException) propagam como estão sendo capturadas
  /// por quem chama.
  Future<LoginResponse> login({
    required String email,
    required String senha,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl$loginPath'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(LoginRequest(email: email, senha: senha).toJson()),
    );

    // Corpo de erro do backend segue {errorCode, message}; o de sucesso são as
    // propriedades de LoginResponse. Alguns erros podem vir sem corpo JSON, por
    // isso o parse é defensivo (tópico: estados nulos — AGENTS.md).
    final body = _corpoJson(response.body);

    switch (response.statusCode) {
      case 200:
        if (body == null) {
          throw ApiException(
            statusCode: 200,
            message: 'Resposta inesperada do servidor.',
          );
        }
        return LoginResponse.fromJson(body);

      case 400:
        throw ApiException(
          statusCode: 400,
          errorCode: body?['errorCode'] as String?,
          message: body?['message'] as String? ?? 'Informe o e-mail e a senha.',
        );

      case 401:
        throw ApiException(
          statusCode: 401,
          errorCode: body?['errorCode'] as String?,
          message: body?['message'] as String? ?? 'E-mail ou senha incorretos.',
        );

      default:
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Erro inesperado do servidor (HTTP ${response.statusCode}).',
        );
    }
  }

  /// Libera o cliente HTTP dedicado. Chamar quando não for mais usar a API.
  void close() => _client.close();

  /// Decodifica o corpo como objeto JSON, devolvendo `null` quando o corpo é
  /// vazio, inválido ou não é um objeto (`{...}`).
  static Map<String, dynamic>? _corpoJson(String body) {
    if (body.isEmpty) return null;

    try {
      final decodificado = jsonDecode(body);
      return decodificado is Map<String, dynamic> ? decodificado : null;
    } on FormatException {
      return null;
    }
  }
}
