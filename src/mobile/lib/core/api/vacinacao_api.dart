import 'package:http/http.dart' as http;

import '../models/vacinacao_models.dart';
import 'api_client.dart';
import 'api_exception.dart';

// lê as vacinas aplicadas da criança (usado no histórico e na próxima dose)
class VacinacaoApi {
  VacinacaoApi({
    required String baseUrl,
    required String token,
    http.Client? client,
    void Function()? aoSessaoExpirada,
  }) : _api = ApiClient(
         baseUrl: baseUrl,
         token: token,
         client: client,
         aoSessaoExpirada: aoSessaoExpirada,
       );

  final ApiClient _api;

  static String vacinacaoPath(String criancaId) =>
      '/api/v1/crianca/$criancaId/vacinacao';

  Future<List<Vacinacao>> listar(String criancaId) async {
    final corpo = await _api.get(vacinacaoPath(criancaId));
    if (corpo is! List<dynamic>) {
      throw const ApiException(
        statusCode: 200,
        message: 'Resposta inesperada do servidor.',
      );
    }
    return corpo
        .map((item) => Vacinacao.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  void close() => _api.close();
}