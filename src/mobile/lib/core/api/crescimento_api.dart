import 'package:http/http.dart' as http;

import '../models/crescimento_models.dart';
import 'api_client.dart';
import 'api_exception.dart';

// histórico de crescimento da criança (RF-108), só leitura no app
class CrescimentoApi {
  CrescimentoApi({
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
      '/api/v1/crianca/${Uri.encodeComponent(criancaId)}/crescimento';

  // devolve da medição mais antiga para a mais recente
  Future<List<CrescimentoItem>> listar(String criancaId) async {
    final corpo = await _api.get(caminho(criancaId));
    if (corpo is! List) {
      throw const ApiException(
        statusCode: 200,
        message: 'Resposta inesperada do servidor.',
      );
    }

    final itens = corpo
        .whereType<Map<String, dynamic>>()
        .map(CrescimentoItem.fromJson)
        .toList();

    // na mesma data, mantém a ordem em que o servidor mandou
    final indexados = itens.asMap().entries.toList()
      ..sort((a, b) {
        final porData = a.value.dataConsulta.compareTo(b.value.dataConsulta);
        return porData != 0 ? porData : a.key.compareTo(b.key);
      });
    return [for (final e in indexados) e.value];
  }

  void close() => _api.close();
}
