import 'package:http/http.dart' as http;

import '../models/home_models.dart';
import 'api_client.dart';
import 'api_exception.dart';

/// Dados da tela inicial do responsável (RF-117)

class HomeApi {
  HomeApi({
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

  static const String homePath = '/api/v1/responsavel/home';

  Future<HomeResponsavel> obter() async {
    final corpo = await _api.get(homePath);
    if (corpo is! Map<String, dynamic>) {
      throw const ApiException(
        statusCode: 200,
        message: 'Resposta inesperada do servidor.',
      );
    }
    return HomeResponsavel.fromJson(corpo);
  }

  void close() => _api.close();
}
