import 'package:http/http.dart' as http;

import '../models/historico_models.dart';
import 'api_client.dart';
import 'api_exception.dart';

/// RF-119: `GET /api/v1/crianca/{criancaId}/historico`.
class HistoricoApi {
  HistoricoApi({
    required String baseUrl,
    required String token,
    http.Client? client,
    void Function()? aoSessaoExpirada,
  }) : _api = ApiClient(
         baseUrl: baseUrl,
         token: token,
         client: client,
         aoSessaoExpirada: aoSessaoExpirada,
         tempoLimite: const Duration(seconds: 15),
       );

  final ApiClient _api;

  static String caminho(String criancaId) =>
      '/api/v1/crianca/${Uri.encodeComponent(criancaId)}/historico';

  Future<List<ConsultaHistorico>> listar(String criancaId) async {
    final corpo = await _api.get(caminho(criancaId));

    if (corpo is! List) {
      throw const ApiException(
        statusCode: 200,
        message: 'Resposta inesperada do servidor.',
      );
    }

    return corpo
        .whereType<Map<String, dynamic>>()
        .map(ConsultaHistorico.fromJson)
        .toList();
  }

  void close() => _api.close();
}
