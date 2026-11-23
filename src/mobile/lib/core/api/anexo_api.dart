import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../models/anexo_models.dart';
import 'api_exception.dart';

class AnexoApi {
  AnexoApi({
    required this.baseUrl,
    required this.token,
    http.Client? client,
    this.aoSessaoExpirada,
    this.tempoLimite = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String token;
  final void Function()? aoSessaoExpirada;
  final Duration tempoLimite;
  final http.Client _client;

  static String anexosPath(String criancaId) =>
      '/api/v1/crianca/$criancaId/anexos';

  Map<String, String> get _headers => {'Authorization': 'Bearer $token'};

  // LISTAR ANEXOS
  Future<List<Anexo>> listar(String criancaId) async {
    final request = http.Request(
      'GET',
      Uri.parse('$baseUrl${anexosPath(criancaId)}'),
    );

    final response = await _enviar(request);
    final corpo = _decodificarJson(response.body);

    if (corpo is! List) {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Resposta inesperada do servidor.',
      );
    }

    return corpo
        .map((item) => Anexo.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // ENVIAR ANEXO
  Future<Anexo> enviar(
    String criancaId, {
    required List<int> bytes,
    required String nomeArquivo,
    required String tipoConteudo,
    String? descricaoAnexo,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl${anexosPath(criancaId)}'),
    );

    request.headers.addAll(_headers);

    request.files.add(
      http.MultipartFile.fromBytes(
        'Arquivo',
        bytes,
        filename: nomeArquivo,
        contentType: MediaType.parse(tipoConteudo),
      ),
    );

    if (descricaoAnexo != null && descricaoAnexo.isNotEmpty) {
      request.fields['DescricaoAnexo'] = descricaoAnexo;
    }

    final response = await _enviar(request);
    final corpo = _decodificarJson(response.body);

    if (corpo is! Map<String, dynamic>) {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Resposta inesperada do servidor.',
      );
    }

    return Anexo.fromJson(corpo);
  }

  // EDITAR NOME E DESCRIÇÃO
  Future<Anexo> atualizar(
    String criancaId,
    String anexoId, {
    required String nomeArquivo,
    String? descricaoAnexo,
  }) async {
    final request = http.Request(
      'PATCH',
      Uri.parse('$baseUrl${anexosPath(criancaId)}/$anexoId'),
    );

    request.headers.addAll(_headers);
    request.headers['Content-Type'] = 'application/json';

    request.body = jsonEncode({
      'nomeArquivo': nomeArquivo,
      'descricaoAnexo': descricaoAnexo,
    });

    final response = await _enviar(request);
    final corpo = _decodificarJson(response.body);

    if (corpo is! Map<String, dynamic>) {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Resposta inesperada do servidor.',
      );
    }

    return Anexo.fromJson(corpo);
  }

  // EXCLUIR ANEXO
  Future<void> remover(String criancaId, String anexoId) async {
    final request = http.Request(
      'DELETE',
      Uri.parse('$baseUrl${anexosPath(criancaId)}/$anexoId'),
    );

    request.headers.addAll(_headers);

    await _enviar(request);
  }

  // BAIXAR ANEXO
  Future<http.Response> baixar(String criancaId, String anexoId) async {
    final request = http.Request(
      'GET',
      Uri.parse('$baseUrl${anexosPath(criancaId)}/$anexoId/download'),
    );

    request.headers.addAll(_headers);

    return _enviar(request);
  }

  // TRATAMENTO HTTP
  Future<http.Response> _enviar(http.BaseRequest request) async {
    request.headers.putIfAbsent('Authorization', () => 'Bearer $token');

    final streamedResponse = await _client.send(request).timeout(tempoLimite);

    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }

    if (response.statusCode == 401 && token.isNotEmpty) {
      aoSessaoExpirada?.call();
    }

    final corpo = _decodificarJson(response.body);
    final erro = corpo is Map<String, dynamic> ? corpo : null;

    throw ApiException(
      statusCode: response.statusCode,
      errorCode: erro?['errorCode']?.toString(),
      message:
          erro?['message']?.toString() ??
          erro?['title']?.toString() ??
          (corpo is String && corpo.isNotEmpty
              ? corpo
              : 'Erro inesperado do servidor (HTTP ${response.statusCode}).'),
    );
  }

  // DECODIFICAR JSON
  Object? _decodificarJson(String body) {
    if (body.isEmpty) return null;

    try {
      return jsonDecode(body);
    } on FormatException {
      return body;
    }
  }

  void close() => _client.close();
}
