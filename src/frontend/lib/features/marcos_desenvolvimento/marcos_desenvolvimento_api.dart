import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api/api_exception.dart';
import '../../core/config/api_config.dart';
import 'marcos_desenvolvimento_models.dart';

class MarcosDesenvolvimentoApi {
  MarcosDesenvolvimentoApi({
    required this.token,
    http.Client? client,
    String? baseUrl,
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final String token;
  final http.Client _client;
  final String _baseUrl;

  String _rota(String criancaId) =>
      '$_baseUrl/api/v1/crianca/${Uri.encodeComponent(criancaId)}'
      '/marcos-desenvolvimento';

  Map<String, String> get _headers => {'Authorization': 'Bearer $token'};

  /// Lista as avaliações de desenvolvimento da criança.
  Future<List<MarcoDesenvolvimentoModel>> listar(String criancaId) async {
    final response = await _client
        .get(Uri.parse(_rota(criancaId)), headers: _headers)
        .timeout(const Duration(seconds: 60));

    _validarResposta(response);

    final dados = jsonDecode(response.body) as List<dynamic>;

    return dados
        .map(
          (item) =>
              MarcoDesenvolvimentoModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  /// Registra uma nova avaliação.
  Future<MarcoDesenvolvimentoModel> registrar({
    required String criancaId,
    required String faixaEtaria,
    required DateTime dataAvaliacao,
    required List<MarcoAvaliadoModel> marcos,
    String? observacoes,
  }) async {
    final requestBody = {
      'faixaEtaria': faixaEtaria,
      'dataAvaliacao': _formatarData(dataAvaliacao),
      'marcos': marcos.map((marco) => marco.toJson()).toList(),
      'observacoes': observacoes,
    };

    final response = await _client
        .post(
          Uri.parse(_rota(criancaId)),
          headers: {..._headers, 'Content-Type': 'application/json'},
          body: jsonEncode(requestBody),
        )
        .timeout(const Duration(seconds: 60));

    _validarResposta(response);

    return MarcoDesenvolvimentoModel.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  /// Atualiza uma avaliação existente.
  Future<MarcoDesenvolvimentoModel> atualizar({
    required String criancaId,
    required String marcoId,
    String? faixaEtaria,
    DateTime? dataAvaliacao,
    List<MarcoAvaliadoModel>? marcos,
    String? observacoes,
  }) async {
    final requestBody = <String, dynamic>{};

    if (faixaEtaria != null) {
      requestBody['faixaEtaria'] = faixaEtaria;
    }

    if (dataAvaliacao != null) {
      requestBody['dataAvaliacao'] = _formatarData(dataAvaliacao);
    }

    if (marcos != null) {
      requestBody['marcos'] = marcos.map((marco) => marco.toJson()).toList();
    }

    if (observacoes != null) {
      requestBody['observacoes'] = observacoes;
    }

    final response = await _client
        .patch(
          Uri.parse('${_rota(criancaId)}/${Uri.encodeComponent(marcoId)}'),
          headers: {..._headers, 'Content-Type': 'application/json'},
          body: jsonEncode(requestBody),
        )
        .timeout(const Duration(seconds: 60));

    _validarResposta(response);

    return MarcoDesenvolvimentoModel.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  /// Remove uma avaliação.
  Future<void> excluir({
    required String criancaId,
    required String marcoId,
  }) async {
    final response = await _client
        .delete(
          Uri.parse('${_rota(criancaId)}/${Uri.encodeComponent(marcoId)}'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 60));

    _validarResposta(response);
  }

  String _formatarData(DateTime data) {
    return '${data.year.toString().padLeft(4, '0')}-'
        '${data.month.toString().padLeft(2, '0')}-'
        '${data.day.toString().padLeft(2, '0')}';
  }

  void _validarResposta(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    String mensagem =
        'Erro inesperado do servidor (HTTP ${response.statusCode}).';
    String? errorCode;

    try {
      final body = jsonDecode(response.body);

      if (body is Map<String, dynamic>) {
        mensagem =
            body['message'] as String? ?? body['title'] as String? ?? mensagem;

        errorCode = body['errorCode'] as String?;
      } else if (body is String && body.isNotEmpty) {
        mensagem = body;
      }
    } catch (_) {
      if (response.body.isNotEmpty) {
        mensagem = response.body;
      }
    }

    throw ApiException(
      statusCode: response.statusCode,
      errorCode: errorCode,
      message: mensagem,
    );
  }

  void close() {
    _client.close();
  }
}
