import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api/api_exception.dart';
import '../../core/config/api_config.dart';
import 'campanha_models.dart';


class CampanhaApi {
  CampanhaApi({required this._token, http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final String _token;
  final http.Client _client;
  final String _baseUrl;

  
  Future<AlertaCampanhaResponse> enviarAlerta({
    required String campanhaVacina,
    required String faixaEtariaAlvo,
    required DateTime dataEnvio,
    required int canal,
    required String mensagem,
  }) async {
    final payload = {
      'campanhaVacina': campanhaVacina,
      'faixaEtariaAlvo': faixaEtariaAlvo,
      'dataEnvio': dataEnvio.toUtc().toIso8601String(),
      'canal': canal,
      'mensagem': mensagem,
    };

    final request = http.Request('POST', Uri.parse('$_baseUrl${ApiConfig.alertaCampanhaPath}'))
      ..headers['Authorization'] = 'Bearer $_token'
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode(payload);

    final response = await http.Response.fromStream(
      await _client.send(request).timeout(const Duration(seconds: 30)),
    );

    Object? body;
    try {
      body = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      body = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (body == null) {
        throw const ApiException(
          statusCode: 201,
          message: 'Resposta inesperada do servidor.',
        );
      }
      return AlertaCampanhaResponse.fromJson(body as Map<String, dynamic>);
    }

    final erro = body is Map<String, dynamic> ? body : null;
    throw ApiException(
      statusCode: response.statusCode,
      errorCode: erro?['errorCode'] as String?,
      message: erro?['message'] as String? ??
          'Erro inesperado do servidor (HTTP ${response.statusCode}).',
    );
  }

  void close() => _client.close();
}
