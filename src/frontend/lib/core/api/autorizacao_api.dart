import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/autorizacao_models.dart';
import 'api_exception.dart';

/// Chamadas do profissional para obter acesso aos dados de uma criança (RF-111).
class AutorizacaoApi {
  AutorizacaoApi({required this._token, http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final String _token;
  final http.Client _client;
  final String _baseUrl;

  Future<CriancaEncontrada> buscarCrianca(String cpf) async {
    final body = await _enviar('POST', ApiConfig.buscaCriancaPath, {
      'cpf': cpf,
    });
    return CriancaEncontrada.fromJson(body as Map<String, dynamic>);
  }

  Future<AutorizacaoAcesso> solicitar(String criancaId) async {
    final body = await _enviar('POST', ApiConfig.autorizacaoPath(criancaId));
    return AutorizacaoAcesso.fromJson(body as Map<String, dynamic>);
  }

  Future<AutorizacaoAcesso> consultar(
    String criancaId,
    String autorizacaoId,
  ) async {
    final body = await _enviar(
      'GET',
      ApiConfig.situacaoAutorizacaoPath(criancaId, autorizacaoId),
    );
    return AutorizacaoAcesso.fromJson(body as Map<String, dynamic>);
  }

  Future<List<SolicitacaoDoProfissional>> listarSolicitacoes() async {
    final body = await _enviar('GET', ApiConfig.solicitacoesDoProfissionalPath);
    return (body as List<dynamic>)
        .map(
          (item) =>
              SolicitacaoDoProfissional.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<Object> _enviar(
    String metodo,
    String path, [
    Map<String, Object?>? payload,
  ]) async {
    final request = http.Request(metodo, Uri.parse('$_baseUrl$path'))
      ..headers['Authorization'] = 'Bearer $_token';
    if (payload != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(payload);
    }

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
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Resposta inesperada do servidor.',
        );
      }
      return body;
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

  void close() => _client.close();
}
