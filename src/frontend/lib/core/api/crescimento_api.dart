import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/crescimento_models.dart';
import 'api_exception.dart';

/// Histórico (RF-108) e registro (RF-107) de crescimento da criança.
///
/// Contrato (backend, exige `Authorization: Bearer`):
/// * `GET  /api/v1/crianca/{criancaId}/crescimento` — 200 com a lista de
///   medições; 400 `ID_INVALIDO`; 401; 403 `AUTORIZACAO_NAO_CONCEDIDA` /
///   `AUTORIZACAO_EXPIRADA` / `ACESSO_NEGADO`; 404 `CRIANCA_NAO_ENCONTRADA`.
/// * `POST /api/v1/crianca/{criancaId}/crescimento` — 201 com o registro
///   gravado; 400 `DADOS_INVALIDOS`; 401; 403; 404.
class CrescimentoApi {
  CrescimentoApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  Uri _uri(String criancaId) =>
      Uri.parse('$_baseUrl/api/v1/crianca/${Uri.encodeComponent(criancaId)}/crescimento');

  /// Devolve as medições em ordem **cronológica** (da mais antiga para a mais
  /// recente). O backend responde do mais recente ao mais antigo; invertemos
  /// aqui para os gráficos crescerem da esquerda para a direita.
  Future<List<CrescimentoItem>> listar({required String criancaId, required String token}) async {
    final response = await _client
        .get(_uri(criancaId), headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'})
        .timeout(const Duration(seconds: 60));

    final body = _decodificar(response);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (body is! List) {
        throw ApiException(statusCode: response.statusCode, message: 'Resposta inesperada do servidor.');
      }
      final itens = body
          .whereType<Map<String, dynamic>>()
          .map(CrescimentoItem.fromJson)
          .toList()
        ..sort((a, b) => a.dataConsulta.compareTo(b.dataConsulta));
      return itens;
    }

    throw _erro(response.statusCode, body);
  }

  /// Registra uma medição (só o profissional com acesso liberado).
  Future<CrescimentoItem> registrar({
    required String criancaId,
    required String token,
    required DateTime dataConsulta,
    required double peso,
    required double altura,
    required double perimetroCefalico,
  }) async {
    final response = await _client
        .post(
          _uri(criancaId),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'dataConsulta': _dataIso(dataConsulta),
            'peso': peso,
            'altura': altura,
            'perimetroCefalico': perimetroCefalico,
          }),
        )
        .timeout(const Duration(seconds: 60));

    final body = _decodificar(response);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (body is! Map<String, dynamic>) {
        throw ApiException(statusCode: response.statusCode, message: 'Resposta inesperada do servidor.');
      }
      return CrescimentoItem.fromJson(body);
    }

    throw _erro(response.statusCode, body);
  }

  Object? _decodificar(http.Response response) {
    try {
      return response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      return null;
    }
  }

  // Lê o erro do back-end, inclusive a validação padrão do ASP.NET (campo "errors").
  ApiException _erro(int status, Object? body) {
    final erro = body is Map<String, dynamic> ? body : null;
    var mensagem = erro?['message'] as String?;
    final detalhes = erro?['errors'];
    if (mensagem == null && detalhes is Map && detalhes.isNotEmpty) {
      final primeiro = detalhes.values.first;
      if (primeiro is List && primeiro.isNotEmpty) {
        mensagem = '${primeiro.first}';
      }
    }
    return ApiException(
      statusCode: status,
      errorCode: erro?['errorCode'] as String?,
      message: mensagem ?? 'Erro inesperado do servidor (HTTP $status).',
    );
  }

  String _dataIso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void close() => _client.close();
}