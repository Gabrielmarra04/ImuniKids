import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../core/api/api_exception.dart';
import '../../core/config/api_config.dart';
import 'anexos_models.dart';

class AnexosApi {
  AnexosApi({required this.token, http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final String token;
  final http.Client _client;
  final String _baseUrl;

  String _rota(String criancaId) =>
      '$_baseUrl/api/v1/crianca/$criancaId/anexos';

  Map<String, String> get _headers => {'Authorization': 'Bearer $token'};

  /// Lista os anexos associados à criança.
  Future<List<AnexoModel>> listar(String criancaId) async {
    final response = await _client
        .get(Uri.parse(_rota(criancaId)), headers: _headers)
        .timeout(const Duration(seconds: 60));

    _validarResposta(response);

    final dados = jsonDecode(response.body) as List<dynamic>;

    return dados
        .map((item) => AnexoModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Envia um arquivo para o backend usando multipart/form-data.
  Future<AnexoModel> enviar({
    required String criancaId,
    required Uint8List arquivo,
    required String nomeArquivo,
    required String tipoConteudo,
    String? descricaoAnexo,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse(_rota(criancaId)));

    request.headers.addAll(_headers);

    request.files.add(
      http.MultipartFile.fromBytes(
        'Arquivo',
        arquivo,
        filename: nomeArquivo,
        contentType: MediaType.parse(tipoConteudo),
      ),
    );

    if (descricaoAnexo != null && descricaoAnexo.trim().isNotEmpty) {
      request.fields['DescricaoAnexo'] = descricaoAnexo.trim();
    }

    final streamedResponse = await _client
        .send(request)
        .timeout(const Duration(seconds: 60));

    final response = await http.Response.fromStream(streamedResponse);

    _validarResposta(response);

    return AnexoModel.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  /// Baixa o conteúdo do arquivo em bytes.
  Future<Uint8List> baixar({
    required String criancaId,
    required String anexoId,
  }) async {
    final response = await _client
        .get(
          Uri.parse('${_rota(criancaId)}/$anexoId/download'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 60));

    _validarResposta(response);

    return response.bodyBytes;
  }

  /// Atualiza o nome e a descrição do anexo.
  Future<AnexoModel> atualizar({
    required String criancaId,
    required String anexoId,
    required String nomeArquivo,
    String? descricaoAnexo,
  }) async {
    final response = await _client
        .patch(
          Uri.parse('${_rota(criancaId)}/$anexoId'),
          headers: {..._headers, 'Content-Type': 'application/json'},
          body: jsonEncode({
            'nomeArquivo': nomeArquivo,
            'descricaoAnexo': descricaoAnexo,
          }),
        )
        .timeout(const Duration(seconds: 60));

    _validarResposta(response);

    return AnexoModel.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  /// Exclui o anexo.
  Future<void> excluir({
    required String criancaId,
    required String anexoId,
  }) async {
    final response = await _client
        .delete(Uri.parse('${_rota(criancaId)}/$anexoId'), headers: _headers)
        .timeout(const Duration(seconds: 60));

    _validarResposta(response);
  }

  /// Verifica se a resposta HTTP representa sucesso.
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
