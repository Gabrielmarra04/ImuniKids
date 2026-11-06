import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/vacinacao_models.dart';
import 'api_client.dart'; 
import 'api_exception.dart';

/// Consulta do histórico de vacinas da criança (RF-104).
class VacinacaoApi {
  VacinacaoApi({required this._token, http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final String _token;
  final http.Client _client;
  final String _baseUrl;

  Future<List<Vacinacao>> listar(String criancaId) async {
    final response = await _client
        .get(
          Uri.parse('$_baseUrl${ApiConfig.vacinacaoPath(criancaId)}'),
          headers: {'Authorization': 'Bearer $_token'},
        )
        .timeout(const Duration(seconds: 30));

    Object? body;
    try {
      body = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      body = null;
    }

    if (response.statusCode == 200 && body is List<dynamic>) {
      return body
          .map((item) => Vacinacao.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    final erro = body is Map<String, dynamic> ? body : null;
    throw ApiException(
      statusCode: response.statusCode,
      errorCode: erro?['errorCode'] as String?,
      message:
          erro?['message'] as String? ??
          'Erro inesperado do servidor (HTTP ${response.statusCode}).',
    );
  }

  // RF-103: registra a aplicação de uma dose
  Future<Vacinacao> registrar(
    String criancaId, {
    required String vacina,
    required DateTime dataAplicacao,
    required String lote,
    required String dose,
  }) async {
    final api = ApiClient(token: _token, client: _client, baseUrl: _baseUrl);
    final corpo = await api.post(ApiConfig.vacinacaoPath(criancaId), {
      'vacina': vacina,
      'dataAplicacao': _data(dataAplicacao),
      'lote': lote,
      'dose': dose,
    });
    return Vacinacao.fromJson(corpo as Map<String, dynamic>);
  }

  void close() => _client.close();
}

// data no formato AAAA-MM-DD
String _data(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';