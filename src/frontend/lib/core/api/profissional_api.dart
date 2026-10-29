import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/profissional_models.dart';
import 'api_exception.dart';

/// Chamadas de autenticação do profissional de saúde.
///
/// Contratos (backend):
/// * `POST /api/v1/auth/profissional/consulta-cns` — busca nome e vínculos
///   (CNES) pelo CNS; 400 `CNS_INVALIDO`, 404, 503.
/// * `POST /api/v1/auth/profissional/login` — autentica com CNS + CNES + senha;
///   400, 401 `CREDENCIAIS_INVALIDAS`, 404, 503.
/// * `POST /api/v1/auth/profissional/primeiro-acesso` — cria a conta; 201,
///   400 `CNS_INVALIDO`/`DADOS_INVALIDOS`, 409 `CONTA_JA_EXISTE`, 404, 503.
class ProfissionalApi {
  ProfissionalApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  Future<ConsultaCnsResponse> consultarCns(String cns) async {
    final body = await _post(ApiConfig.consultaCnsPath, {'cns': cns});
    return ConsultaCnsResponse.fromJson(body);
  }

  Future<LoginResponse> login({required String cns, required String cnes, required String senha}) async {
    final body = await _post(ApiConfig.loginPath, {'cns': cns, 'cnes': cnes, 'senha': senha});
    return LoginResponse.fromJson(body);
  }

  /// Cria a conta do profissional no primeiro acesso.
  ///
  /// A conta é do profissional (CNS), não do estabelecimento. O backend,
  /// porém, exige um CNES de vínculo ativo como conferência antes de gravar
  /// (ver `AuthService.PrimeiroAcessoAsync`) — o CNES é descartado depois.
  /// Por isso o chamador informa o CNES obtido em [consultarCns].
  Future<PrimeiroAcessoResponse> primeiroAcesso({
    required String cns,
    required String cnes,
    required String senha,
  }) async {
    final body = await _post(ApiConfig.primeiroAcessoPath, {
      'cns': cns,
      'cnes': cnes,
      'senha': senha,
    });
    return PrimeiroAcessoResponse.fromJson(body);
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, Object?> payload) async {
    final response = await _client
        .post(
          Uri.parse('$_baseUrl$path'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 60));

    Map<String, dynamic>? body;
    try {
      body = response.body.isEmpty ? null : jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      body = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (body == null) {
        throw ApiException(statusCode: response.statusCode, message: 'Resposta inesperada do servidor.');
      }
      return body;
    }

    throw ApiException(
      statusCode: response.statusCode,
      errorCode: body?['errorCode'] as String?,
      message: body?['message'] as String? ?? 'Erro inesperado do servidor (HTTP ${response.statusCode}).',
    );
  }

  void close() => _client.close();
}
