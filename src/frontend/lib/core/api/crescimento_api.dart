import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/crescimento_models.dart';
import 'api_exception.dart';

/// Consulta do histórico de crescimento da criança.
class CrescimentoApi {
  CrescimentoApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  /// Devolve as medições

  Future<List<CrescimentoItem>> listar({required String criancaId, required String token}) async {
    final response = await _client
        .get(
          Uri.parse('$_baseUrl/api/v1/crianca/${Uri.encodeComponent(criancaId)}/crescimento'),
          headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 60));

    Object? body;
    try {
      body = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      body = null;
    }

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

    final erro = body is Map<String, dynamic> ? body : null;
    throw ApiException(
      statusCode: response.statusCode,
      errorCode: erro?['errorCode'] as String?,
      message: erro?['message'] as String? ?? 'Erro inesperado do servidor (HTTP ${response.statusCode}).',
    );
  }

  void close() => _client.close();
}